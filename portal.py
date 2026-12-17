import os
import re
import secrets
from datetime import datetime
from decimal import Decimal
from pathlib import Path
from zoneinfo import ZoneInfo

import psycopg
from fastapi import APIRouter, Form, HTTPException, Request
from fastapi.responses import HTMLResponse, RedirectResponse
from fastapi.templating import Jinja2Templates
from psycopg.rows import dict_row

import portal_queries as queries
import staff_queries
import payment_queries

router = APIRouter()
templates = Jinja2Templates(directory=Path(__file__).resolve().parent / "templates")
MOSCOW = ZoneInfo("Europe/Moscow")
LOCAL_DATABASE_URL = "postgresql://bicycle_web@127.0.0.1:5432/bicycle_rental"

# Эти пароли публичны и относятся только к демонстрационным записям из data.sql.
DEMO_ACCOUNTS = {
    "client": ("Клиент", "customer", "+7 (000) 621-43-08", "demo-client"),
    "assistant": ("Ассистент", "rental_assistant", "+7 (000) 240-61-32", "demo-assistant"),
    "mechanic": ("Механик", "mechanic", "+7 (000) 609-84-51", "demo-mechanic"),
    "admin": ("Администратор пункта", "station_administrator", "+7 (000) 495-27-68", "demo-admin"),
    "manager": ("Управляющий сетью", "network_manager", "+7 (000) 291-58-47", "demo-manager"),
    "support": ("Специалист поддержки", "technical_support_specialist", "+7 (000) 731-28-13", "demo-support"),
}

RENTAL_COLUMNS = (
    ("rental_id", "№"), ("model", "Модель"), ("address", "Пункт"),
    ("start", "Начало"), ("planned_end", "Окончание"), ("status", "Статус"),
)
WRITE_OFF_COLUMNS = (
    ("serial_number", "Велосипед"), ("reason", "Причина"), ("status", "Статус"),
)

LABELS = {
    "available": "Готов к выдаче", "under_maintenance": "На обслуживании",
    "under_inspection": "На осмотре", "under_repair": "В ремонте",
    "rented": "Выдан", "written_off": "Списан", "operational": "Работает",
    "temporarily_closed": "Временно закрыт", "permanently_closed": "Закрыт",
    "booked": "Забронирован", "active": "В прокате", "cancelled": "Отменён",
    "completed": "Завершён", "pending": "Ожидает", "in_progress": "В работе",
    "approved": "Одобрен", "rejected": "Отклонён", "paid": "Оплачен",
    "awaiting_payment": "Ожидает оплаты", "overdue": "Просрочен",
    "rental_fee": "Оплата проката", "late_return_penalty": "Штраф за просрочку",
    "inspection": "Осмотр", "scheduled_maintenance": "Плановое обслуживание",
    "repair": "Ремонт", "customer": "Клиент", "company": "Компания",
}


def display_value(value):
    if value is None:
        return "—"
    if isinstance(value, bool):
        return "Да" if value else "Нет"
    if isinstance(value, datetime):
        return value.astimezone(MOSCOW).strftime("%d.%m.%Y %H:%M")
    return LABELS.get(value, value)


templates.env.filters["display"] = display_value


def connect_database():
    url = os.environ.get("DATABASE_URL")
    if url is None:
        url = "" if os.environ.get("PGHOST") else LOCAL_DATABASE_URL
    return psycopg.connect(url, row_factory=dict_row)


def local_datetime(value):
    parsed = datetime.fromisoformat(value)
    return parsed if parsed.tzinfo is not None else parsed.replace(tzinfo=MOSCOW)


def csrf_token(request):
    if "csrf_token" not in request.session:
        request.session["csrf_token"] = secrets.token_urlsafe(32)
    return request.session["csrf_token"]


def check_csrf(request, token):
    if not secrets.compare_digest(csrf_token(request).encode(), token.encode()):
        raise HTTPException(403, "Обновите страницу и повторите действие.")


def find_account(connection, username):
    demo_account = DEMO_ACCOUNTS.get(username)
    if demo_account is None:
        return None

    label, role, phone, _ = demo_account
    if role == "customer":
        person = connection.execute(queries.CUSTOMER_ACCOUNT, (phone,)).fetchone()
    else:
        person = connection.execute(queries.EMPLOYEE_ACCOUNT, (phone, role)).fetchone()
    if person is not None:
        person["role"] = role
        person["label"] = label
    return person


