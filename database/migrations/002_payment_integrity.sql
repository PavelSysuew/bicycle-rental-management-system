BEGIN;
ALTER TABLE payments ADD CONSTRAINT rental_payment_type_key UNIQUE (rental_id, type);

CREATE TABLE payment_refunds (
    payment_id integer PRIMARY KEY REFERENCES payments (payment_id),
    cost numeric(12, 2) NOT NULL CHECK (cost > 0),
    refunded_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);
COMMIT;
