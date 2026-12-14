CUSTOMER_ACCOUNT = """
    SELECT customer_id AS person_id, forename, surname, NULL AS station_id
    FROM customers
    WHERE phone = %s
"""

EMPLOYEE_ACCOUNT = """
    SELECT employees.employee_id AS person_id, employees.forename, employees.surname,
           employees.station_id
    FROM employees
    JOIN positions ON positions.position_id = employees.position_id
    WHERE employees.phone = %s AND positions.name = %s AND employees.is_active
"""

RENTALS = """
    SELECT rentals.rental_id, bicycle_types.model, stations.address,
           rentals.start, rentals.planned_end, rentals.status
    FROM rentals
    JOIN bicycles ON bicycles.bicycle_id = rentals.bicycle_id
    JOIN bicycle_types ON bicycle_types.bicycle_type_id = bicycles.bicycle_type_id
    JOIN stations ON stations.station_id = rentals.station_id
"""

CUSTOMER_RENTALS = RENTALS + " WHERE rentals.customer_id = %s ORDER BY rentals.start DESC"
STATION_RENTALS = RENTALS + " WHERE rentals.station_id = %s ORDER BY rentals.start DESC"

CUSTOMER_PAYMENTS = """
    SELECT payments.rental_id, payments.type, payments.cost, payments.status
    FROM payments
    JOIN rentals ON rentals.rental_id = payments.rental_id
    WHERE rentals.customer_id = %s
    ORDER BY payments.payment_id DESC
"""

STATION_BICYCLES = """
    SELECT bicycles.bicycle_id, bicycle_types.model, bicycles.serial_number, bicycles.status
    FROM bicycles
    JOIN bicycle_types ON bicycle_types.bicycle_type_id = bicycles.bicycle_type_id
    WHERE bicycles.station_id = %s
    ORDER BY bicycle_types.model, bicycles.serial_number
"""

SERVICE_JOBS = """
    SELECT service_jobs.service_job_id, service_jobs.employee_id, bicycles.serial_number,
           service_jobs.job_type, service_jobs.status, service_jobs.started_at
    FROM service_jobs
    JOIN bicycles ON bicycles.bicycle_id = service_jobs.bicycle_id
    WHERE bicycles.station_id = %s
    ORDER BY service_jobs.started_at DESC NULLS LAST, service_jobs.service_job_id DESC
"""

WRITE_OFF_REQUESTS = """
    SELECT write_off_requests.write_off_request_id, bicycles.serial_number,
           write_off_requests.reason, write_off_requests.status
    FROM write_off_requests
    JOIN bicycles ON bicycles.bicycle_id = write_off_requests.bicycle_id
    WHERE bicycles.station_id = %s
    ORDER BY write_off_requests.requested_at DESC
"""

DAMAGE_CASES = """
    SELECT damage_cases.damage_case_id, bicycles.serial_number,
           damage_cases.description, damage_cases.responsibility, damage_cases.status
    FROM damage_cases
    JOIN service_jobs ON service_jobs.service_job_id = damage_cases.service_job_id
    JOIN bicycles ON bicycles.bicycle_id = service_jobs.bicycle_id
    WHERE bicycles.station_id = %s
    ORDER BY damage_cases.damage_case_id DESC
"""

NETWORK_SUMMARY = """
    WITH rental_counts AS (
        SELECT station_id, COUNT(*) FILTER (WHERE status = 'booked') AS bookings,
               COUNT(*) FILTER (WHERE status = 'completed') AS completed
        FROM rentals
        GROUP BY station_id
    ),
    station_income AS (
        SELECT rentals.station_id, SUM(payments.cost) AS revenue
        FROM rentals
        JOIN payments ON payments.rental_id = rentals.rental_id
        WHERE payments.status = 'paid'
        GROUP BY rentals.station_id
    )
    SELECT stations.address, stations.status,
           COALESCE(rental_counts.bookings, 0) AS bookings,
           COALESCE(rental_counts.completed, 0) AS completed,
           COALESCE(station_income.revenue, 0) AS revenue
    FROM stations
    LEFT JOIN rental_counts ON rental_counts.station_id = stations.station_id
    LEFT JOIN station_income ON station_income.station_id = stations.station_id
    ORDER BY revenue DESC, stations.address
"""

SUPPORT_REQUESTS = """
    SELECT request_id, text, status, response
    FROM requests
    WHERE received_by = %s
    ORDER BY (status = 'pending') DESC, request_id DESC
"""

CUSTOMER_REQUESTS = """
    SELECT request_id, text, status, response
    FROM requests
    WHERE sent_by_customer_id = %s
    ORDER BY request_id DESC
"""

RESOLVE_REQUEST = """
    UPDATE requests
    SET status = %s, response = %s
    WHERE request_id = %s AND received_by = %s AND status = 'pending'
    RETURNING request_id
"""

LOCK_BICYCLE = """
    SELECT bicycle_id
    FROM bicycles
    WHERE bicycle_id = %s
    FOR UPDATE
"""

CREATE_BOOKING = """
    INSERT INTO rentals (customer_id, bicycle_id, station_id, start, planned_end, status)
    SELECT %(customer_id)s, bicycles.bicycle_id, bicycles.station_id, %(start)s, %(end)s, 'booked'
    FROM bicycles
    JOIN stations ON stations.station_id = bicycles.station_id
    WHERE bicycles.bicycle_id = %(bicycle_id)s
      AND bicycles.status = 'available'
      AND stations.status = 'operational'
      AND NOT EXISTS (
          SELECT 1
          FROM rentals
          WHERE rentals.bicycle_id = bicycles.bicycle_id
            AND rentals.status IN ('booked', 'active')
            AND rentals.start < %(end)s + INTERVAL '10 minutes'
            AND rentals.planned_end > %(start)s - INTERVAL '10 minutes'
      )
    RETURNING rental_id
"""