def require_role(connection, request, role):
    person = find_account(connection, request.session.get("account"))
    if person is None or person["role"] != role:
        raise HTTPException(403, "У этой учётной записи нет доступа к действию.")
    return person


def login_page(request, error=None, status_code=200):
    return templates.TemplateResponse(
        request=request,
        name="login.html",
        context={"accounts": DEMO_ACCOUNTS, "csrf": csrf_token(request), "error": error},
        status_code=status_code,
    )


@router.get("/login", response_class=HTMLResponse)
def login(request: Request):
    return login_page(request)


@router.post("/login")
def sign_in(request: Request, username: str = Form(), password: str = Form(), csrf: str = Form()):
    check_csrf(request, csrf)
    username = username.strip().lower()
    account = DEMO_ACCOUNTS.get(username)
    if account is None or not secrets.compare_digest(account[3].encode(), password.encode()):
        return login_page(request, "Проверьте логин и пароль.", 401)

    with connect_database() as connection:
        person = find_account(connection, username)
    if person is None:
        return login_page(request, "Эта демонстрационная запись отсутствует в базе.", 403)

    request.session.clear()
    request.session["account"] = username
    return RedirectResponse("/dashboard", status_code=303)


@router.post("/logout")
def sign_out(request: Request, csrf: str = Form()):
    check_csrf(request, csrf)
    request.session.clear()
    return RedirectResponse("/login", status_code=303)


def dashboard_sections(connection, person, request):
    sections = []

    def add(title, columns, statement, parameters=(), actions=None):
        page_key = f"page_{len(sections) + 1}"
        page_text = request.query_params.get(page_key, "1")
        page = int(page_text) if re.fullmatch(r"[1-9][0-9]{0,3}", page_text) else 1
        rows = connection.execute(statement + " LIMIT 21 OFFSET %s", (*parameters, (page - 1) * 20)).fetchall()
        sections.append({
            "title": title, "columns": columns, "rows": rows[:20], "actions": actions,
            "previous": request.url.include_query_params(**{page_key: page - 1}) if page > 1 else None,
            "next": request.url.include_query_params(**{page_key: page + 1}) if len(rows) > 20 else None,
        })

    role = person["role"]
    station = (person["station_id"],)
    person_id = (person["person_id"],)
    if role == "customer":
        add("Мои прокаты", RENTAL_COLUMNS, queries.CUSTOMER_RENTALS, person_id)
        add("Мои платежи", (
            ("rental_id", "Прокат №"), ("type", "Тип"), ("cost", "Сумма, ₽"), ("status", "Статус"),
        ), queries.CUSTOMER_PAYMENTS, person_id, "payments")
        add("Мои запросы в поддержку", (
            ("request_id", "№"), ("text", "Запрос"), ("status", "Статус"), ("response", "Ответ"),
        ), queries.CUSTOMER_REQUESTS, person_id)
    elif role == "rental_assistant":
        add("Прокаты моего пункта", RENTAL_COLUMNS, queries.STATION_RENTALS, station, "rentals")
        add("Велосипеды моего пункта", (
            ("model", "Модель"), ("serial_number", "Велосипед"), ("status", "Состояние"),
        ), queries.STATION_BICYCLES, station)
    elif role == "mechanic":
        add("Технические работы", (
            ("serial_number", "Велосипед"), ("job_type", "Работа"),
            ("status", "Статус"), ("started_at", "Начало"),
        ), queries.SERVICE_JOBS, station, "jobs")
        add("Заявки на списание", WRITE_OFF_COLUMNS, queries.WRITE_OFF_REQUESTS, station)
    elif role == "station_administrator":
        add("Прокаты моего пункта", RENTAL_COLUMNS, queries.STATION_RENTALS, station)
        add("Финансы пункта", (
            ("rental_revenue", "Прокат, ₽"), ("penalty_revenue", "Штрафы, ₽"),
            ("refunds", "Возвраты, ₽"), ("total_revenue", "Выручка, ₽"),
        ), staff_queries.STATION_FINANCES, station)
        add("Сотрудники пункта", (
            ("forename", "Имя"), ("surname", "Фамилия"), ("position", "Должность"), ("is_active", "Работает"),
        ), staff_queries.STATION_STAFF, station, "station_staff")
        add("Заявки на списание", WRITE_OFF_COLUMNS, queries.WRITE_OFF_REQUESTS, station, "write_offs")
        add("Повреждения", (
            ("serial_number", "Велосипед"), ("description", "Повреждение"),
            ("responsibility", "Ответственный"), ("status", "Статус"),
        ), queries.DAMAGE_CASES, station, "damage")
        add("Расходы компании на повреждения", (
            ("serial_number", "Велосипед"), ("description", "Повреждение"),
            ("cost", "Сумма, ₽"), ("status", "Статус"),
        ), staff_queries.COMPANY_DAMAGE_CHARGES, station, "company_payments")
    elif role == "network_manager":
        add("Сводка по сети", (
            ("address", "Пункт"), ("status", "Статус"), ("bookings", "Брони"),
            ("completed", "Завершено"), ("refunds", "Возвраты, ₽"), ("revenue", "Выручка, ₽"),
        ), queries.NETWORK_SUMMARY)
        add("Состояние парка", (
            ("address", "Пункт"), ("fleet_count", "Всего"),
            ("available_count", "Готовы к выдаче"), ("workshop_count", "На осмотре или обслуживании"),
        ), staff_queries.NETWORK_INCIDENTS)
        add("Сотрудники сети", (
            ("forename", "Имя"), ("surname", "Фамилия"), ("position", "Должность"), ("address", "Пункт"),
        ), staff_queries.NETWORK_STAFF)
        add("Рейтинг моделей", (
            ("revenue_rank", "Место"), ("model", "Модель"), ("rental_revenue", "Выручка, ₽"),
        ), "SELECT * FROM model_revenue_ranking ORDER BY revenue_rank, model")
        add("Просрочки по пунктам", (
            ("address", "Пункт"), ("completed_rentals", "Завершено"),
            ("late_returns", "Просрочено"), ("late_return_percent", "Доля, %"),
        ), "SELECT * FROM station_return_report ORDER BY late_return_percent DESC NULLS LAST, address")
    if role in ("rental_assistant", "station_administrator"):
        add("Мои обращения в поддержку", (
            ("request_id", "№"), ("text", "Запрос"), ("status", "Статус"), ("response", "Ответ"),
        ), staff_queries.EMPLOYEE_REQUESTS, person_id)
    return sections


