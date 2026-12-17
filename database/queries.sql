-- Вывод адресс пункта, модели велосипеда и серийный номер велосипеда, которые доступны для аренды
-- и находятся в пунктах, которрые в рабочем состоянии

SELECT 
    stations.address,
    bicycle_types.model,
    bicycles.serial_number
FROM bicycles
JOIN bicycle_types
    ON bicycles.bicycle_type_id = bicycle_types.bicycle_type_id
JOIN stations
    ON bicycles.station_id = stations.station_id
WHERE bicycles.status = 'available' AND stations.status = 'operational'
ORDER BY stations.address, bicycle_types.model, bicycles.serial_number;


-- Проверяем, есть ли в промежутке с 12 до 13 часов свобдные велосипеды, которые не забронирвоали на это время. Учитываем диапазон
-- в 10 минут между бронями
SELECT 
    stations.address,
    bicycle_types.model,
    bicycles.serial_number
FROM bicycles
JOIN bicycle_types
    ON bicycles.bicycle_type_id = bicycle_types.bicycle_type_id
JOIN stations
    ON bicycles.station_id = stations.station_id
WHERE bicycles.status = 'available' AND stations.status = 'operational'
    AND NOT EXISTS (
        SELECT 'забронирован'
        FROM rentals
        WHERE  rentals.bicycle_id = bicycles.bicycle_id
            AND rentals.status = 'booked'
            AND rentals.start < TIMESTAMPTZ '2026-12-15 13:00+03' + INTERVAL '10 minutes'
            AND rentals.planned_end + INTERVAL '10 minutes' > TIMESTAMPTZ  '2026-12-15 12:00+03'
    )
ORDER BY stations.address, bicycle_types.model, bicycles.serial_number;



BEGIN ISOLATION LEVEL READ COMMITTED;
-- Возьмём велосипед на 15 декабря на 13:10 - 14:10 
SELECT bicycle_id
FROM bicycles
WHERE serial_number = 'TX3B24H01836'
FOR UPDATE;


-- Отдадим это заказ человеку с телефоном +7 (000) 621-43-08, если велосипед свободен и не забронирован на это время
INSERT INTO rentals (customer_id, bicycle_id, station_id, start, planned_end, status)
SELECT 
    (SELECT customer_id FROM customers WHERE phone = '+7 (000) 621-43-08'),
    bicycles.bicycle_id,
    bicycles.station_id,
    TIMESTAMPTZ '2026-12-15 13:10+03',
    TIMESTAMPTZ '2026-12-15 14:10+03',
    'booked'
FROM bicycles
JOIN stations ON stations.station_id = bicycles.station_id
WHERE bicycles.serial_number = 'TX3B24H01836'
    AND bicycles.status = 'available'
    AND stations.status = 'operational'
    AND NOT EXISTS (
        SELECT 'забронирован'
        FROM rentals
        WHERE  rentals.bicycle_id = bicycles.bicycle_id
            AND rentals.status IN ('booked', 'active')
            AND (rentals.planned_end > TIMESTAMPTZ '2026-12-15 13:10+03' - INTERVAL '10 minutes'
            AND rentals.start < TIMESTAMPTZ  '2026-12-15 14:10+03' + INTERVAL '10 minutes')
    )
RETURNING rental_id, bicycle_id, start, planned_end, status;


SELECT * FROM rentals WHERE 
    (SELECT serial_number FROM bicycles WHERE rentals.bicycle_id = bicycles.bicycle_id) = 'TX3B24H01836'
ORDER BY rentals.start;


-- Рассмотрим перерыв между соседями
SELECT 
    rentals.start,
    rentals.planned_end,
    rentals.status,
    rentals.start - LAG (rentals.planned_end) OVER (
        ORDER BY rentals.start, rentals.rental_id
    ) AS gap_from_previous
FROM rentals
JOIN bicycles ON bicycles.bicycle_id = rentals.bicycle_id
WHERE bicycles.serial_number = 'TX3B24H01836'
    AND rentals.status IN ('booked', 'active', 'completed')
ORDER BY rentals.start, rentals.rental_id;
ROLLBACK;




-- Сколько броней начинается 15 декабря в каждом пункте
SELECT
    stations.address,
    COUNT(rentals.rental_id) AS booking_count
FROM stations
LEFT JOIN rentals
    ON rentals.station_id = stations.station_id
   AND rentals.status = 'booked'
   AND rentals.start >= TIMESTAMPTZ '2026-12-15 00:00+03'
   AND rentals.start <  TIMESTAMPTZ '2026-12-16 00:00+03'
GROUP BY stations.station_id, stations.address
ORDER BY booking_count DESC, stations.address;



-- Выручка каждого пункта от проката велосипедов и штрафов за просроченный возврат
SELECT address, rental_revenue, penalty_revenue, refunds, total_revenue
FROM station_revenue
ORDER BY total_revenue DESC, address;


-- Рейтинг моделей по выручке от проката
WITH model_revenue AS (
    SELECT 
        bicycle_types.model,
        COALESCE(SUM(payments.cost), 0) - COALESCE(SUM(payment_refunds.cost), 0) AS rental_revenue
    FROM bicycle_types
    LEFT JOIN bicycles ON bicycles.bicycle_type_id = bicycle_types.bicycle_type_id
    LEFT JOIN rentals ON rentals.bicycle_id = bicycles.bicycle_id
    LEFT JOIN payments ON payments.rental_id = rentals.rental_id
                      AND payments.status = 'paid'
                      AND payments.type = 'rental_fee'
    LEFT JOIN payment_refunds USING (payment_id)
    GROUP BY bicycle_types.bicycle_type_id, bicycle_types.model
)
SELECT 
    model,
    rental_revenue,
    DENSE_RANK() OVER (ORDER BY rental_revenue DESC) AS revenue_rank
FROM model_revenue
ORDER BY revenue_rank, model;


-- Отчёт о просроченных возвратах по пунктам
WITH station_returns AS (
    SELECT
        stations.address,
        COUNT(rentals.rental_id) AS completed_rentals,
        COUNT(rentals.rental_id) FILTER (
            WHERE rentals.actual_end > rentals.planned_end
        ) AS late_returns
    FROM stations
    LEFT JOIN rentals ON rentals.station_id = stations.station_id
                     AND rentals.status = 'completed'
    GROUP BY stations.station_id, stations.address
)
SELECT
    address,
    completed_rentals,
    late_returns,
    ROUND(100.0 * late_returns / NULLIF(completed_rentals, 0), 1) AS late_return_percent
FROM station_returns
ORDER BY late_return_percent DESC NULLS LAST, address;


-- Пункты с повторяющимися просрочками. Для разбора берём только пункты с двумя и более случаями.
SELECT stations.address, count(*) AS late_returns
FROM rentals JOIN stations USING (station_id)
WHERE rentals.status = 'completed' AND rentals.actual_end > rentals.planned_end
GROUP BY stations.station_id, stations.address
HAVING count(*) >= 2
ORDER BY late_returns DESC, stations.address;
