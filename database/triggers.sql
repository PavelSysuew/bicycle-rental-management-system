--файл с тригерами
--пока что не начинал разработку
BEGIN;
CREATE TABLE audit_log (
    audit_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    table_name text NOT NULL,
    operation text NOT NULL CHECK (operation IN ('INSERT', 'UPDATE', 'DELETE')),
    changed_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    changed_by name NOT NULL,
    old_row jsonb,
    new_row jsonb
);

CREATE FUNCTION record_row_change()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public
AS $$
BEGIN
    INSERT INTO public.audit_log (table_name, operation, changed_by, old_row, new_row)
    VALUES (TG_TABLE_NAME, TG_OP, session_user, to_jsonb(OLD), to_jsonb(NEW));
    RETURN NULL;
END;
$$;
REVOKE EXECUTE ON FUNCTION record_row_change() FROM PUBLIC;

CREATE TRIGGER audit_rentals
AFTER INSERT OR UPDATE OR DELETE ON rentals
FOR EACH ROW EXECUTE FUNCTION record_row_change();

CREATE TRIGGER audit_write_off_requests
AFTER INSERT OR UPDATE OR DELETE ON write_off_requests
FOR EACH ROW EXECUTE FUNCTION record_row_change();

CREATE FUNCTION check_maintenance_responsibility()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
    service_type text;
BEGIN
    SELECT job_type INTO service_type
    FROM service_jobs WHERE service_job_id = NEW.service_job_id FOR SHARE;
    IF service_type = 'scheduled_maintenance' AND NEW.responsibility IS DISTINCT FROM 'company' THEN
        RAISE EXCEPTION 'Scheduled maintenance must be charged to the company'
            USING ERRCODE = 'check_violation';
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER damage_maintenance_responsibility
BEFORE INSERT OR UPDATE OF service_job_id, responsibility ON damage_cases
FOR EACH ROW EXECUTE FUNCTION check_maintenance_responsibility();

CREATE FUNCTION check_maintenance_job_type()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.job_type = 'scheduled_maintenance' AND EXISTS (
        SELECT 1 FROM damage_cases WHERE service_job_id = NEW.service_job_id
        AND responsibility IS DISTINCT FROM 'company'
    ) THEN
        RAISE EXCEPTION 'The existing damage is not assigned to the company'
            USING ERRCODE = 'check_violation';
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER service_maintenance_responsibility
BEFORE UPDATE OF job_type ON service_jobs
FOR EACH ROW EXECUTE FUNCTION check_maintenance_job_type();

CREATE FUNCTION check_refund_payment()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
    refundable numeric;
BEGIN
    SELECT payments.cost INTO refundable
    FROM payments JOIN rentals USING (rental_id)
    WHERE payments.payment_id = NEW.payment_id AND payments.type = 'rental_fee'
      AND payments.status = 'paid' AND rentals.status = 'cancelled'
    FOR SHARE OF payments, rentals;
    IF refundable IS DISTINCT FROM NEW.cost THEN
        RAISE EXCEPTION 'Refund must match a paid fee for a cancelled booking'
            USING ERRCODE = 'check_violation';
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER refund_paid_rental
BEFORE INSERT OR UPDATE ON payment_refunds
FOR EACH ROW EXECUTE FUNCTION check_refund_payment();
COMMIT;