@router.get("/dashboard", response_class=HTMLResponse)
def dashboard(request: Request):
    with connect_database() as connection:
        person = find_account(connection, request.session.get("account"))
        if person is None:
            return RedirectResponse("/login", status_code=303)

        sections = dashboard_sections(connection, person, request)
        requests = []
        bicycles = []
        specialists = []
        if person["role"] == "technical_support_specialist":
            requests = connection.execute(queries.SUPPORT_REQUESTS, (person["person_id"],)).fetchall()
        if person["role"] == "mechanic":
            bicycles = connection.execute(queries.STATION_BICYCLES, (person["station_id"],)).fetchall()
        if person["role"] in ("customer", "rental_assistant", "station_administrator"):
            specialists = connection.execute(staff_queries.SUPPORT_SPECIALISTS).fetchall()

    return templates.TemplateResponse(
        request=request,
        name="dashboard.html",
        context={
            "person": person,
            "sections": sections,
            "support_requests": requests,
            "station_bicycles": bicycles,
            "support_specialists": specialists,
            "csrf": csrf_token(request),
            "message": request.session.pop("message", None),
        },
    )


@router.post("/bookings")
def book_bicycle(
    request: Request,
    bicycle_id: int = Form(),
    start_at: str = Form(),
    end_at: str = Form(),
    csrf: str = Form(),
):
    check_csrf(request, csrf)
    try:
        start = local_datetime(start_at)
        end = local_datetime(end_at)
    except ValueError as error:
        raise HTTPException(400, "Проверьте дату и время проката.") from error
    if start >= end or start <= datetime.now(MOSCOW):
        raise HTTPException(400, "Выберите будущий интервал. Окончание должно быть позже начала.")

    with connect_database() as connection:
        # Блокируем велосипед и перепроверяем расписание отдельной командой.
        connection.execute("SET TRANSACTION ISOLATION LEVEL READ COMMITTED")
        person = require_role(connection, request, "customer")
        connection.execute(queries.LOCK_BICYCLE, (bicycle_id,))
        booking = connection.execute(queries.CREATE_BOOKING, {
            "customer_id": person["person_id"],
            "bicycle_id": bicycle_id,
            "start": start,
            "end": end,
        }).fetchone()
        if booking is None:
            raise HTTPException(409, "Велосипед недоступен на это время. Выберите другой интервал.")
        if connection.execute(payment_queries.ADD_RENTAL_FEE, (booking["rental_id"],)).fetchone() is None:
            raise HTTPException(409, "Для этой модели нет действующего тарифа.")

    request.session["message"] = f"Бронь №{booking['rental_id']} создана."
    return RedirectResponse("/dashboard", status_code=303)


