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

-- PostgreSQL считает секунды по фактическому интервалу между двумя моментами времени.
CREATE FUNCTION rental_charge(
    duration interval,
    planned_duration interval,
    hourly_rate numeric,
    daily_rate numeric
)
RETURNS numeric
LANGUAGE sql
IMMUTABLE
STRICT
AS $$
    SELECT CASE WHEN EXTRACT(epoch FROM planned_duration) >= 86400
        THEN CEIL(GREATEST(EXTRACT(epoch FROM duration), 0) / 86400) * daily_rate
        ELSE CEIL(GREATEST(EXTRACT(epoch FROM duration), 0) / 3600) * hourly_rate
    END;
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
    SELECT COALESCE(SUM(amount), 0)
    FROM (
        SELECT payments.cost AS amount
        FROM payments JOIN rentals USING (rental_id)
        WHERE rentals.station_id = target_station_id AND payments.status = 'paid'
          AND payments.paid_at >= period_start AND payments.paid_at < period_end
        UNION ALL
        SELECT -payment_refunds.cost
        FROM payment_refunds JOIN payments USING (payment_id) JOIN rentals USING (rental_id)
        WHERE rentals.station_id = target_station_id
          AND payment_refunds.refunded_at >= period_start AND payment_refunds.refunded_at < period_end
    ) AS cash_flow;
$$;

