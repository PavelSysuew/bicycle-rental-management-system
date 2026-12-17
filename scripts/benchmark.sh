#!/bin/bash
set -euo pipefail

cd -- "$(dirname -- "$0")/.."
pg_virtualenv -v 16 bash -euc '
    createdb bicycle_benchmark
    export PGDATABASE=bicycle_benchmark
    psql -X -q -v rental_count="$1" -v skip_indexes=1 -f database/setup.sql
    python3 scripts/benchmark.py
' -- "${1:-100000}"
