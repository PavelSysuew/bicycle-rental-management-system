#!/bin/bash
set -euo pipefail

if [[ $# != 1 || ! -r "$1" ]]; then
    echo "Использование: $0 путь-к-файлу.csv" >&2
    exit 2
fi

# Имя файла передаётся оболочкой. PostgreSQL читает CSV через стандартный вход.
project_directory=$(cd -- "$(dirname -- "$0")/.." && pwd)
psql -X -v ON_ERROR_STOP=1 -f "$project_directory/database/import_bicycle_types.sql" < "$1"
