\set ON_ERROR_STOP on
\ir create_database.sql
\ir migrations/001_rental_integrity.sql
\ir migrations/002_payment_integrity.sql
\ir triggers.sql
\ir functions.sql
\o /dev/null
\ir data.sql
\o
\if :{?rental_count}
\ir load_history.sql
\endif
\o /dev/null
\ir views.sql
\o
\if :{?skip_indexes}
\else
\ir indexes.sql
\endif
