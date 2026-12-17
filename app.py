import os
import secrets
from pathlib import Path

import psycopg
from fastapi import FastAPI, HTTPException, Query, Request
from fastapi.exceptions import RequestValidationError
from fastapi.responses import HTMLResponse, RedirectResponse
from fastapi.staticfiles import StaticFiles
from starlette.middleware.sessions import SessionMiddleware

from portal import connect_database, csrf_token, local_datetime, router, templates
from management import router as management_router

app = FastAPI(title="Прокат велосипедов")
project_directory = Path(__file__).resolve().parent
app.mount("/static", StaticFiles(directory=project_directory / "static"), name="static")
app.add_middleware(
    SessionMiddleware,
    secret_key=os.environ.get("SESSION_SECRET") or secrets.token_urlsafe(32),
    max_age=8 * 60 * 60,
)
app.include_router(router)
app.include_router(management_router)

STATIONS_SQL = """
    SELECT station_id, address
    FROM stations
    WHERE status = 'operational'
    ORDER BY address
"""

CATALOGUE_SQL = """
    SELECT bicycles.bicycle_id, stations.address, bicycle_types.model, bicycles.serial_number
    FROM bicycles
    JOIN bicycle_types
        ON bicycles.bicycle_type_id = bicycle_types.bicycle_type_id
    JOIN stations
        ON bicycles.station_id = stations.station_id
    WHERE bicycles.status = 'available'
      AND stations.status = 'operational'
      AND (
          CAST(%(station_id)s AS integer) IS NULL
          OR stations.station_id = %(station_id)s
      )
      AND (
          CAST(%(start_at)s AS timestamptz) IS NULL
          OR NOT EXISTS (
              SELECT 1
              FROM rentals
              WHERE rentals.bicycle_id = bicycles.bicycle_id
                AND rentals.status <> 'cancelled'
                AND rentals.start < CAST(%(end_at)s AS timestamptz) + INTERVAL '10 minutes'
                AND GREATEST(rentals.planned_end, rentals.actual_end) > CAST(%(start_at)s AS timestamptz) - INTERVAL '10 minutes'
          )
      )
"""

CATALOGUE_SORTS = {
    "station": "address, model, serial_number",
    "model": "model, address, serial_number",
    "serial": "serial_number",
}
PAGE_SIZE = 20


@app.get("/bicycles", response_class=HTMLResponse)
def show_bicycles(
    request: Request,
    start_at: str = "",
    end_at: str = "",
    station_id: str = "",
    sort: str = "station",
    page: int = Query(1, ge=1, le=10000),
):
    error = None
    selected_station = None
    start_time = None
    end_time = None
    try:
        selected_station = int(station_id) if station_id else None
        if selected_station is not None and not 1 <= selected_station <= 2147483647:
            raise ValueError
        start_time = local_datetime(start_at) if start_at else None
        end_time = local_datetime(end_at) if end_at else None
    except ValueError:
        error = "Проверьте выбранный пункт, дату и время."
    if sort not in CATALOGUE_SORTS:
        error = "Проверьте выбранную сортировку."

    if not error and start_time is not None and end_time is not None:
        if start_time >= end_time:
            error = "Окончание проката должно быть позже начала."
    elif not error and (start_time is not None or end_time is not None):
        error = "Укажите начало и окончание проката."

    stations = []
    bicycles = []
    total = 0
    status_code = 400 if error else 200

    try:
        with connect_database() as connection:
            stations = connection.execute(STATIONS_SQL).fetchall()
            if not error:
                parameters = {
                    "station_id": selected_station,
                    "start_at": start_time,
                    "end_at": end_time,
                }
                total = connection.execute(
                    f"SELECT count(*) AS total FROM ({CATALOGUE_SQL}) AS catalogue", parameters
                ).fetchone()["total"]
                page_count = max(1, (total + PAGE_SIZE - 1) // PAGE_SIZE)
                page = min(page, page_count)
                parameters.update(limit=PAGE_SIZE, offset=(page - 1) * PAGE_SIZE)
                order = CATALOGUE_SORTS[sort]
                bicycles = connection.execute(
                    CATALOGUE_SQL + f" ORDER BY {order} LIMIT %(limit)s OFFSET %(offset)s", parameters
                ).fetchall()
    except psycopg.Error:
        error = "Каталог временно недоступен. Попробуйте обновить страницу."
        status_code = 503

    return templates.TemplateResponse(
        request=request,
        name="bicycles.html",
        context={
            "bicycles": bicycles,
            "stations": stations,
            "station_id": selected_station,
            "has_filters": any((station_id, start_at, end_at)),
            "error": error,
            "sort": sort,
            "total": total,
            "previous_page": request.url.include_query_params(page=page - 1) if page > 1 else None,
            "next_page": request.url.include_query_params(page=page + 1) if page * PAGE_SIZE < total else None,
            "can_book": bool(start_time and end_time and request.session.get("account") == "client"),
            "csrf": csrf_token(request),
        },
        status_code=status_code,
    )


@app.get("/")
def home():
    return RedirectResponse(url="/bicycles")


@app.exception_handler(HTTPException)
def request_error(request: Request, error: HTTPException):
    return templates.TemplateResponse(
        request=request,
        name="message.html",
        context={"error": error.detail},
        status_code=error.status_code,
    )


@app.exception_handler(psycopg.Error)
def database_error(request: Request, error: psycopg.Error):
    return templates.TemplateResponse(
        request=request,
        name="message.html",
        context={"error": "Данные недоступны. Проверьте подключение к базе и права роли приложения."},
        status_code=503,
    )


@app.exception_handler(RequestValidationError)
def invalid_form(request: Request, error: RequestValidationError):
    return templates.TemplateResponse(
        request=request,
        name="message.html",
        context={"error": "Проверьте обязательные поля, формат дат и допустимые значения."},
        status_code=422,
    )
