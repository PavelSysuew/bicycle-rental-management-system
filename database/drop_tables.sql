-- Удаляет таблицы и данные проекта. Выполнять вместе с созданием и наполнением.
DO $$
BEGIN
    IF current_database() NOT IN ('bicycle_rental', 'bicycle_rental_test') THEN
        RAISE EXCEPTION 'База % не предназначена для пересоздания схемы проекта', current_database();
    END IF;
END;
$$;

DROP TABLE IF EXISTS
    public.requests,
    public.damage_payments,
    public.payments,
    public.write_off_requests,
    public.damage_cases,
    public.service_jobs,
    public.rentals,
    public.employees,
    public.bicycles,
    public.tariffs,
    public.customers,
    public.positions,
    public.stations,
    public.bicycle_types
RESTRICT;
