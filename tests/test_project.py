import os
import re
import secrets
import subprocess
import sys
import tempfile
import time
import unittest
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, timedelta
from decimal import Decimal
from http.cookiejar import CookieJar
from pathlib import Path
from urllib.error import HTTPError
from urllib.parse import urlencode
from urllib.request import HTTPCookieProcessor, build_opener
from zoneinfo import ZoneInfo

import psycopg
from psycopg import errors, sql

MOSCOW = ZoneInfo("Europe/Moscow")


def insert_rental(connection, bicycle_id, start, end):
    return connection.execute("""
        INSERT INTO rentals (customer_id, bicycle_id, station_id, start, planned_end, status)
        SELECT 1, bicycle_id, station_id, %s, %s, 'booked'
        FROM bicycles WHERE bicycle_id = %s
        RETURNING rental_id
    """, (start, end, bicycle_id)).fetchone()[0]


def execute(statement, parameters=()):
    with psycopg.connect() as connection:
        result = connection.execute(statement, parameters)
        return result.fetchall() if result.description is not None else []


def waits_for_lock(connection):
    for _ in range(50):
        if execute(
            "SELECT 1 FROM pg_stat_activity WHERE pid = %s AND wait_event_type = 'Lock'",
            (connection.info.backend_pid,),
        ):
            return True
        time.sleep(0.02)
    return False


