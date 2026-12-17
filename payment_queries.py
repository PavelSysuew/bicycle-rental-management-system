ADD_RENTAL_FEE = """
    INSERT INTO payments (rental_id, tariff_id, type, cost, status)
    SELECT rentals.rental_id, tariffs.tariff_id, 'rental_fee',
           rental_charge(planned_end - start, planned_end - start, hourly_rate, daily_rate),
           'awaiting_payment'
    FROM rentals JOIN bicycles USING (bicycle_id)
    JOIN tariffs USING (bicycle_type_id)
    WHERE rentals.rental_id = %s AND tariffs.status = 'active'
    ORDER BY tariffs.tariff_id LIMIT 1
    ON CONFLICT (rental_id, type) DO NOTHING
    RETURNING payment_id
"""

LOCK_PAYMENT_RENTAL = """
    SELECT rentals.rental_id, rentals.customer_id, rentals.station_id, rentals.status,
           rentals.planned_end > CURRENT_TIMESTAMP AS can_pay
    FROM rentals WHERE rental_id = %s FOR UPDATE
"""

RECORD_PAYMENT = """
    UPDATE payments SET status = 'paid', method = %s, paid_at = CURRENT_TIMESTAMP
    WHERE rental_id = %s AND type = %s AND status IN ('awaiting_payment', 'overdue')
    RETURNING payment_id
"""

ADD_LATE_RETURN_PENALTY = """
    INSERT INTO payments (rental_id, tariff_id, type, cost, status)
    SELECT rentals.rental_id, fee.tariff_id, 'late_return_penalty',
           2 * rental_charge(
               late_return_duration(rentals.planned_end, rentals.actual_end),
               rentals.planned_end - rentals.start, tariffs.hourly_rate, tariffs.daily_rate
           ), 'overdue'
    FROM rentals
    JOIN payments AS fee ON fee.rental_id = rentals.rental_id AND fee.type = 'rental_fee'
    JOIN tariffs ON tariffs.tariff_id = fee.tariff_id
    WHERE rentals.rental_id = %s AND rentals.actual_end > rentals.planned_end
    ON CONFLICT (rental_id, type) DO NOTHING
"""