@router.post("/requests/{request_id}/resolve")
def resolve_request(
    request: Request,
    request_id: int,
    decision: str = Form(),
    response: str = Form(),
    csrf: str = Form(),
):
    check_csrf(request, csrf)
    response = response.strip()
    if decision not in ("approved", "rejected") or not 1 <= len(response) <= 1000:
        raise HTTPException(400, "Выберите решение и напишите ответ длиной до 1000 символов.")

    with connect_database() as connection:
        person = require_role(connection, request, "technical_support_specialist")
        saved = connection.execute(
            queries.RESOLVE_REQUEST, (decision, response, request_id, person["person_id"])
        ).fetchone()
        if saved is None:
            raise HTTPException(409, "Запрос уже рассмотрен или назначен другому специалисту.")

    request.session["message"] = f"Ответ на запрос №{request_id} сохранён."
    return RedirectResponse("/dashboard", status_code=303)


def staff_parameters(person, record_id):
    return {"record": record_id, "station": person["station_id"], "employee": person["person_id"]}


def finish_action(request, message):
    request.session["message"] = message
    return RedirectResponse("/dashboard", status_code=303)


def payment_method(method):
    if method not in ("cash", "bank_card", "bank_transfer", "qr_code"):
        raise HTTPException(400, "Выберите способ оплаты.")
    return method


@router.post("/rentals/{rental_id}/payments")
def pay_rental(
    request: Request,
    rental_id: int,
    payment_type: str = Form(),
    method: str = Form(),
    csrf: str = Form(),
):
    check_csrf(request, csrf)
    method = payment_method(method)
    if payment_type not in ("rental_fee", "late_return_penalty"):
        raise HTTPException(400, "Проверьте вид платежа.")
    with connect_database() as connection:
        person = find_account(connection, request.session.get("account"))
        if person is None or person["role"] not in ("customer", "rental_assistant"):
            raise HTTPException(403, "У этой учётной записи нет доступа к оплате.")
        rental = connection.execute(payment_queries.LOCK_PAYMENT_RENTAL, (rental_id,)).fetchone()
        if rental is None:
            raise HTTPException(404, "Прокат не найден.")
        if person["role"] == "customer" and rental["customer_id"] != person["person_id"]:
            raise HTTPException(403, "Этот прокат оформлен на другого клиента.")
        if person["role"] == "rental_assistant" and rental["station_id"] != person["station_id"]:
            raise HTTPException(403, "Этот прокат относится к другому пункту.")
        if payment_type == "rental_fee":
            if rental["status"] != "booked" or not rental["can_pay"]:
                raise HTTPException(409, "Эту бронь уже нельзя оплатить.")
            connection.execute(payment_queries.ADD_RENTAL_FEE, (rental_id,))
        paid = connection.execute(payment_queries.RECORD_PAYMENT, (method, rental_id, payment_type)).fetchone()
        if paid is None:
            raise HTTPException(409, "Платёж уже внесён или начисление отсутствует.")
    return finish_action(request, "Оплата зарегистрирована.")