class DatabaseTests(unittest.TestCase):
    def test_analytics_on_control_data(self):
        self.assertEqual(execute("SELECT count(*) FROM available_bicycles"), [(77,)])
        self.assertEqual(execute("SELECT sum(total_revenue) FROM station_revenue"), [(Decimal("7490"),)])
        self.assertEqual(execute("""
            SELECT station_revenue_for_period(1, '2026-12-02 00:00+03', '2026-12-03 00:00+03')
        """), [(Decimal("1200"),)])
        self.assertEqual(execute("SELECT sum(total_revenue) FROM station_revenue_snapshot"), [(Decimal("7490"),)])
        self.assertEqual(execute("""
            SELECT model, rental_revenue FROM model_revenue_ranking WHERE revenue_rank = 1
        """), [("City 7", Decimal("3500"))])
        self.assertEqual(execute("""
            SELECT completed_rentals, late_returns, late_return_percent FROM station_return_report WHERE station_id = 1
        """), [(4, 1, Decimal("25.0"))])

    def test_pricing_and_penalty_rounding(self):
        self.assertEqual(execute("""
            SELECT rental_charge('25 hours', '25 hours', 300, 1400),
                   rental_charge('61 minutes', '8 hours', 300, 1400),
                   2 * rental_charge('10 seconds', '1 day', 300, 1400),
                   late_return_duration('2026-12-05 13:00+03', '2026-12-05 12:59+03')
        """), [(Decimal("2800"), Decimal("600"), Decimal("2800"), timedelta(0))])

    def test_exact_gap_and_wrong_station(self):
        start = datetime(2092, 1, 1, 12, tzinfo=MOSCOW)
        end = start + timedelta(hours=1)
        with psycopg.connect() as connection:
            insert_rental(connection, 1, start, end)
            with self.assertRaises(errors.ExclusionViolation), connection.transaction():
                insert_rental(connection, 1, end + timedelta(minutes=9), end + timedelta(hours=1))
            insert_rental(connection, 1, end + timedelta(minutes=10), end + timedelta(hours=1))
            with self.assertRaises(errors.ForeignKeyViolation), connection.transaction():
                connection.execute("""
                    INSERT INTO rentals (customer_id, bicycle_id, station_id, start, planned_end, status)
                    VALUES (1, 1, 2, %s, %s, 'booked')
                """, (start + timedelta(days=1), end + timedelta(days=1)))
            connection.rollback()

    def test_scheduled_maintenance_cannot_charge_customer(self):
        with psycopg.connect() as connection:
            job_id = connection.execute("""
                INSERT INTO service_jobs (bicycle_id, job_type, status)
                VALUES (1, 'scheduled_maintenance', 'pending') RETURNING service_job_id
            """).fetchone()[0]
            with self.assertRaises(errors.CheckViolation), connection.transaction():
                connection.execute("""
                    INSERT INTO damage_cases (service_job_id, description, responsibility, status)
                    VALUES (%s, 'Контроль', 'customer', 'pending')
                """, (job_id,))
            connection.rollback()

    def test_import_rolls_back_whole_batch(self):
        with tempfile.TemporaryDirectory() as directory:
            file = Path(directory) / "models.csv"
            file.write_text("model,description\nИмпорт,Учебная модель\n,Ошибка\n", encoding="utf-8")
            result = subprocess.run(["scripts/import_bicycle_types.sh", file], capture_output=True)
            self.assertNotEqual(result.returncode, 0)
            self.assertEqual(execute("SELECT model FROM bicycle_types WHERE model = 'Импорт'"), [])
            file.write_text("model,description\nИмпорт,Учебная модель\n", encoding="utf-8")
            subprocess.run(["scripts/import_bicycle_types.sh", file], check=True, capture_output=True)
            self.assertEqual(execute("SELECT description FROM bicycle_types WHERE model = 'Импорт'"), [
                ("Учебная модель",),
            ])

    def test_concurrent_bookings_from_independent_connections(self):
        start = datetime(2091, 1, 1, 12, tzinfo=MOSCOW)
        end = start + timedelta(hours=1)
        with psycopg.connect() as winner, psycopg.connect() as contender, ThreadPoolExecutor() as threads:
            contender.execute("SET LOCAL lock_timeout = '5s'")
            for connection in (winner, contender):
                count = connection.execute("""
                    SELECT count(*) FROM rentals WHERE bicycle_id = 1 AND start = %s
                """, (start,)).fetchone()[0]
                self.assertEqual(count, 0)
            first = insert_rental(winner, 1, start, end)
            competing = threads.submit(insert_rental, contender, 1, start, end)
            waiting = waits_for_lock(contender)
            winner.commit()
            self.assertTrue(waiting)
            with self.assertRaises(errors.ExclusionViolation):
                competing.result(timeout=6)
            contender.rollback()
            self.assertEqual(execute("SELECT rental_id FROM rentals WHERE bicycle_id = 1 AND start = %s",
                                     (start,)), [(first,)])
            self.assertEqual(execute("""
                SELECT operation, new_row->>'rental_id' FROM audit_log
                WHERE table_name = 'rentals' AND new_row->>'rental_id' = %s
            """, (str(first),)), [("INSERT", str(first))])

    def test_waiting_booking_succeeds_after_rollback(self):
        start = datetime(2091, 1, 2, 12, tzinfo=MOSCOW)
        end = start + timedelta(hours=1)
        with psycopg.connect() as first, psycopg.connect() as second, ThreadPoolExecutor() as threads:
            second.execute("SET LOCAL lock_timeout = '5s'")
            rolled_back = insert_rental(first, 1, start, end)
            waiting = threads.submit(insert_rental, second, 1, start, end)
            blocked = waits_for_lock(second)
            first.rollback()
            self.assertTrue(blocked)
            saved = waiting.result(timeout=6)
            second.commit()
        self.assertEqual(execute("SELECT rental_id FROM rentals WHERE bicycle_id = 1 AND start = %s",
                                 (start,)), [(saved,)])
        self.assertEqual(execute("SELECT audit_id FROM audit_log WHERE new_row->>'rental_id' = %s",
                                 (str(rolled_back),)), [])


class Browser:
    def __init__(self, base_url):
        self.base_url = base_url
        self.opener = build_opener(HTTPCookieProcessor(CookieJar()))

    def request(self, path, values=None):
        data = urlencode(values).encode() if values is not None else None
        try:
            with self.opener.open(self.base_url + path, data=data, timeout=8) as response:
                return response.status, response.read().decode()
        except HTTPError as error:
            return error.code, error.read().decode()

    def csrf(self, path="/dashboard"):
        status, body = self.request(path)
        if status != 200:
            raise AssertionError((status, body))
        return re.search(r'name="csrf" value="([^"]+)"', body)[1]

    def login(self, username):
        return self.request("/login", {
            "username": username, "password": "demo-" + username, "csrf": self.csrf("/login"),
        })

    def submit(self, path, **values):
        return self.request(path, {"csrf": self.csrf(), **values})


class WebTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        password = secrets.token_urlsafe(24)
        with psycopg.connect(autocommit=True) as connection:
            connection.execute(sql.SQL("CREATE ROLE bicycle_web LOGIN PASSWORD {}").format(sql.Literal(password)))
            connection.execute(Path("database/web_permissions.sql").read_text())
        environment = os.environ.copy()
        environment.pop("DATABASE_URL", None)
        environment.update(PGHOST="127.0.0.1", PGUSER="bicycle_web", PGPASSWORD=password)
        server = subprocess.Popen(
            [sys.executable, "-m", "uvicorn", "app:app", "--port", "0", "--no-access-log"],
            env=environment, stderr=subprocess.PIPE, text=True,
        )
        cls.addClassCleanup(server.stderr.close)
        cls.addClassCleanup(server.wait, timeout=10)
        cls.addClassCleanup(server.terminate)
        logs = []
        for line in server.stderr:
            logs.append(line)
            address = re.search(r"http://127\.0\.0\.1:\d+", line)
            if address:
                cls.url = address[0]
                return
        raise RuntimeError("".join(logs))

    def browser(self, username):
        browser = Browser(self.url)
        status, body = browser.login(username)
        self.assertEqual(status, 200, body)
        return browser

    def test_catalogue_and_model_crud(self):
        public = Browser(self.url)
        status, body = public.request("/bicycles?sort=serial&page=2")
        self.assertEqual(status, 200, body)
        self.assertIn("Предыдущая", body)
        self.assertEqual(public.request("/management/models")[0], 403)
        manager = self.browser("manager")
        self.assertEqual(manager.submit("/management/models", model="CRUD контроль")[0], 200)
        model_id = execute("SELECT bicycle_type_id FROM bicycle_types WHERE model = 'CRUD контроль'")[0][0]
        self.assertEqual(manager.submit(f"/management/models/{model_id}", action="save",
                                        model="CRUD модель", description="Описание")[0], 200)
        self.assertEqual(manager.submit(f"/management/models/{model_id}", action="delete")[0], 200)
        self.assertEqual(execute("SELECT model FROM bicycle_types WHERE bicycle_type_id = %s", (model_id,)), [])

    def test_customer_support_and_assigned_response(self):
        client = self.browser("client")
        support = self.browser("support")
        recipient = execute("SELECT employee_id FROM employees WHERE phone = '+7 (000) 731-28-13'")[0][0]
        status, body = client.submit("/staff/requests", recipient=recipient, text="Проверка работы поддержки")
        self.assertEqual(status, 200, body)
        request_id = execute("SELECT request_id FROM requests WHERE text = 'Проверка работы поддержки'")[0][0]
        status, body = support.submit(f"/requests/{request_id}/resolve", decision="approved", response="Проверено")
        self.assertEqual(status, 200, body)
        self.assertEqual(client.submit(f"/requests/{request_id}/resolve", decision="approved", response="нет")[0], 403)
        self.assertEqual(execute("SELECT status, response FROM requests WHERE request_id = %s", (request_id,)),
                         [("approved", "Проверено")])

    def test_no_tariff_rolls_back_booking_and_audit(self):
        model = execute("INSERT INTO bicycle_types (model) VALUES ('Без тарифа') RETURNING bicycle_type_id")[0][0]
        bicycle = execute("""
            INSERT INTO bicycles (station_id, bicycle_type_id, serial_number, purchase_date, purchase_price, status)
            VALUES (1, %s, 'TEST-NO-TARIFF', CURRENT_DATE, 20000, 'available') RETURNING bicycle_id
        """, (model,))[0][0]
        start = datetime.now(MOSCOW) + timedelta(days=2)
        end = start + timedelta(hours=1)
        client = self.browser("client")
        status, body = client.submit("/bookings", bicycle_id=bicycle, start_at=start.isoformat(), end_at=end.isoformat())
        self.assertEqual(status, 409, body)
        self.assertIn("тарифа", body)
        self.assertEqual(execute("SELECT rental_id FROM rentals WHERE bicycle_id = %s", (bicycle,)), [])
        self.assertEqual(execute("SELECT audit_id FROM audit_log WHERE new_row->>'bicycle_id' = %s", (str(bicycle),)), [])

    def test_booking_payment_issue_return_rollback_and_success(self):
        bicycle = execute("""
            INSERT INTO bicycles (station_id, bicycle_type_id, serial_number, purchase_date, purchase_price, status)
            VALUES (1, 1, 'TEST-HANDOVER', CURRENT_DATE, 20000, 'available') RETURNING bicycle_id
        """)[0][0]
        start = datetime.now(MOSCOW) + timedelta(days=1)
        end = start + timedelta(hours=1, minutes=1)
        client = self.browser("client")
        assistant = self.browser("assistant")
        status, body = client.submit("/bookings", bicycle_id=bicycle, start_at=start.isoformat(), end_at=end.isoformat())
        self.assertEqual(status, 200, body)
        rental = execute("SELECT rental_id FROM rentals WHERE bicycle_id = %s", (bicycle,))[0][0]
        self.assertEqual(execute("SELECT cost, status FROM payments WHERE rental_id = %s", (rental,)),
                         [(Decimal("600"), "awaiting_payment")])
        status, body = client.submit(f"/rentals/{rental}/payments", payment_type="rental_fee", method="qr_code")
        self.assertEqual(status, 200, body)
        self.assertEqual(client.submit(f"/rentals/{rental}/payments", payment_type="rental_fee", method="cash")[0], 409)
        with psycopg.connect() as connection:
            connection.execute("""
                UPDATE rentals SET start = now() - interval '1 minute', planned_end = now() + interval '30 minutes'
                WHERE rental_id = %s
            """, (rental,))
        status, body = assistant.submit(f"/rentals/{rental}/handover", action="issue")
        self.assertEqual(status, 200, body)
        execute("""
            CREATE FUNCTION test_reject_inspection() RETURNS trigger LANGUAGE plpgsql AS $$
            BEGIN
                RAISE EXCEPTION 'test rejected inspection' USING ERRCODE = 'check_violation';
            END;
            $$;
            CREATE TRIGGER test_return_failure BEFORE INSERT ON service_jobs
            FOR EACH ROW EXECUTE FUNCTION test_reject_inspection();
        """)
        try:
            self.assertEqual(assistant.submit(f"/rentals/{rental}/handover", action="return")[0], 503)
            self.assertEqual(execute("SELECT status FROM rentals WHERE rental_id = %s", (rental,)), [("active",)])
            self.assertEqual(execute("SELECT status FROM bicycles WHERE bicycle_id = %s", (bicycle,)), [("rented",)])
        finally:
            execute("DROP TRIGGER test_return_failure ON service_jobs; DROP FUNCTION test_reject_inspection()")
        execute("""
            UPDATE rentals SET start = now() - interval '65 minutes', planned_end = now() - interval '5 minutes'
            WHERE rental_id = %s
        """, (rental,))
        status, body = assistant.submit(f"/rentals/{rental}/handover", action="return")
        self.assertEqual(status, 200, body)
        self.assertEqual(execute("SELECT status FROM rentals WHERE rental_id = %s", (rental,)), [("completed",)])
        self.assertEqual(execute("SELECT job_type, status FROM service_jobs WHERE bicycle_id = %s", (bicycle,)),
                         [("inspection", "pending")])
        self.assertEqual(execute("""
            SELECT cost, status FROM payments WHERE rental_id = %s AND type = 'late_return_penalty'
        """, (rental,)), [(Decimal("600"), "overdue")])

    def test_replacement_prefers_same_model_then_refunds_for_other_model(self):
        bicycle_type = execute("""
            INSERT INTO bicycle_types (model) VALUES ('Контроль замены') RETURNING bicycle_type_id
        """)[0][0]
        tariff = execute("""
            INSERT INTO tariffs (bicycle_type_id, hourly_rate, daily_rate, status)
            VALUES (%s, 300, 1400, 'active') RETURNING tariff_id
        """, (bicycle_type,))[0][0]
        first, second = [row[0] for row in execute("""
            INSERT INTO bicycles (station_id, bicycle_type_id, serial_number, purchase_date, purchase_price, status)
            VALUES (1, %s, 'TEST-SOURCE', CURRENT_DATE, 20000, 'under_inspection'),
                   (1, %s, 'TEST-REPLACEMENT', CURRENT_DATE, 20000, 'available')
            RETURNING bicycle_id
        """, (bicycle_type, bicycle_type))]
        start = datetime.now(MOSCOW) - timedelta(minutes=5)
        end = start + timedelta(hours=2)
        with psycopg.connect() as connection:
            rental = insert_rental(connection, first, start, end)
        payment = execute("""
            INSERT INTO payments (rental_id, tariff_id, type, method, cost, status, paid_at)
            VALUES (%s, %s, 'rental_fee', 'cash', 600, 'paid', now())
            RETURNING payment_id
        """, (rental, tariff))[0][0]
        assistant = self.browser("assistant")
        status, body = assistant.submit(f"/rentals/{rental}/replacement")
        self.assertEqual(status, 200, body)
        self.assertEqual(execute("SELECT bicycle_id, status FROM rentals WHERE rental_id = %s", (rental,)),
                         [(second, "booked")])
        execute("UPDATE bicycles SET status = 'under_inspection' WHERE bicycle_id = %s", (second,))
        self.assertEqual(assistant.submit(f"/rentals/{rental}/replacement")[0], 409)
        self.assertEqual(execute("SELECT payment_id FROM payment_refunds WHERE payment_id = %s", (payment,)), [])
        status, body = assistant.submit(f"/rentals/{rental}/replacement", consent="true")
        self.assertEqual(status, 200, body)
        self.assertEqual(execute("SELECT status FROM rentals WHERE rental_id = %s", (rental,)), [("cancelled",)])
        self.assertEqual(execute("SELECT cost FROM payment_refunds WHERE payment_id = %s", (payment,)),
                         [(Decimal("600"),)])
        self.assertEqual(execute("""
            SELECT planned_end - start, payments.cost, payments.status
            FROM rentals JOIN payments USING (rental_id)
            WHERE rentals.status = 'booked' AND payments.cost = 0 AND rentals.customer_id = 1
        """), [(timedelta(hours=1), Decimal("0"), "paid")])

    def test_service_repair_and_company_payment(self):
        bicycle = execute("""
            INSERT INTO bicycles (station_id, bicycle_type_id, serial_number, purchase_date, purchase_price, status)
            VALUES (1, 1, 'TEST-WORKSHOP', CURRENT_DATE, 20000, 'available') RETURNING bicycle_id
        """)[0][0]
        mechanic = self.browser("mechanic")
        admin = self.browser("admin")
        status, body = mechanic.submit("/service-jobs/maintenance", bicycle_id=bicycle)
        self.assertEqual(status, 200, body)
        job = execute("SELECT service_job_id FROM service_jobs WHERE bicycle_id = %s", (bicycle,))[0][0]
        status, body = mechanic.submit(f"/service-jobs/{job}/change", action="start")
        self.assertEqual(status, 200, body)
        status, body = mechanic.submit(f"/service-jobs/{job}/damage", description="Тормоз",
                                       cause="Износ", responsibility="company", estimate="700")
        self.assertEqual(status, 200, body)
        status, body = mechanic.submit(f"/service-jobs/{job}/change", action="finish")
        self.assertEqual(status, 200, body)
        damage = execute("SELECT damage_case_id FROM damage_cases WHERE service_job_id = %s", (job,))[0][0]
        status, body = admin.submit(f"/damage/{damage}/review", decision="approved", cost="700")
        self.assertEqual(status, 200, body)
        charge = execute("SELECT damage_payment_id FROM damage_payments WHERE damage_case_id = %s", (damage,))[0][0]
        status, body = admin.submit(f"/damage-payments/{charge}/pay", method="bank_transfer")
        self.assertEqual(status, 200, body)
        repair = execute("SELECT service_job_id FROM service_jobs WHERE bicycle_id = %s AND job_type = 'repair'",
                         (bicycle,))[0][0]
        status, body = mechanic.submit(f"/service-jobs/{repair}/change", action="start")
        self.assertEqual(status, 200, body)
        status, body = mechanic.submit(f"/service-jobs/{repair}/change", action="finish")
        self.assertEqual(status, 200, body)
        self.assertEqual(execute("SELECT status FROM bicycles WHERE bicycle_id = %s", (bicycle,)), [("available",)])
        self.assertEqual(execute("SELECT cost, status FROM damage_payments WHERE damage_payment_id = %s", (charge,)),
                         [(Decimal("700"), "paid")])

    def test_staff_scope_and_write_off_audit(self):
        bicycle = execute("""
            INSERT INTO bicycles (station_id, bicycle_type_id, serial_number, purchase_date, purchase_price, status)
            VALUES (1, 1, 'TEST-WRITE-OFF', CURRENT_DATE, 20000, 'available') RETURNING bicycle_id
        """)[0][0]
        mechanic = self.browser("mechanic")
        admin = self.browser("admin")
        foreign_employee = execute("SELECT min(employee_id) FROM employees WHERE station_id = 2")[0][0]
        self.assertEqual(admin.submit(f"/staff/{foreign_employee}/activity", is_active="false")[0], 403)
        station_employee = execute("""
            SELECT max(employee_id) FROM employees JOIN positions USING (position_id)
            WHERE station_id = 1 AND name = 'rental_assistant'
        """)[0][0]
        status, body = admin.submit(f"/staff/{station_employee}/activity", is_active="false")
        self.assertEqual(status, 200, body)
        self.assertEqual(execute("SELECT is_active FROM employees WHERE employee_id = %s", (station_employee,)),
                         [(False,)])
        self.assertEqual(admin.submit(f"/staff/{station_employee}/activity", is_active="true")[0], 200)
        status, body = mechanic.submit("/write-offs", bicycle_id=bicycle, reason="Трещина рамы")
        self.assertEqual(status, 200, body)
        record = execute("SELECT write_off_request_id FROM write_off_requests WHERE bicycle_id = %s", (bicycle,))[0][0]
        status, body = admin.submit(f"/write-offs/{record}/review", decision="approved")
        self.assertEqual(status, 200, body)
        self.assertEqual(execute("SELECT status FROM bicycles WHERE bicycle_id = %s", (bicycle,)), [("written_off",)])
        self.assertEqual(execute("""
            SELECT operation, new_row->>'status' FROM audit_log
            WHERE table_name = 'write_off_requests' AND new_row->>'write_off_request_id' = %s
            ORDER BY audit_id
        """, (str(record),)), [("INSERT", "pending"), ("UPDATE", "approved")])

    def test_tariff_archival_and_bicycle_crud(self):
        manager = self.browser("manager")
        model_id = execute("INSERT INTO bicycle_types (model) VALUES ('Тарифная модель') RETURNING bicycle_type_id")[0][0]
        status, body = manager.submit("/management/tariffs", bicycle_type_id=model_id, hourly_rate=350, daily_rate=1500)
        self.assertEqual(status, 200, body)
        status, body = manager.submit("/management/tariffs", bicycle_type_id=model_id, hourly_rate=400, daily_rate=1800)
        self.assertEqual(status, 200, body)
        self.assertEqual(execute("""
            SELECT hourly_rate, status FROM tariffs WHERE bicycle_type_id = %s ORDER BY tariff_id
        """, (model_id,)), [(Decimal("350"), "archived"), (Decimal("400"), "active")])
        status, body = manager.submit("/management/bicycles", bicycle_type_id=model_id, station_id=1,
                                      serial_number="TEST-CRUD-BICYCLE", purchase_date="2026-10-10",
                                      purchase_price="15000.00")
        self.assertEqual(status, 200, body)
        bicycle_id = execute("SELECT bicycle_id FROM bicycles WHERE serial_number = 'TEST-CRUD-BICYCLE'")[0][0]
        status, body = manager.submit(f"/management/bicycles/{bicycle_id}", action="save",
                                      serial_number="TEST-RENAMED", purchase_date="2026-10-10", purchase_price=15000)
        self.assertEqual(status, 200, body)
        self.assertEqual(execute("SELECT serial_number FROM bicycles WHERE bicycle_id = %s", (bicycle_id,)), [
            ("TEST-RENAMED",),
        ])
        self.assertEqual(manager.submit(f"/management/bicycles/{bicycle_id}", action="delete")[0], 200)
        self.assertEqual(execute("SELECT bicycle_id FROM bicycles WHERE bicycle_id = %s", (bicycle_id,)), [])
