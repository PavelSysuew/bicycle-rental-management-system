-- Права уже созданной роли bicycle_web. Запускается владельцем таблиц.
BEGIN;
GRANT USAGE ON SCHEMA public TO bicycle_web;
GRANT SELECT ON public.bicycles, public.bicycle_types, public.stations TO bicycle_web;
GRANT INSERT (model, description), UPDATE (model, description), DELETE ON public.bicycle_types TO bicycle_web;
GRANT USAGE ON SEQUENCE public.bicycle_types_bicycle_type_id_seq TO bicycle_web;
GRANT SELECT (customer_id, forename, surname, phone) ON public.customers TO bicycle_web;
GRANT SELECT (employee_id, station_id, position_id, forename, surname, phone, is_active)
    ON public.employees TO bicycle_web;
GRANT UPDATE (is_active) ON public.employees TO bicycle_web;
GRANT SELECT (position_id, name, description) ON public.positions TO bicycle_web;
GRANT SELECT ON public.rentals, public.payments, public.service_jobs, public.damage_cases,
    public.write_off_requests, public.requests TO bicycle_web;
GRANT SELECT ON public.tariffs, public.payment_refunds TO bicycle_web;
GRANT INSERT (bicycle_type_id, hourly_rate, daily_rate, status), UPDATE (status) ON public.tariffs TO bicycle_web;
GRANT USAGE ON SEQUENCE public.tariffs_tariff_id_seq TO bicycle_web;
GRANT SELECT ON public.available_bicycles, public.station_revenue, public.model_revenue_ranking,
    public.station_return_report TO bicycle_web;
GRANT INSERT (payment_id, cost) ON public.payment_refunds TO bicycle_web;
GRANT INSERT (rental_id, tariff_id, type, cost, status, paid_at) ON public.payments TO bicycle_web;
GRANT UPDATE (status, method, paid_at) ON public.payments TO bicycle_web;
GRANT USAGE ON SEQUENCE public.payments_payment_id_seq TO bicycle_web;

-- PostgreSQL требует право UPDATE хотя бы на один столбец для SELECT FOR UPDATE.
GRANT UPDATE (status) ON public.bicycles TO bicycle_web;
GRANT INSERT (station_id, bicycle_type_id, serial_number, purchase_date, purchase_price, status),
    UPDATE (serial_number, purchase_date, purchase_price), DELETE ON public.bicycles TO bicycle_web;
GRANT USAGE ON SEQUENCE public.bicycles_bicycle_id_seq TO bicycle_web;
GRANT INSERT (customer_id, bicycle_id, station_id, start, planned_end, status) ON public.rentals TO bicycle_web;
GRANT USAGE ON SEQUENCE public.rentals_rental_id_seq TO bicycle_web;
GRANT UPDATE (status, response) ON public.requests TO bicycle_web;
GRANT INSERT (sent_by_employee_id, received_by, text, status) ON public.requests TO bicycle_web;
GRANT INSERT (sent_by_customer_id) ON public.requests TO bicycle_web;
GRANT UPDATE (status, issued_by, accepted_by, actual_end) ON public.rentals TO bicycle_web;
GRANT UPDATE (bicycle_id) ON public.rentals TO bicycle_web;
GRANT INSERT (bicycle_id, job_type, status) ON public.service_jobs TO bicycle_web;
GRANT UPDATE (status, employee_id, started_at, finished_at) ON public.service_jobs TO bicycle_web;
GRANT INSERT (service_job_id, description, cause, responsibility, status) ON public.damage_cases TO bicycle_web;
GRANT UPDATE (status, responsibility) ON public.damage_cases TO bicycle_web;
GRANT SELECT ON public.damage_payments TO bicycle_web;
GRANT INSERT (damage_case_id, cost, status) ON public.damage_payments TO bicycle_web;
GRANT UPDATE (method, paid_at, status) ON public.damage_payments TO bicycle_web;
GRANT USAGE ON SEQUENCE public.damage_payments_damage_payment_id_seq TO bicycle_web;
GRANT INSERT (bicycle_id, requested_by, reason, requested_at, status) ON public.write_off_requests TO bicycle_web;
GRANT UPDATE (status, decided_by, decided_at, decision_note) ON public.write_off_requests TO bicycle_web;
GRANT USAGE ON SEQUENCE public.requests_request_id_seq, public.service_jobs_service_job_id_seq,
    public.damage_cases_damage_case_id_seq, public.write_off_requests_write_off_request_id_seq TO bicycle_web;
COMMIT;
