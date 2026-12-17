from datetime import date
from decimal import Decimal

from fastapi import APIRouter, Form, HTTPException, Request
from fastapi.responses import RedirectResponse
from psycopg.errors import ForeignKeyViolation, UniqueViolation

from portal import check_csrf, connect_database, csrf_token, find_account, require_role, templates

router = APIRouter()


@router.get("/management/models")
def list_models(request: Request):
    with connect_database() as connection:
        require_role(connection, request, "network_manager")
        models = connection.execute("""
            SELECT bicycle_type_id, model, description FROM bicycle_types ORDER BY model
        """).fetchall()
    return templates.TemplateResponse(
        request=request,
        name="models.html",
        context={"models": models, "csrf": csrf_token(request)},
    )


@router.post("/management/models")
def add_model(request: Request, model: str = Form(), description: str = Form(""), csrf: str = Form()):
    check_csrf(request, csrf)
    model, description = model_fields(model, description)
    try:
        with connect_database() as connection:
            require_role(connection, request, "network_manager")
            connection.execute(
                "INSERT INTO bicycle_types (model, description) VALUES (%s, %s)", (model, description)
            )
    except UniqueViolation as error:
        raise HTTPException(409, "Модель с таким названием уже есть.") from error
    return RedirectResponse("/management/models", status_code=303)


@router.post("/management/models/{model_id}")
def change_model(
    request: Request,
    model_id: int,
    action: str = Form(),
    model: str = Form(""),
    description: str = Form(""),
    csrf: str = Form(),
):
    check_csrf(request, csrf)
    try:
        with connect_database() as connection:
            require_role(connection, request, "network_manager")
            if action == "save":
                model, description = model_fields(model, description)
                result = connection.execute(
                    "UPDATE bicycle_types SET model = %s, description = %s WHERE bicycle_type_id = %s",
                    (model, description, model_id),
                )
            elif action == "delete":
                result = connection.execute(
                    "DELETE FROM bicycle_types WHERE bicycle_type_id = %s", (model_id,)
                )
            else:
                raise HTTPException(400, "Выберите действие.")
            if result.rowcount == 0:
                raise HTTPException(404, "Модель не найдена.")
    except UniqueViolation as error:
        raise HTTPException(409, "Модель с таким названием уже есть.") from error
    except ForeignKeyViolation as error:
        raise HTTPException(409, "На модель ссылаются велосипеды или тарифы.") from error
    return RedirectResponse("/management/models", status_code=303)


def model_fields(model, description):
    model, description = model.strip(), description.strip()
    if not 1 <= len(model) <= 120 or len(description) > 1000:
        raise HTTPException(400, "Укажите название до 120 символов и описание до 1000 символов.")
    return model, description or None


def fleet_account(connection, request):
    person = find_account(connection, request.session.get("account"))
    if person is None or person["role"] not in ("network_manager", "station_administrator"):
        raise HTTPException(403, "У этой учётной записи нет доступа к управлению парком.")
    return person


@router.get("/management/bicycles")
def list_bicycles(request: Request, page: int = 1):
    if not 1 <= page <= 10000:
        raise HTTPException(400, "Проверьте номер страницы.")
    with connect_database() as connection:
        person = fleet_account(connection, request)
        station = person["station_id"]
        rows = connection.execute("""
            SELECT bicycle_id, bicycle_type_id, station_id, serial_number, purchase_date, purchase_price, status
            FROM bicycles WHERE (%(station)s::integer IS NULL OR station_id = %(station)s)
            ORDER BY serial_number LIMIT 21 OFFSET %(offset)s
        """, {"station": station, "offset": (page - 1) * 20}).fetchall()
        models = connection.execute("SELECT bicycle_type_id, model FROM bicycle_types ORDER BY model").fetchall()
        stations = connection.execute("""
            SELECT station_id, address FROM stations
            WHERE (%(station)s::integer IS NULL OR station_id = %(station)s) ORDER BY address
        """, {"station": station}).fetchall()
    return templates.TemplateResponse(
        request=request, name="fleet.html",
        context={"rows": rows[:20], "models": models, "stations": stations, "page": page,
                 "has_next": len(rows) > 20, "csrf": csrf_token(request)},
    )


