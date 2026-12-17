#!/bin/bash
set -euo pipefail
sql_directory=${BICYCLE_SQL_DIR:-/project/database}

psql -X -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" \
    -v rental_count=600 -f "$sql_directory/setup.sql"

psql -X -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<'SQL'
\getenv app_password APP_DB_PASSWORD
CREATE ROLE bicycle_web LOGIN PASSWORD :'app_password';
REVOKE CONNECT ON DATABASE bicycle_rental FROM PUBLIC;
GRANT CONNECT ON DATABASE bicycle_rental TO bicycle_web;
SQL
psql -X -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" \
    -f "$sql_directory/web_permissions.sql"
