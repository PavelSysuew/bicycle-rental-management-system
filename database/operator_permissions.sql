-- Запуск владельцем схемы. Именованные LOGIN-роли получают членство отдельно.
BEGIN;
CREATE ROLE bicycle_operator NOLOGIN;
GRANT USAGE ON SCHEMA public TO bicycle_operator;
GRANT SELECT, INSERT, UPDATE, DELETE ON
    bicycle_types, stations, positions, customers, tariffs, bicycles, employees,
    rentals, service_jobs, damage_cases, write_off_requests, payments, damage_payments,
    requests, payment_refunds TO bicycle_operator;
GRANT SELECT ON audit_log, station_revenue, station_revenue_snapshot, available_bicycles,
    model_revenue_ranking, station_return_report TO bicycle_operator;
GRANT USAGE ON ALL SEQUENCES IN SCHEMA public TO bicycle_operator;
COMMIT;