@router.post("/rentals/{rental_id}/replacement")
def replace_bicycle(request: Request, rental_id: int, csrf: str = Form(), consent: bool = Form(False)):
    check_csrf(request, csrf)
    try:
        with connect_database() as connection:
            person = require_role(connection, request, "rental_assistant")
            parameters = staff_parameters(person, rental_id)
            locked = connection.execute(
                staff_queries.LOCK_RENTAL_BICYCLE, (rental_id, person["station_id"])
            ).fetchone()
            if locked is None:
                raise HTTPException(403, "Этот прокат не относится к вашему пункту.")
            source = connection.execute(staff_queries.FIND_REPLACEMENT_SOURCE, parameters).fetchone()
            if source is None:
                raise HTTPException(409, "Замена доступна в интервале брони, если исходный велосипед нельзя выдать.")
            parameters.update(source)
            replacement = connection.execute(staff_queries.FIND_REPLACEMENT_BICYCLE, parameters).fetchone()
            if replacement is None:
                raise HTTPException(409, "В пункте нет доступного велосипеда для замены.")
            if replacement["same_model"]:
                connection.execute(staff_queries.REPLACE_SAME_MODEL, (replacement["bicycle_id"], rental_id))
                message = f"В брони №{rental_id} указан велосипед {replacement['serial_number']} той же модели."
            else:
                if not consent:
                    raise HTTPException(409, f"Доступна другая модель ({replacement['serial_number']}). Сначала подтвердите согласие клиента на бесплатный час.")
                connection.execute("UPDATE rentals SET status = 'cancelled' WHERE rental_id = %s", (rental_id,))
                parameters.update(starts_at=replacement["starts_at"], ends_at=replacement["ends_at"],
                                  replacement_id=replacement["bicycle_id"])
                new_rental = connection.execute(staff_queries.ADD_FREE_RENTAL, parameters).fetchone()
                saved = connection.execute(staff_queries.ADD_FREE_RENTAL_FEE, (
                    new_rental["rental_id"], replacement["bicycle_type_id"],
                )).fetchone()
                if saved is None:
                    raise HTTPException(409, "Действующий тариф для замены изменился. Повторите выбор.")
                connection.execute(staff_queries.REFUND_PAID_RENTAL, (rental_id,))
                message = f"Создана бесплатная бронь №{new_rental['rental_id']} на один час."
    except (psycopg.errors.LockNotAvailable, psycopg.errors.ExclusionViolation) as error:
        raise HTTPException(409, "Расписание велосипеда изменилось. Повторите попытку.") from error
    return finish_action(request, message)


@router.post("/rentals/{rental_id}/handover")
def handover(
    request: Request,
    rental_id: int,
    action: str = Form(),
    csrf: str = Form(),
):
    check_csrf(request, csrf)
    if action not in ("issue", "return"):
        raise HTTPException(400, "Выберите выдачу или возврат.")

    with connect_database() as connection:
        person = require_role(connection, request, "rental_assistant")
        parameters = staff_parameters(person, rental_id)
        bicycle = connection.execute(
            staff_queries.LOCK_RENTAL_BICYCLE, (rental_id, person["station_id"])
        ).fetchone()
        if bicycle is None:
            raise HTTPException(403, "Этот прокат не относится к вашему пункту.")

        if action == "issue":
            updated = connection.execute(staff_queries.ISSUE_RENTAL, parameters).fetchone()
            if updated is None:
                raise HTTPException(409, "Выдать можно доступный велосипед по оплаченной брони в её интервале и в работающем пункте.")
            connection.execute(staff_queries.SET_BICYCLE_STATUS, ("rented", bicycle["bicycle_id"]))
        else:
            updated = connection.execute(staff_queries.RETURN_RENTAL, parameters).fetchone()
            if updated is None:
                raise HTTPException(409, "Вернуть можно велосипед, который сейчас в этом прокате.")
            connection.execute(staff_queries.SET_BICYCLE_STATUS, ("under_inspection", bicycle["bicycle_id"]))
            connection.execute(staff_queries.ADD_INSPECTION, (bicycle["bicycle_id"],))
            connection.execute(payment_queries.ADD_LATE_RETURN_PENALTY, (rental_id,))

    message = "Велосипед выдан." if action == "issue" else "Возврат сохранён. Создана задача на осмотр."
    return finish_action(request, message)


JOB_BICYCLE_STATUSES = {
    "inspection": "under_inspection",
    "scheduled_maintenance": "under_maintenance",
    "repair": "under_repair",
}


@router.post("/service-jobs/{job_id}/change")
def change_service_job(request: Request, job_id: int, action: str = Form(), csrf: str = Form()):
    check_csrf(request, csrf)
    if action not in ("start", "finish"):
        raise HTTPException(400, "Выберите начало или завершение работы.")

    with connect_database() as connection:
        person = require_role(connection, request, "mechanic")
        locked = connection.execute(
            staff_queries.LOCK_JOB_BICYCLE, (job_id, person["station_id"])
        ).fetchone()
        if locked is None:
            raise HTTPException(403, "Эта работа не относится к вашему пункту.")

        statement = staff_queries.START_JOB if action == "start" else staff_queries.COMPLETE_JOB
        job = connection.execute(statement, staff_parameters(person, job_id)).fetchone()
        if job is None:
            raise HTTPException(409, "Работа уже изменилась, назначена другому механику или велосипед занят.")

        if action == "start":
            connection.execute(
                staff_queries.SET_BICYCLE_STATUS, (JOB_BICYCLE_STATUSES[job["job_type"]], job["bicycle_id"])
            )
        else:
            connection.execute(staff_queries.RELEASE_BICYCLE, (job["bicycle_id"],))

    return finish_action(request, "Работа начата." if action == "start" else "Работа завершена.")


