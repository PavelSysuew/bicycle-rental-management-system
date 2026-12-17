BEGIN;
CREATE INDEX rentals_customer_history_idx ON rentals (customer_id, start DESC, rental_id DESC);
CREATE INDEX rentals_station_history_idx ON rentals (station_id, start DESC, rental_id DESC);
CREATE INDEX payments_paid_at_idx ON payments (paid_at) INCLUDE (rental_id, cost) WHERE status = 'paid';
COMMIT;
