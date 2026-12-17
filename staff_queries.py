LOCK_RENTAL_BICYCLE = """
    SELECT bicycles.bicycle_id
    FROM rentals JOIN bicycles USING (bicycle_id)
    WHERE rentals.rental_id = %s AND rentals.station_id = %s
      AND bicycles.station_id = rentals.station_id
    FOR UPDATE OF bicycles
"""

ISSUE_RENTAL = """
    UPDATE rentals
    SET status = 'active', issued_by = %(employee)s
    FROM bicycles, stations
    WHERE rentals.rental_id = %(record)s AND rentals.station_id = %(station)s
      AND bicycles.bicycle_id = rentals.bicycle_id AND bicycles.station_id = rentals.station_id
      AND stations.station_id = rentals.station_id AND stations.status = 'operational'
      AND bicycles.status = 'available' AND rentals.status = 'booked'
      AND rentals.start <= CURRENT_TIMESTAMP AND CURRENT_TIMESTAMP < rentals.planned_end
      AND NOT EXISTS (
          SELECT 1 FROM rentals AS current_rental
          WHERE current_rental.bicycle_id = bicycles.bicycle_id
            AND (current_rental.status = 'active'
                OR (current_rental.status = 'completed'
                    AND current_rental.actual_end + INTERVAL '10 minutes' > CURRENT_TIMESTAMP))
      )
      AND EXISTS (
          SELECT 1 FROM payments
          WHERE payments.rental_id = rentals.rental_id
            AND payments.type = 'rental_fee' AND payments.status = 'paid'
      )
    RETURNING rentals.bicycle_id
"""

RETURN_RENTAL = """
    UPDATE rentals
    SET status = 'completed', actual_end = CURRENT_TIMESTAMP, accepted_by = %(employee)s
    FROM bicycles
    WHERE rentals.rental_id = %(record)s AND rentals.station_id = %(station)s
      AND bicycles.bicycle_id = rentals.bicycle_id AND bicycles.station_id = rentals.station_id
      AND bicycles.status = 'rented' AND rentals.status = 'active'
    RETURNING rentals.bicycle_id
"""

SET_BICYCLE_STATUS = "UPDATE bicycles SET status = %s WHERE bicycle_id = %s"

ADD_INSPECTION = """
    INSERT INTO service_jobs (bicycle_id, job_type, status)
    VALUES (%s, 'inspection', 'pending')
"""

SCHEDULE_MAINTENANCE = """
    INSERT INTO service_jobs (bicycle_id, job_type, status)
    SELECT bicycle_id, 'scheduled_maintenance', 'pending'
    FROM bicycles WHERE bicycle_id = %s AND status <> 'written_off'
      AND NOT EXISTS (
          SELECT 1 FROM service_jobs WHERE service_jobs.bicycle_id = bicycles.bicycle_id
            AND job_type = 'scheduled_maintenance' AND status IN ('pending', 'in_progress')
      )
    RETURNING service_job_id
"""

LOCK_DAMAGE_BICYCLE = """
    SELECT bicycles.bicycle_id
    FROM damage_cases JOIN service_jobs USING (service_job_id) JOIN bicycles USING (bicycle_id)
    WHERE damage_case_id = %s AND bicycles.station_id = %s
    FOR UPDATE OF bicycles
"""

SCHEDULE_REPAIR = """
    INSERT INTO service_jobs (bicycle_id, job_type, status)
    SELECT bicycle_id, 'repair', 'pending' FROM bicycles
    WHERE bicycle_id = %s
      AND NOT EXISTS (
          SELECT 1 FROM service_jobs WHERE service_jobs.bicycle_id = bicycles.bicycle_id
            AND job_type = 'repair' AND status IN ('pending', 'in_progress')
      )
"""

ADD_COMPANY_DAMAGE_CHARGE = """
    INSERT INTO damage_payments (damage_case_id, cost, status)
    VALUES (%s, %s, 'awaiting_payment')
"""

RECORD_COMPANY_DAMAGE_PAYMENT = """
    UPDATE damage_payments
    SET method = %(method)s, paid_at = CURRENT_TIMESTAMP, status = 'paid'
    FROM damage_cases JOIN service_jobs USING (service_job_id) JOIN bicycles USING (bicycle_id)
    WHERE damage_payments.damage_case_id = damage_cases.damage_case_id
      AND damage_payments.damage_payment_id = %(record)s AND bicycles.station_id = %(station)s
      AND damage_cases.status = 'approved' AND damage_cases.responsibility = 'company'
      AND damage_payments.status IN ('awaiting_payment', 'overdue')
    RETURNING damage_payments.damage_payment_id
"""