@router.post("/service-jobs/{job_id}/damage")
def report_damage(
    request: Request,
    job_id: int,
    description: str = Form(),
    cause: str = Form(),
    responsibility: str = Form(),
    csrf: str = Form(),
    estimate: Decimal | None = Form(None, ge=0, max_digits=12, decimal_places=2),
):
    check_csrf(request, csrf)
    if not description.strip() or not cause.strip() or responsibility not in ("customer", "company"):
        raise HTTPException(400, "Укажите описание, причину и ответственного.")

    with connect_database() as connection:
        person = require_role(connection, request, "mechanic")
        locked = connection.execute(
            staff_queries.LOCK_JOB_BICYCLE, (job_id, person["station_id"])
        ).fetchone()
        if locked is None:
            raise HTTPException(403, "Эта работа не относится к вашему пункту.")
        parameters = staff_parameters(person, job_id)
        details = description.strip()
        if estimate is not None:
            details += f" (оценка ремонта: {estimate:.2f} ₽)"
        parameters.update(description=details, cause=cause.strip(), responsibility=responsibility)
        saved = connection.execute(staff_queries.REPORT_DAMAGE, parameters).fetchone()
        if saved is None:
            raise HTTPException(409, "Повреждение можно добавить к своей текущей работе. За повреждение при плановом обслуживании отвечает компания.")

    return finish_action(request, "Повреждение зарегистрировано и ожидает рассмотрения.")


@router.post("/service-jobs/maintenance")
def schedule_maintenance(request: Request, bicycle_id: int = Form(), csrf: str = Form()):
    check_csrf(request, csrf)
    with connect_database() as connection:
        person = require_role(connection, request, "mechanic")
        if connection.execute(staff_queries.LOCK_STATION_BICYCLE, (bicycle_id, person["station_id"])).fetchone() is None:
            raise HTTPException(403, "Этот велосипед не относится к вашему пункту.")
        if connection.execute(staff_queries.SCHEDULE_MAINTENANCE, (bicycle_id,)).fetchone() is None:
            raise HTTPException(409, "Обслуживание уже запланировано или велосипед списан.")
    return finish_action(request, "Плановое обслуживание назначено.")


@router.post("/write-offs")
def submit_write_off(request: Request, bicycle_id: int = Form(), reason: str = Form(), csrf: str = Form()):
    check_csrf(request, csrf)
    if not reason.strip():
        raise HTTPException(400, "Укажите причину списания.")
    with connect_database() as connection:
        person = require_role(connection, request, "mechanic")
        locked = connection.execute(
            staff_queries.LOCK_STATION_BICYCLE, (bicycle_id, person["station_id"])
        ).fetchone()
        if locked is None:
            raise HTTPException(403, "Этот велосипед не относится к вашему пункту.")
        parameters = staff_parameters(person, bicycle_id)
        parameters["reason"] = reason.strip()
        saved = connection.execute(staff_queries.SUBMIT_WRITE_OFF, parameters).fetchone()
        if saved is None:
            raise HTTPException(409, "По велосипеду уже есть открытая заявка или он списан.")
    return finish_action(request, "Заявка на списание отправлена администратору.")


@router.post("/write-offs/{record_id}/review")
def review_write_off(
    request: Request, record_id: int, decision: str = Form(), note: str = Form(""), csrf: str = Form(),
):
    check_csrf(request, csrf)
    if decision not in ("approved", "rejected"):
        raise HTTPException(400, "Выберите решение по заявке.")
    with connect_database() as connection:
        person = require_role(connection, request, "station_administrator")
        locked = connection.execute(
            staff_queries.LOCK_WRITE_OFF_BICYCLE, (record_id, person["station_id"])
        ).fetchone()
        if locked is None:
            raise HTTPException(403, "Эта заявка не относится к вашему пункту.")
        parameters = staff_parameters(person, record_id)
        parameters.update(decision=decision, note=note.strip() or None)
        saved = connection.execute(staff_queries.DECIDE_WRITE_OFF, parameters).fetchone()
        if saved is None:
            raise HTTPException(409, "Заявка уже рассмотрена либо велосипед занят, списан или имеет незавершённые работы.")
        if decision == "approved":
            connection.execute(staff_queries.SET_BICYCLE_STATUS, ("written_off", saved["bicycle_id"]))
        else:
            connection.execute(staff_queries.RELEASE_BICYCLE, (saved["bicycle_id"],))
    return finish_action(request, "Решение по заявке на списание сохранено.")


