#!/bin/bash
set -euo pipefail

cd -- "$(dirname -- "$0")/.."
pg_virtualenv -v 16 bash -euc '
    createdb bicycle_test
    export PGDATABASE=bicycle_test
    psql -X -q -v ON_ERROR_STOP=1 -f database/create_database.sql -f database/data.sql >/dev/null
    before=$(psql -XAt -c "SELECT md5(string_agg(rentals::text, chr(10) ORDER BY rental_id)) FROM rentals")
    scripts=(database/migrations/001_rental_integrity.sql database/migrations/002_payment_integrity.sql
             database/triggers.sql database/functions.sql database/views.sql database/indexes.sql)
    for sql_file in "${scripts[@]}"; do
        psql -X -q -v ON_ERROR_STOP=1 -f "$sql_file" >/dev/null
    done
    after=$(psql -XAt -c "SELECT md5(string_agg(rentals::text, chr(10) ORDER BY rental_id)) FROM rentals")
    test "$before" = "$after"
    "$1" -m unittest discover -s tests -v
' -- "${PYTHON:-.venv/bin/python}"
