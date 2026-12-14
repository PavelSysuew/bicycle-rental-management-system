--Длительность просрочки для каждого проката
CREATE FUNCTION late_return_duration(
    planned_end timestamptz,
    actual_end timestamptz
)
RETURNS interval
LANGUAGE sql
RETURNS NULL ON NULL INPUT
AS $$
    SELECT GREATEST(actual_end - planned_end, INTERVAL '0');
$$;


-- Сколько денег получил конкретный пункт за выбранный период
CREATE FUNCTION station_revenue_for_period(
    target_station_id integer,
    period_start timestamptz,
    period_end timestamptz
)
RETURNS numeric
LANGUAGE sql
AS $$
    SELECT COALESCE(SUM(payments.cost), 0)
    FROM payments
    JOIN rentals ON rentals.rental_id = payments.rental_id
    WHERE rentals.station_id = target_station_id
      AND payments.status = 'paid'
      AND payments.paid_at >= period_start
      AND payments.paid_at < period_end;
$$;



SELECT station_revenue_for_period(
    1,
    TIMESTAMPTZ '2026-12-02 00:00+03',
    TIMESTAMPTZ '2026-12-03 00:00+03'
);