@router.post("/damage/{record_id}/review")
def review_damage(
    request: Request, record_id: int, decision: str = Form(), transfer: bool = Form(False), csrf: str = Form(),
    cost: Decimal | None = Form(None, ge=0, max_digits=12, decimal_places=2),
):
    check_csrf(request, csrf)
    if decision not in ("approved", "rejected"):
        raise HTTPException(400, "Выберите решение по повреждению.")
    with connect_database() as connection:
        person = require_role(connection, request, "station_administrator")
        locked = connection.execute(
            staff_queries.LOCK_DAMAGE_BICYCLE, (record_id, person["station_id"])
        ).fetchone()
        if locked is None:
            raise HTTPException(403, "Повреждение относится к другому пункту.")
        parameters = staff_parameters(person, record_id)
        parameters.update(decision=decision, transfer=transfer and decision == "approved")
        saved = connection.execute(staff_queries.REVIEW_DAMAGE, parameters).fetchone()
        if saved is None:
            raise HTTPException(409, "Повреждение уже рассмотрено, относится к другому пункту, имеет платёж или требует указать ответственного.")
        if decision == "approved":
            if saved["responsibility"] == "company":
                if cost is None:
                    raise HTTPException(400, "Укажите утверждённую стоимость ремонта за счёт компании.")
                connection.execute(staff_queries.ADD_COMPANY_DAMAGE_CHARGE, (record_id, cost))
            connection.execute(staff_queries.SCHEDULE_REPAIR, (saved["bicycle_id"],))
        else:
            connection.execute(staff_queries.RELEASE_BICYCLE, (saved["bicycle_id"],))
    return finish_action(request, "Решение по повреждению сохранено.")


@router.post("/damage-payments/{record_id}/pay")
def pay_company_damage(request: Request, record_id: int, method: str = Form(), csrf: str = Form()):
    check_csrf(request, csrf)
    method = payment_method(method)
    with connect_database() as connection:
        person = require_role(connection, request, "station_administrator")
        parameters = staff_parameters(person, record_id)
        parameters["method"] = method
        if connection.execute(staff_queries.RECORD_COMPANY_DAMAGE_PAYMENT, parameters).fetchone() is None:
            raise HTTPException(409, "Платёж уже внесён или относится к другому пункту.")
    return finish_action(request, "Оплата ремонта компанией зарегистрирована.")


@router.post("/staff/{record_id}/activity")
def change_employee_activity(request: Request, record_id: int, is_active: bool = Form(), csrf: str = Form()):
    check_csrf(request, csrf)
    with connect_database() as connection:
        person = require_role(connection, request, "station_administrator")
        parameters = staff_parameters(person, record_id)
        parameters["is_active"] = is_active
        saved = connection.execute(staff_queries.CHANGE_STATION_STAFF, parameters).fetchone()
        if saved is None:
            raise HTTPException(403, "Этот сотрудник не относится к вашему пункту или отделу.")
    return finish_action(request, "Статус сотрудника обновлён.")


@router.post("/staff/requests")
def send_staff_request(request: Request, recipient: int = Form(), text: str = Form(), csrf: str = Form()):
    check_csrf(request, csrf)
    message = text.strip()
    if not 1 <= len(message) <= 1000:
        raise HTTPException(400, "Напишите сообщение длиной до 1000 символов.")
    with connect_database() as connection:
        person = find_account(connection, request.session.get("account"))
        if person is None or person["role"] not in ("customer", "rental_assistant", "station_administrator"):
            raise HTTPException(403, "У этой учётной записи нет доступа к действию.")
        statement = queries.SEND_CUSTOMER_REQUEST if person["role"] == "customer" else staff_queries.SEND_REQUEST
        saved = connection.execute(statement, (person["person_id"], message, recipient)).fetchone()
        if saved is None:
            raise HTTPException(409, "Выберите работающего специалиста поддержки.")
    return finish_action(request, "Запрос отправлен в поддержку.")
