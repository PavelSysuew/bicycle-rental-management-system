-- При первом запуске отдельно выполните CREATE DATABASE bicycle_rental.
-- Этот файл выполняется после подключения к созданной базе.
SET LOCAL search_path TO public;

CREATE TABLE bicycle_types (
    bicycle_type_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    model text NOT NULL UNIQUE,
    description text
);

CREATE TABLE stations (
    station_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    address text NOT NULL UNIQUE,
    phone text NOT NULL UNIQUE,
    opening_time time without time zone,
    closing_time time without time zone,
    status text NOT NULL CHECK (status IN (
        'operational', 'temporarily_closed', 'permanently_closed'
    ))
);

CREATE TABLE positions (
    position_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name text NOT NULL UNIQUE CHECK (name IN (
        'network_manager',
        'station_administrator',
        'rental_assistant',
        'mechanic',
        'technical_support_specialist'
    )),
    description text
);

CREATE TABLE customers (
    customer_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    forename text NOT NULL,
    surname text NOT NULL,
    middle_name text,
    birth_date date,
    phone text NOT NULL UNIQUE,
    email text,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE tariffs (
    tariff_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    bicycle_type_id integer NOT NULL
        REFERENCES bicycle_types (bicycle_type_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,
    hourly_rate numeric(12, 2) NOT NULL CHECK (hourly_rate >= 0),
    daily_rate numeric(12, 2) NOT NULL CHECK (daily_rate >= 0),
    status text NOT NULL CHECK (status IN ('active', 'archived'))
);

CREATE TABLE bicycles (
    bicycle_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    station_id integer NOT NULL REFERENCES stations (station_id),
    bicycle_type_id integer NOT NULL REFERENCES bicycle_types (bicycle_type_id),
    serial_number text NOT NULL UNIQUE,
    purchase_date date NOT NULL,
    purchase_price numeric(12, 2) NOT NULL CHECK (purchase_price >= 0),
    status text NOT NULL CHECK (status IN (
        'available',
        'under_maintenance',
        'under_inspection',
        'under_repair',
        'rented',
        'written_off'
    ))
);

CREATE TABLE employees (
    employee_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    station_id integer REFERENCES stations (station_id),
    position_id integer NOT NULL REFERENCES positions (position_id),
    forename text NOT NULL,
    surname text NOT NULL,
    middle_name text,
    birth_date date,
    phone text,
    email text,
    hire_date date NOT NULL,
    salary numeric(12, 2) NOT NULL CHECK (salary >= 0),
    is_active boolean NOT NULL
);

CREATE TABLE rentals (
    rental_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id integer NOT NULL REFERENCES customers (customer_id),
    bicycle_id integer NOT NULL REFERENCES bicycles (bicycle_id),
    station_id integer NOT NULL REFERENCES stations (station_id),
    start timestamptz NOT NULL,
    planned_end timestamptz NOT NULL,
    actual_end timestamptz,
    issued_by integer REFERENCES employees (employee_id),
    accepted_by integer REFERENCES employees (employee_id),
    status text NOT NULL CHECK (status IN (
        'booked', 'active', 'cancelled', 'completed'
    )),
    CHECK (status <> 'active' OR issued_by IS NOT NULL),
    CHECK (
        status <> 'completed'
        OR (accepted_by IS NOT NULL AND actual_end IS NOT NULL)
    )
);

CREATE TABLE service_jobs (
    service_job_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    bicycle_id integer NOT NULL REFERENCES bicycles (bicycle_id),
    employee_id integer REFERENCES employees (employee_id),
    job_type text NOT NULL CHECK (job_type IN (
        'inspection', 'scheduled_maintenance', 'repair'
    )),
    started_at timestamptz,
    finished_at timestamptz,
    status text NOT NULL CHECK (status IN (
        'pending', 'in_progress', 'completed'
    )),
    CHECK (
        finished_at IS NULL
        OR (started_at IS NOT NULL AND finished_at >= started_at)
    ),
    CHECK (
        status <> 'completed'
        OR (employee_id IS NOT NULL AND finished_at IS NOT NULL)
    )
);

CREATE TABLE damage_cases (
    damage_case_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    service_job_id integer NOT NULL REFERENCES service_jobs (service_job_id),
    description text NOT NULL,
    cause text,
    responsibility text CHECK (responsibility IN ('customer', 'company')),
    status text NOT NULL CHECK (status IN (
        'approved', 'rejected', 'pending'
    ))
);

CREATE TABLE write_off_requests (
    write_off_request_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    bicycle_id integer NOT NULL REFERENCES bicycles (bicycle_id),
    requested_by integer NOT NULL REFERENCES employees (employee_id),
    reason text NOT NULL,
    requested_at timestamptz NOT NULL,
    decided_by integer REFERENCES employees (employee_id),
    decided_at timestamptz,
    decision_note text,
    status text NOT NULL CHECK (status IN (
        'pending', 'approved', 'rejected', 'cancelled'
    )),
    CHECK (
        status NOT IN ('approved', 'rejected')
        OR (decided_by IS NOT NULL AND decided_at IS NOT NULL)
    )
);

CREATE TABLE payments (
    payment_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    rental_id integer NOT NULL REFERENCES rentals (rental_id),
    tariff_id integer NOT NULL REFERENCES tariffs (tariff_id),
    type text NOT NULL CHECK (type IN ('rental_fee', 'late_return_penalty')),
    method text CHECK (method IN ('cash', 'bank_card', 'bank_transfer', 'qr_code')),
    cost numeric(12, 2) NOT NULL CHECK (cost >= 0),
    status text NOT NULL CHECK (status IN ('paid', 'awaiting_payment', 'overdue')),
    paid_at timestamptz,
    CHECK ((status = 'paid') = (paid_at IS NOT NULL))
);

CREATE TABLE damage_payments (
    damage_payment_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    damage_case_id integer NOT NULL REFERENCES damage_cases (damage_case_id),
    method text CHECK (method IN ('cash', 'bank_card', 'bank_transfer', 'qr_code')),
    cost numeric(12, 2) NOT NULL CHECK (cost >= 0),
    status text NOT NULL CHECK (status IN ('paid', 'awaiting_payment', 'overdue')),
    paid_at timestamptz,
    CHECK ((status = 'paid') = (paid_at IS NOT NULL))
);

CREATE TABLE requests (
    request_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    sent_by_customer_id integer REFERENCES customers (customer_id),
    sent_by_employee_id integer REFERENCES employees (employee_id),
    received_by integer REFERENCES employees (employee_id),
    text text NOT NULL,
    status text NOT NULL CHECK (status IN (
        'pending', 'approved', 'rejected', 'cancelled'
    )),
    response text,
    CONSTRAINT requests_one_sender_check CHECK (
        (sent_by_customer_id IS NOT NULL) <> (sent_by_employee_id IS NOT NULL)
    )
);