@router.post("/management/bicycles")
def add_bicycle(
    request: Request,
    bicycle_type_id: int = Form(),
    station_id: int = Form(),
    serial_number: str = Form(),
    purchase_date: date = Form(),
    purchase_price: Decimal = Form(ge=0, max_digits=12, decimal_places=2),
    csrf: str = Form(),
):
    check_csrf(request, csrf)
    serial_number = check_serial_number(serial_number)
    try:
        with connect_database() as connection:
            person = fleet_account(connection, request)
            if person["station_id"] is not None and station_id != person["station_id"]:
                raise HTTPException(403, "Укажите свой пункт проката.")
            connection.execute("""
                INSERT INTO bicycles (station_id, bicycle_type_id, serial_number, purchase_date, purchase_price, status)
                VALUES (%s, %s, %s, %s, %s, 'available')
            """, (station_id, bicycle_type_id, serial_number, purchase_date, purchase_price))
    except ForeignKeyViolation as error:
        raise HTTPException(400, "Выберите существующие пункт и модель.") from error
    except UniqueViolation as error:
        raise HTTPException(409, "Такой серийный номер уже есть.") from error
    return RedirectResponse("/management/bicycles", status_code=303)


@router.post("/management/bicycles/{bicycle_id}")
def change_bicycle(
    request: Request,
    bicycle_id: int,
    action: str = Form(),
    serial_number: str = Form(""),
    purchase_date: date | None = Form(None),
    purchase_price: Decimal | None = Form(None, ge=0, max_digits=12, decimal_places=2),
    csrf: str = Form(),
):
    check_csrf(request, csrf)
    try:
        with connect_database() as connection:
            person = fleet_account(connection, request)
            parameters = {"bicycle_id": bicycle_id, "station": person["station_id"]}
            scope = " WHERE bicycle_id = %(bicycle_id)s AND (%(station)s::integer IS NULL OR station_id = %(station)s)"
            if action == "save":
                if purchase_date is None or purchase_price is None:
                    raise HTTPException(400, "Укажите дату и стоимость покупки.")
                parameters.update(serial=check_serial_number(serial_number), date=purchase_date, price=purchase_price)
                result = connection.execute(
                    "UPDATE bicycles SET serial_number = %(serial)s, purchase_date = %(date)s, purchase_price = %(price)s"
                    + scope, parameters,
                )
            elif action == "delete":
                result = connection.execute("DELETE FROM bicycles" + scope, parameters)
            else:
                raise HTTPException(400, "Выберите действие.")
            if result.rowcount == 0:
                raise HTTPException(404, "Велосипед в доступных пунктах не найден.")
    except ForeignKeyViolation as error:
        raise HTTPException(409, "Для велосипеда уже есть история. Используйте заявку на списание.") from error
    except UniqueViolation as error:
        raise HTTPException(409, "Такой серийный номер уже есть.") from error
    return RedirectResponse("/management/bicycles", status_code=303)


def check_serial_number(serial_number):
    serial_number = serial_number.strip()
    if not 1 <= len(serial_number) <= 80:
        raise HTTPException(400, "Укажите серийный номер до 80 символов.")
    return serial_number


@router.get("/management/tariffs")
def list_tariffs(request: Request):
    with connect_database() as connection:
        require_role(connection, request, "network_manager")
        tariffs = connection.execute("""
            SELECT bicycle_type_id, model, tariff_id, hourly_rate, daily_rate, status
            FROM bicycle_types LEFT JOIN tariffs USING (bicycle_type_id)
            ORDER BY model, (status = 'active') DESC NULLS LAST, tariff_id DESC
        """).fetchall()
    return templates.TemplateResponse(
        request=request, name="tariffs.html",
        context={"rows": tariffs, "csrf": csrf_token(request)},
    )


@router.post("/management/tariffs")
def replace_tariff(
    request: Request,
    bicycle_type_id: int = Form(),
    hourly_rate: Decimal = Form(ge=0, max_digits=12, decimal_places=2),
    daily_rate: Decimal = Form(ge=0, max_digits=12, decimal_places=2),
    csrf: str = Form(),
):
    check_csrf(request, csrf)
    with connect_database() as connection:
        require_role(connection, request, "network_manager")
        model = connection.execute(
            "SELECT bicycle_type_id FROM bicycle_types WHERE bicycle_type_id = %s FOR UPDATE",
            (bicycle_type_id,),
        ).fetchone()
        if model is None:
            raise HTTPException(404, "Модель не найдена.")
        connection.execute("""
            UPDATE tariffs SET status = 'archived' WHERE bicycle_type_id = %s AND status = 'active'
        """, (bicycle_type_id,))
        connection.execute("""
            INSERT INTO tariffs (bicycle_type_id, hourly_rate, daily_rate, status)
            VALUES (%s, %s, %s, 'active')
        """, (bicycle_type_id, hourly_rate, daily_rate))
    return RedirectResponse("/management/tariffs", status_code=303)
