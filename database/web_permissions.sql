-- Права уже созданной роли bicycle_web. Запускается владельцем таблиц.
BEGIN;
GRANT USAGE ON SCHEMA public TO bicycle_web;
GRANT SELECT ON public.bicycles, public.bicycle_types, public.stations TO bicycle_web;
GRANT SELECT (customer_id, forename, surname, phone) ON public.customers TO bicycle_web;
GRANT SELECT (employee_id, station_id, position_id, forename, surname, phone, is_active)
    ON public.employees TO bicycle_web;
GRANT SELECT (position_id, name) ON public.positions TO bicycle_web;
GRANT SELECT ON public.rentals, public.payments, public.service_jobs, public.damage_cases,
    public.write_off_requests, public.requests TO bicycle_web;

-- PostgreSQL требует право UPDATE хотя бы на один столбец для SELECT FOR UPDATE.
GRANT UPDATE (status) ON public.bicycles TO bicycle_web;
GRANT INSERT (customer_id, bicycle_id, station_id, start, planned_end, status) ON public.rentals TO bicycle_web;
GRANT USAGE ON SEQUENCE public.rentals_rental_id_seq TO bicycle_web;
GRANT UPDATE (status, response) ON public.requests TO bicycle_web;
COMMIT;