FIND_REPLACEMENT_SOURCE = """
    SELECT rentals.customer_id, rentals.start, rentals.planned_end,
           bicycles.bicycle_id, bicycles.bicycle_type_id
    FROM rentals JOIN bicycles USING (bicycle_id) JOIN stations ON stations.station_id = rentals.station_id
    WHERE rental_id = %(record)s AND rentals.station_id = %(station)s
      AND rentals.status = 'booked'
      AND (bicycles.status <> 'available' OR EXISTS (
          SELECT 1 FROM rentals AS previous
          WHERE previous.bicycle_id = bicycles.bicycle_id AND previous.status = 'completed'
            AND previous.actual_end + INTERVAL '10 minutes' > CURRENT_TIMESTAMP
      ))
      AND stations.status = 'operational'
      AND rentals.start <= CURRENT_TIMESTAMP AND CURRENT_TIMESTAMP < rentals.planned_end
    FOR UPDATE OF rentals
"""

FIND_REPLACEMENT_BICYCLE = """
    WITH candidates AS (
        SELECT bicycle_id, bicycle_type_id,
               bicycle_type_id = %(bicycle_type_id)s AS same_model,
               CASE WHEN bicycle_type_id = %(bicycle_type_id)s THEN %(start)s
                    ELSE CURRENT_TIMESTAMP END AS starts_at,
               CASE WHEN bicycle_type_id = %(bicycle_type_id)s THEN %(planned_end)s
                    ELSE CURRENT_TIMESTAMP + INTERVAL '1 hour' END AS ends_at
        FROM bicycles
        WHERE station_id = %(station)s AND status = 'available' AND bicycle_id <> %(bicycle_id)s
    )
    SELECT candidates.*, bicycles.serial_number
    FROM candidates JOIN bicycles USING (bicycle_id)
    WHERE NOT EXISTS (
        SELECT 1 FROM rentals
        WHERE rentals.bicycle_id = candidates.bicycle_id
          AND rentals.status <> 'cancelled'
          AND ((rentals.start < candidates.ends_at + INTERVAL '10 minutes'
                AND rentals.planned_end > candidates.starts_at - INTERVAL '10 minutes')
               OR (rentals.status = 'completed'
                   AND rentals.actual_end + INTERVAL '10 minutes' > CURRENT_TIMESTAMP))
    )
      AND (same_model OR EXISTS (
          SELECT 1 FROM tariffs
          WHERE tariffs.bicycle_type_id = candidates.bicycle_type_id AND tariffs.status = 'active'
      ))
    ORDER BY same_model DESC, bicycles.serial_number
    LIMIT 1
    FOR UPDATE OF bicycles NOWAIT
"""

REPLACE_SAME_MODEL = "UPDATE rentals SET bicycle_id = %s WHERE rental_id = %s"

ADD_FREE_RENTAL = """
    INSERT INTO rentals (customer_id, bicycle_id, station_id, start, planned_end, status)
    VALUES (%(customer_id)s, %(replacement_id)s, %(station)s, %(starts_at)s, %(ends_at)s, 'booked')
    RETURNING rental_id
"""

ADD_FREE_RENTAL_FEE = """
    INSERT INTO payments (rental_id, tariff_id, type, cost, status, paid_at)
    SELECT %s, tariff_id, 'rental_fee', 0, 'paid', CURRENT_TIMESTAMP
    FROM tariffs WHERE bicycle_type_id = %s AND status = 'active'
    ORDER BY tariff_id LIMIT 1
    RETURNING payment_id
"""

REFUND_PAID_RENTAL = """
    INSERT INTO payment_refunds (payment_id, cost)
    SELECT payment_id, cost FROM payments
    WHERE rental_id = %s AND type = 'rental_fee' AND status = 'paid' AND cost > 0
"""

LOCK_JOB_BICYCLE = """
    SELECT bicycles.bicycle_id
    FROM service_jobs JOIN bicycles USING (bicycle_id)
    WHERE service_jobs.service_job_id = %s AND bicycles.station_id = %s
    FOR UPDATE OF bicycles
"""

