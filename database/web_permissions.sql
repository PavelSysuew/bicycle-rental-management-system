-- Права уже созданной роли bicycle_web. Запускается владельцем таблиц.
BEGIN;
GRANT USAGE ON SCHEMA public TO bicycle_web;
GRANT SELECT ON public.bicycles, public.bicycle_types, public.stations TO bicycle_web;
GRANT SELECT (customer_id, forename, surname, phone) ON public.customers TO bicycle_web;
GRANT SELECT (employee_id, station_id, position_id, forename, surname, phone, is_active)
    ON public.employees TO bicycle_web;
GRANT SELECT (position_id, name, description) ON public.positions TO bicycle_web;
GRANT SELECT ON public.rentals, public.payments, public.service_jobs, public.damage_cases,
    public.write_off_requests, public.requests TO bicycle_web;

-- PostgreSQL требует право UPDATE хотя бы на один столбец для SELECT FOR UPDATE.
GRANT UPDATE (status) ON public.bicycles TO bicycle_web;
GRANT INSERT (customer_id, bicycle_id, station_id, start, planned_end, status) ON public.rentals TO bicycle_web;
GRANT USAGE ON SEQUENCE public.rentals_rental_id_seq TO bicycle_web;
GRANT UPDATE (status, response) ON public.requests TO bicycle_web;
GRANT INSERT (sent_by_employee_id, received_by, text, status) ON public.requests TO bicycle_web;
GRANT UPDATE (status, issued_by, accepted_by, actual_end) ON public.rentals TO bicycle_web;
GRANT INSERT (bicycle_id, job_type, status) ON public.service_jobs TO bicycle_web;
GRANT UPDATE (status, employee_id, started_at, finished_at) ON public.service_jobs TO bicycle_web;
GRANT INSERT (service_job_id, description, cause, responsibility, status) ON public.damage_cases TO bicycle_web;
GRANT UPDATE (status, responsibility) ON public.damage_cases TO bicycle_web;
GRANT SELECT (damage_case_id) ON public.damage_payments TO bicycle_web;
GRANT INSERT (bicycle_id, requested_by, reason, requested_at, status) ON public.write_off_requests TO bicycle_web;
GRANT UPDATE (status, decided_by, decided_at, decision_note) ON public.write_off_requests TO bicycle_web;
GRANT USAGE ON SEQUENCE public.requests_request_id_seq, public.service_jobs_service_job_id_seq,
    public.damage_cases_damage_case_id_seq, public.write_off_requests_write_off_request_id_seq TO bicycle_web;
COMMIT;
