-- Представление: Адрес велосипеда (готового к выдаче), модель велосипеда и его серийный номер
CREATE VIEW available_bicycles AS
SELECT
    stations.address,
    bicycle_types.model,
    bicycles.serial_number
FROM bicycles
JOIN bicycle_types ON bicycle_types.bicycle_type_id = bicycles.bicycle_type_id
JOIN stations ON stations.station_id = bicycles.station_id
WHERE bicycles.status = 'available'
  AND stations.status = 'operational';

SELECT address, model, serial_number
FROM available_bicycles
ORDER BY address, model, serial_number;



-- Представление: выручка по пунктам
CREATE VIEW station_revenue AS
SELECT
    stations.address,
    COALESCE(SUM(payments.cost) FILTER (WHERE payments.type = 'rental_fee'), 0) AS rental_revenue,
    COALESCE(SUM(payments.cost) FILTER (WHERE payments.type = 'late_return_penalty'), 0) AS penalty_revenue,
    COALESCE(SUM(payment_refunds.cost), 0) AS refunds,
    COALESCE(SUM(payments.cost), 0) - COALESCE(SUM(payment_refunds.cost), 0) AS total_revenue
FROM stations
LEFT JOIN rentals ON rentals.station_id = stations.station_id
LEFT JOIN payments ON payments.rental_id = rentals.rental_id
                  AND payments.status = 'paid'
LEFT JOIN payment_refunds USING (payment_id)
GROUP BY stations.station_id, stations.address;

-- Смотрим только пункты с доходом больше нуля
SELECT address, rental_revenue, penalty_revenue, total_revenue
FROM station_revenue
WHERE total_revenue > 0
ORDER BY total_revenue DESC, address;


-- Материализованное представление
CREATE MATERIALIZED VIEW station_revenue_snapshot AS
SELECT address, rental_revenue, penalty_revenue, refunds, total_revenue
FROM station_revenue;

SELECT address, rental_revenue, penalty_revenue, total_revenue
FROM station_revenue_snapshot
ORDER BY total_revenue DESC, address;

-- Обновление представления
REFRESH MATERIALIZED VIEW station_revenue_snapshot;

CREATE VIEW model_revenue_ranking AS
WITH model_revenue AS (
    SELECT bicycle_types.model,
           COALESCE(SUM(payments.cost), 0) - COALESCE(SUM(payment_refunds.cost), 0) AS rental_revenue
    FROM bicycle_types
    LEFT JOIN bicycles USING (bicycle_type_id)
    LEFT JOIN rentals USING (bicycle_id)
    LEFT JOIN payments ON payments.rental_id = rentals.rental_id
                      AND payments.status = 'paid' AND payments.type = 'rental_fee'
    LEFT JOIN payment_refunds USING (payment_id)
    GROUP BY bicycle_types.bicycle_type_id, bicycle_types.model
)
SELECT model, rental_revenue, DENSE_RANK() OVER (ORDER BY rental_revenue DESC) AS revenue_rank
FROM model_revenue;

CREATE VIEW station_return_report AS
WITH station_returns AS (
    SELECT stations.station_id, stations.address, COUNT(rentals.rental_id) AS completed_rentals,
           COUNT(rentals.rental_id) FILTER (WHERE rentals.actual_end > rentals.planned_end) AS late_returns
    FROM stations
    LEFT JOIN rentals ON rentals.station_id = stations.station_id AND rentals.status = 'completed'
    GROUP BY stations.station_id, stations.address
)
SELECT station_id, address, completed_rentals, late_returns,
       ROUND(100.0 * late_returns / NULLIF(completed_rentals, 0), 1) AS late_return_percent
FROM station_returns;