START_JOB = """
    UPDATE service_jobs
    SET status = 'in_progress', started_at = CURRENT_TIMESTAMP, employee_id = %(employee)s
    FROM bicycles
    WHERE service_jobs.service_job_id = %(record)s AND bicycles.station_id = %(station)s
      AND bicycles.bicycle_id = service_jobs.bicycle_id
      AND service_jobs.status = 'pending'
      AND (service_jobs.employee_id IS NULL OR service_jobs.employee_id = %(employee)s)
      AND (
          bicycles.status = 'available'
          OR bicycles.status = CASE service_jobs.job_type
              WHEN 'inspection' THEN 'under_inspection'
              WHEN 'scheduled_maintenance' THEN 'under_maintenance'
              WHEN 'repair' THEN 'under_repair'
          END
          OR (service_jobs.job_type = 'repair' AND bicycles.status IN ('under_inspection', 'under_maintenance'))
      )
      AND NOT EXISTS (
          SELECT 1 FROM service_jobs AS current_job
          WHERE current_job.bicycle_id = bicycles.bicycle_id AND current_job.status = 'in_progress'
      )
    RETURNING service_jobs.bicycle_id, job_type
"""

COMPLETE_JOB = """
    UPDATE service_jobs
    SET status = 'completed', finished_at = CURRENT_TIMESTAMP
    FROM bicycles
    WHERE service_jobs.service_job_id = %(record)s AND bicycles.station_id = %(station)s
      AND bicycles.bicycle_id = service_jobs.bicycle_id
      AND service_jobs.status = 'in_progress' AND service_jobs.employee_id = %(employee)s
      AND bicycles.status IN ('under_inspection', 'under_maintenance', 'under_repair')
    RETURNING service_jobs.bicycle_id, job_type
"""

RELEASE_BICYCLE = """
    UPDATE bicycles SET status = 'available'
    WHERE bicycle_id = %s AND status IN ('under_inspection', 'under_maintenance', 'under_repair')
      AND NOT EXISTS (
          SELECT 1 FROM service_jobs
          WHERE service_jobs.bicycle_id = bicycles.bicycle_id AND status IN ('pending', 'in_progress')
      )
      AND NOT EXISTS (
          SELECT 1 FROM service_jobs JOIN damage_cases USING (service_job_id)
          WHERE service_jobs.bicycle_id = bicycles.bicycle_id AND damage_cases.status = 'pending'
      )
      AND NOT EXISTS (
          SELECT 1 FROM write_off_requests
          WHERE write_off_requests.bicycle_id = bicycles.bicycle_id AND status = 'pending'
      )
"""

REPORT_DAMAGE = """
    INSERT INTO damage_cases (service_job_id, description, cause, responsibility, status)
    SELECT service_jobs.service_job_id, %(description)s, %(cause)s, %(responsibility)s, 'pending'
    FROM service_jobs JOIN bicycles USING (bicycle_id)
    WHERE service_jobs.service_job_id = %(record)s AND bicycles.station_id = %(station)s
      AND service_jobs.status = 'in_progress' AND service_jobs.employee_id = %(employee)s
      AND (service_jobs.job_type <> 'scheduled_maintenance' OR %(responsibility)s = 'company')
    RETURNING damage_case_id
"""

SUBMIT_WRITE_OFF = """
    INSERT INTO write_off_requests (bicycle_id, requested_by, reason, requested_at, status)
    SELECT bicycle_id, %(employee)s, %(reason)s, CURRENT_TIMESTAMP, 'pending'
    FROM bicycles
    WHERE bicycle_id = %(record)s AND station_id = %(station)s AND status <> 'written_off'
      AND NOT EXISTS (
          SELECT 1 FROM write_off_requests WHERE write_off_requests.bicycle_id = bicycles.bicycle_id
            AND write_off_requests.status = 'pending'
      )
    RETURNING write_off_request_id
"""

LOCK_STATION_BICYCLE = """
    SELECT bicycle_id FROM bicycles WHERE bicycle_id = %s AND station_id = %s FOR UPDATE
"""

LOCK_WRITE_OFF_BICYCLE = """
    SELECT bicycles.bicycle_id
    FROM write_off_requests JOIN bicycles USING (bicycle_id)
    WHERE write_off_requests.write_off_request_id = %s AND bicycles.station_id = %s
    FOR UPDATE OF bicycles
"""

