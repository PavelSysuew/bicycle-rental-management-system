BEGIN;
CREATE EXTENSION IF NOT EXISTS btree_gist;

ALTER TABLE bicycles ADD CONSTRAINT bicycles_station_key UNIQUE (bicycle_id, station_id);

ALTER TABLE rentals
    ADD CONSTRAINT rental_bicycle_station_fk
        FOREIGN KEY (bicycle_id, station_id) REFERENCES bicycles (bicycle_id, station_id),
    ADD CONSTRAINT rental_time_order_check
        CHECK (planned_end > start AND (actual_end IS NULL OR actual_end >= start)),
    ADD CONSTRAINT rental_schedule_exclusion
        EXCLUDE USING gist (
            bicycle_id WITH =,
            tsrange(start AT TIME ZONE 'UTC',
                    (planned_end AT TIME ZONE 'UTC') + INTERVAL '10 minutes', '[)') WITH &&
        ) WHERE (status <> 'cancelled');

CREATE UNIQUE INDEX one_active_rental_per_bicycle ON rentals (bicycle_id)
    WHERE status = 'active';
COMMIT;
