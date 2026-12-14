-- Перенос отправителей запросов без пересоздания таблиц.
BEGIN;
SET LOCAL lock_timeout TO '5s';

DO $$
DECLARE
    ambiguous_count bigint;
    missing_count bigint;
BEGIN
    IF current_database() NOT IN ('bicycle_rental', 'bicycle_rental_test') THEN
        RAISE EXCEPTION 'Миграция предназначена для bicycle_rental или bicycle_rental_test. Текущая БД: %',
            current_database();
    END IF;

    IF to_regclass('public.requests') IS NULL THEN
        CREATE TABLE public.requests (
            request_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
            sent_by_customer_id integer REFERENCES public.customers (customer_id),
            sent_by_employee_id integer REFERENCES public.employees (employee_id),
            received_by integer REFERENCES public.employees (employee_id),
            text text NOT NULL,
            status text NOT NULL CHECK (status IN (
                'pending', 'approved', 'rejected', 'cancelled'
            )),
            response text,
            CONSTRAINT requests_one_sender_check CHECK (
                (sent_by_customer_id IS NOT NULL) <> (sent_by_employee_id IS NOT NULL)
            )
        );
        RETURN;
    END IF;

    LOCK TABLE public.requests IN ACCESS EXCLUSIVE MODE;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_catalog.pg_attribute
        WHERE attrelid = 'public.requests'::regclass
            AND attname = 'sent_by'
            AND NOT attisdropped
    ) THEN
        IF (
            SELECT count(*)
            FROM pg_catalog.pg_constraint
            WHERE conrelid = 'public.requests'::regclass
                AND convalidated
                AND conname IN (
                    'requests_sent_by_customer_id_fkey',
                    'requests_sent_by_employee_id_fkey',
                    'requests_one_sender_check'
                )
        ) = 3 THEN
            RETURN;
        END IF;

        RAISE EXCEPTION 'Структура public.requests не совпадает с исходной или целевой схемой';
    END IF;

    -- Состав клиентов и сотрудников должен оставаться стабильным при переносе.
    LOCK TABLE public.customers, public.employees IN SHARE MODE;

    SELECT
        count(*) FILTER (WHERE c.customer_id IS NOT NULL AND e.employee_id IS NOT NULL),
        count(*) FILTER (WHERE c.customer_id IS NULL AND e.employee_id IS NULL)
    INTO ambiguous_count, missing_count
    FROM public.requests AS r
    LEFT JOIN public.customers AS c ON c.customer_id = r.sent_by
    LEFT JOIN public.employees AS e ON e.employee_id = r.sent_by;

    IF ambiguous_count > 0 OR missing_count > 0 THEN
        RAISE EXCEPTION 'Сначала уточните отправителей: неоднозначных запросов %, без совпадений %',
            ambiguous_count, missing_count;
    END IF;

    ALTER TABLE public.requests
        ADD COLUMN sent_by_customer_id integer REFERENCES public.customers (customer_id),
        ADD COLUMN sent_by_employee_id integer REFERENCES public.employees (employee_id);

    UPDATE public.requests AS r
    SET sent_by_customer_id = (
            SELECT c.customer_id FROM public.customers AS c WHERE c.customer_id = r.sent_by
        ),
        sent_by_employee_id = (
            SELECT e.employee_id FROM public.employees AS e WHERE e.employee_id = r.sent_by
        );

    ALTER TABLE public.requests
        ADD CONSTRAINT requests_one_sender_check CHECK (
            (sent_by_customer_id IS NOT NULL) <> (sent_by_employee_id IS NOT NULL)
        ),
        DROP COLUMN sent_by;
END;
$$;

COMMIT;
