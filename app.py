import os

import psycopg
from fastapi import FastAPI, Request
from fastapi.responses import HTMLResponse
from fastapi.templating import Jinja2Templates
from psycopg.rows import dict_row

app = FastAPI()
templates = Jinja2Templates(directory="templates")

CATALOGUE_SQL = """
    SELECT stations.address, bicycle_types.model, bicycles.serial_number
    FROM bicycles
    JOIN bicycle_types
        ON bicycles.bicycle_type_id = bicycle_types.bicycle_type_id
    JOIN stations
        ON bicycles.station_id = stations.station_id
    WHERE bicycles.status = 'available'
      AND stations.status = 'operational'
    ORDER BY stations.address, bicycle_types.model, bicycles.serial_number
"""


@app.get("/bicycles", response_class=HTMLResponse)
def show_bicycles(request: Request):
    database_url = os.environ["DATABASE_URL"]

    # Выполняем запрос и забираем строки из базы.
    with psycopg.connect(database_url, row_factory=dict_row) as connection:
        result = connection.execute(CATALOGUE_SQL)
        bicycles = result.fetchall()

    # Шаблон подставит эти строки в HTML-таблицу.
    return templates.TemplateResponse(
        request=request,
        name="bicycles.html",
        context={"bicycles": bicycles},
    )
