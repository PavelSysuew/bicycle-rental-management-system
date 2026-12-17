-- psql -v rental_count=600 -f database/load_history.sql
\set ON_ERROR_STOP on
BEGIN;
CREATE TEMP TABLE load_options (rental_count integer CHECK (rental_count BETWEEN 1 AND 1000000))
ON COMMIT DROP;
INSERT INTO load_options VALUES (:'rental_count');

INSERT INTO customers (forename, surname, phone, created_at)
SELECT 'Клиент', 'Учебный ' || number, '+7 (000) 300-' || lpad(number::text, 4, '0'),
       TIMESTAMPTZ '2024-01-01 09:00+03'
FROM generate_series(1, LEAST(:rental_count, 800)) AS number;

WITH fleet AS (
    SELECT number, bicycle_type_id, station_id
    FROM generate_series(1, 200) AS number
    JOIN LATERAL (
        SELECT station_id FROM stations WHERE status = 'operational'
        ORDER BY station_id OFFSET ((number - 1) % 4) LIMIT 1
    ) AS station ON true
    JOIN LATERAL (
        SELECT bicycle_type_id FROM tariffs WHERE status = 'active'
        ORDER BY bicycle_type_id OFFSET ((number - 1) % 13) LIMIT 1
    ) AS tariff ON true
)
INSERT INTO bicycles (station_id, bicycle_type_id, serial_number, purchase_date, purchase_price, status)
SELECT station_id, bicycle_type_id, 'H24V' || lpad(number::text, 6, '0'),
       DATE '2024-01-03', 26000 + 137 * number, 'available'
FROM fleet;

CREATE TEMP TABLE history_slots ON COMMIT DROP AS
WITH fleet AS (
    SELECT bicycle_id, station_id, bicycle_type_id,
           row_number() OVER (ORDER BY serial_number) AS position
    FROM bicycles WHERE serial_number LIKE 'H24V%'
), people AS (
    SELECT customer_id, row_number() OVER (ORDER BY customer_id) AS position
    FROM customers WHERE phone LIKE '+7 (000) 300-%'
), slots AS (
    SELECT number, bicycle_id, station_id, bicycle_type_id, customer_id,
           TIMESTAMPTZ '2024-01-15 10:00+03'
             + ((number - 1) / 800) * INTERVAL '1 day'
             + (((number - 1) / 200) % 4) * INTERVAL '2 hours' AS starts_at
    FROM generate_series(1, :rental_count) AS number
    JOIN fleet ON fleet.position = (number - 1) % 200 + 1
    JOIN people ON people.position = (number * 43 + (number - 1) / 200) % LEAST(:rental_count, 800) + 1
)
SELECT slots.*, starts_at + INTERVAL '1 hour' AS ends_at,
       starts_at + INTERVAL '1 hour' + ((number % 9) - 5) * INTERVAL '1 minute' AS returned_at,
       assistant.employee_id AS assistant_id, mechanic.employee_id AS mechanic_id,
       tariff.tariff_id, tariff.hourly_rate
FROM slots
JOIN LATERAL (
    SELECT employee_id FROM employees JOIN positions USING (position_id)
    WHERE employees.station_id = slots.station_id AND positions.name = 'rental_assistant'
    ORDER BY employee_id LIMIT 1
) AS assistant ON true
JOIN LATERAL (
    SELECT employee_id FROM employees JOIN positions USING (position_id)
    WHERE employees.station_id = slots.station_id AND positions.name = 'mechanic'
    ORDER BY employee_id LIMIT 1
) AS mechanic ON true
JOIN LATERAL (
    SELECT tariff_id, hourly_rate FROM tariffs
    WHERE tariffs.bicycle_type_id = slots.bicycle_type_id AND status = 'active'
    ORDER BY tariff_id LIMIT 1
) AS tariff ON true;

DO $$
BEGIN
    IF (SELECT count(*) FROM history_slots) <> (SELECT rental_count FROM load_options) THEN
        RAISE EXCEPTION 'Missing demo customers, stations, staff or tariffs';
    END IF;
END;
$$;

WITH inserted AS (
    INSERT INTO rentals (customer_id, bicycle_id, station_id, start, planned_end, actual_end,
                         issued_by, accepted_by, status)
    SELECT customer_id, bicycle_id, station_id, starts_at, ends_at, returned_at,
           assistant_id, assistant_id, 'completed'
    FROM history_slots
    RETURNING rental_id, bicycle_id, start
)
INSERT INTO payments (rental_id, tariff_id, type, method, cost, status, paid_at)
SELECT rental_id, tariff_id, 'rental_fee',
       (ARRAY['cash', 'bank_card', 'qr_code'])[number % 3 + 1], hourly_rate, 'paid', start
FROM inserted JOIN history_slots ON inserted.bicycle_id = history_slots.bicycle_id
                                AND inserted.start = history_slots.starts_at;

INSERT INTO service_jobs (bicycle_id, employee_id, job_type, started_at, finished_at, status)
SELECT bicycle_id, mechanic_id, 'inspection', returned_at,
       returned_at + INTERVAL '5 minutes', 'completed'
FROM history_slots;
COMMIT;
ANALYZE;
