-- Запуск из корня проекта через scripts/import_bicycle_types.sh.
\set ON_ERROR_STOP on
BEGIN;
CREATE TEMP TABLE bicycle_type_import (model text, description text) ON COMMIT DROP;
\copy bicycle_type_import (model, description) FROM pstdin WITH (FORMAT csv, HEADER MATCH)
ALTER TABLE bicycle_type_import ADD CHECK (model IS NOT NULL AND btrim(model) <> '');
INSERT INTO bicycle_types (model, description)
SELECT btrim(model), NULLIF(btrim(description), '') FROM bicycle_type_import;
COMMIT;