DECIDE_WRITE_OFF = """
    UPDATE write_off_requests
    SET status = %(decision)s, decided_by = %(employee)s, decided_at = CURRENT_TIMESTAMP, decision_note = %(note)s
    FROM bicycles
    WHERE write_off_requests.write_off_request_id = %(record)s
      AND bicycles.bicycle_id = write_off_requests.bicycle_id AND bicycles.station_id = %(station)s
      AND write_off_requests.status = 'pending'
      AND (
          %(decision)s = 'rejected'
          OR (
              bicycles.status NOT IN ('rented', 'written_off')
              AND NOT EXISTS (
                  SELECT 1 FROM rentals
                  WHERE rentals.bicycle_id = bicycles.bicycle_id
                    AND (rentals.status = 'active' OR
                         (rentals.status = 'booked' AND rentals.planned_end > CURRENT_TIMESTAMP))
              )
              AND NOT EXISTS (
                  SELECT 1 FROM service_jobs
                  WHERE service_jobs.bicycle_id = bicycles.bicycle_id
                    AND service_jobs.status IN ('pending', 'in_progress')
              )
          )
      )
    RETURNING bicycles.bicycle_id
"""

REVIEW_DAMAGE = """
    UPDATE damage_cases
    SET status = %(decision)s,
        responsibility = CASE WHEN %(transfer)s THEN 'company' ELSE damage_cases.responsibility END
    FROM service_jobs JOIN bicycles USING (bicycle_id)
    WHERE damage_cases.damage_case_id = %(record)s
      AND damage_cases.service_job_id = service_jobs.service_job_id AND bicycles.station_id = %(station)s
      AND damage_cases.status = 'pending'
      AND (damage_cases.responsibility IS NOT NULL OR %(transfer)s OR %(decision)s = 'rejected')
      AND NOT EXISTS (SELECT 1 FROM damage_payments WHERE damage_payments.damage_case_id = damage_cases.damage_case_id)
    RETURNING damage_cases.damage_case_id, damage_cases.responsibility, bicycles.bicycle_id
"""

COMPANY_DAMAGE_CHARGES = """
    SELECT damage_payments.damage_payment_id, bicycles.serial_number, damage_cases.description,
           damage_payments.cost, damage_payments.status
    FROM damage_payments JOIN damage_cases USING (damage_case_id)
    JOIN service_jobs USING (service_job_id) JOIN bicycles USING (bicycle_id)
    WHERE bicycles.station_id = %s AND damage_cases.responsibility = 'company'
    ORDER BY damage_payments.damage_payment_id DESC
"""

SUPPORT_SPECIALISTS = """
    SELECT employees.employee_id, employees.forename, employees.surname
    FROM employees JOIN positions USING (position_id)
    WHERE employees.is_active AND positions.name = 'technical_support_specialist'
    ORDER BY employees.surname, employees.forename
"""

SEND_REQUEST = """
    INSERT INTO requests (sent_by_employee_id, received_by, text, status)
    SELECT %s, employees.employee_id, %s, 'pending'
    FROM employees JOIN positions USING (position_id)
    WHERE employees.employee_id = %s AND employees.is_active AND positions.name = 'technical_support_specialist'
    RETURNING request_id
"""

EMPLOYEE_REQUESTS = """
    SELECT request_id, text, status, response FROM requests
    WHERE sent_by_employee_id = %s ORDER BY request_id DESC
"""

NETWORK_INCIDENTS = """
    SELECT stations.address, COUNT(bicycles.bicycle_id) AS fleet_count,
           COUNT(bicycles.bicycle_id) FILTER (WHERE bicycles.status = 'available') AS available_count,
           COUNT(bicycles.bicycle_id) FILTER (
               WHERE bicycles.status IN ('under_inspection', 'under_maintenance', 'under_repair')
           ) AS workshop_count
    FROM stations LEFT JOIN bicycles USING (station_id)
    GROUP BY stations.station_id, stations.address ORDER BY stations.address
"""

NETWORK_STAFF = """
    SELECT employees.forename, employees.surname, positions.description AS position, stations.address
    FROM employees
    JOIN positions USING (position_id)
    LEFT JOIN stations USING (station_id)
    WHERE employees.is_active
    ORDER BY stations.address NULLS LAST, employees.surname, employees.forename
"""

STATION_STAFF = """
    SELECT employee_id, forename, surname, positions.description AS position, is_active
    FROM employees JOIN positions USING (position_id)
    WHERE station_id = %s AND positions.name IN ('mechanic', 'rental_assistant')
    ORDER BY surname, forename, employee_id
"""

CHANGE_STATION_STAFF = """
    UPDATE employees SET is_active = %(is_active)s
    FROM positions
    WHERE employees.position_id = positions.position_id
      AND positions.name IN ('mechanic', 'rental_assistant')
      AND employee_id = %(record)s AND station_id = %(station)s
    RETURNING employee_id
"""

STATION_FINANCES = """
    SELECT rental_revenue, penalty_revenue, refunds, total_revenue
    FROM station_revenue JOIN stations USING (address) WHERE stations.station_id = %s
"""
