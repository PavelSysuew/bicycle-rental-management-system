import os
from datetime import datetime
from zoneinfo import ZoneInfo

import psycopg
from fastapi import FastAPI, HTTPException, Request
from fastapi.responses import HTMLResponse
from fastapi.templating import Jinja2Templates
from psycopg.rows import dict_row
from fastapi.responses import HTMLResponse, RedirectResponse

app = FastAPI()
templates = Jinja2Templates(directory="templates")
MOSCOW = ZoneInfo("Europe/Moscow")

CATALOGUE_SQL = """
    SELECT stations.address, bicycle_types.model, bicycles.serial_number
    FROM bicycles
    JOIN bicycle_types
        ON bicycles.bicycle_type_id = bicycle_types.bicycle_type_id
    JOIN stations
        ON bicycles.station_id = stations.station_id
    WHERE bicycles.status = 'available'
      AND stations.status = 'operational'
      AND (
          CAST(%(start_at)s AS timestamptz) IS NULL
          OR NOT EXISTS (
              SELECT 1
              FROM rentals
              WHERE rentals.bicycle_id = bicycles.bicycle_id
                AND rentals.status = 'booked'
                AND rentals.start < CAST(%(end_at)s AS timestamptz) + INTERVAL '10 minutes'
                AND rentals.planned_end + INTERVAL '10 minutes' > CAST(%(start_at)s AS timestamptz)
          )
      )
    ORDER BY stations.address, bicycle_types.model, bicycles.serial_number
"""


@app.get("/bicycles", response_class=HTMLResponse)
def show_bicycles(
    request: Request,
    start_at: datetime | None = None,
    end_at: datetime | None = None,
):
    if start_at is not None or end_at is not None:
        if start_at is None or end_at is None:
            raise HTTPException(400, "Укажи начало и окончание проката.")

        if start_at.tzinfo is None:
            start_at = start_at.replace(tzinfo=MOSCOW)
        if end_at.tzinfo is None:
            end_at = end_at.replace(tzinfo=MOSCOW)

        if start_at >= end_at:
            raise HTTPException(400, "Окончание должно быть позже начала.")

    database_url = os.environ["DATABASE_URL"]
    parameters = {"start_at": start_at, "end_at": end_at}
    with psycopg.connect(database_url, row_factory=dict_row) as connection:
        result = connection.execute(CATALOGUE_SQL, parameters)
        bicycles = result.fetchall()

    return templates.TemplateResponse(
        request=request,
        name="bicycles.html",
        context={"bicycles": bicycles},
    )



@app.get("/")
def home():
    return RedirectResponse(url="/bicycles")