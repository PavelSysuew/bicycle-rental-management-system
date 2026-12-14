import os
import secrets
from datetime import datetime
from pathlib import Path
from zoneinfo import ZoneInfo

import psycopg
from fastapi import APIRouter, Form, HTTPException, Request
from fastapi.responses import HTMLResponse, RedirectResponse
from fastapi.templating import Jinja2Templates
from psycopg.rows import dict_row

import portal_queries as queries
import staff_queries

router = APIRouter()
templates = Jinja2Templates(directory=Path(__file__).resolve().parent / "templates")
MOSCOW = ZoneInfo("Europe/Moscow")
LOCAL_DATABASE_URL = "postgresql://bicycle_web@127.0.0.1:5432/bicycle_rental"

# Эти пароли публичны и относятся только к демонстрационным записям из data.sql.
DEMO_ACCOUNTS = {
    "client": ("Клиент", "customer", "+7 (000) 621-43-08", "demo-client"),
    "assistant": ("Ассистент", "rental_assistant", "+7 (000) 240-61-32", "demo-assistant"),
    "mechanic": ("Механик", "mechanic", "+7 (000) 609-84-51", "demo-mechanic"),
    "admin": ("Администратор пункта", "station_administrator", "+7 (000) 495-27-68", "demo-admin"),
    "manager": ("Управляющий сетью", "network_manager", "+7 (000) 291-58-47", "demo-manager"),
    "support": ("Специалист поддержки", "technical_support_specialist", "+7 (000) 731-28-13", "demo-support"),
}

RENTAL_COLUMNS = (
    ("rental_id", "№"), ("model", "Модель"), ("address", "Пункт"),
    ("start", "Начало"), ("planned_end", "Окончание"), ("status", "Статус"),
)
WRITE_OFF_COLUMNS = (
    ("serial_number", "Велосипед"), ("reason", "Причина"), ("status", "Статус"),
)

LABELS = {
    "available": "Готов к выдаче", "under_maintenance": "На обслуживании",
    "under_inspection": "На осмотре", "under_repair": "В ремонте",
    "rented": "Выдан", "written_off": "Списан", "operational": "Работает",
    "temporarily_closed": "Временно закрыт", "permanently_closed": "Закрыт",
    "booked": "Забронирован", "active": "В прокате", "cancelled": "Отменён",
    "completed": "Завершён", "pending": "Ожидает", "in_progress": "В работе",
    "approved": "Одобрен", "rejected": "Отклонён", "paid": "Оплачен",
    "awaiting_payment": "Ожидает оплаты", "overdue": "Просрочен",
    "rental_fee": "Оплата проката", "late_return_penalty": "Штраф за просрочку",
    "inspection": "Осмотр", "scheduled_maintenance": "Плановое обслуживание",
    "repair": "Ремонт", "customer": "Клиент", "company": "Компания",
}


def display_value(value):
    if value is None:
        return "—"
    if isinstance(value, datetime):
        return value.astimezone(MOSCOW).strftime("%d.%m.%Y %H:%M")
    return LABELS.get(value, value)


templates.env.filters["display"] = display_value


def connect_database():
    url = os.environ.get("DATABASE_URL") or LOCAL_DATABASE_URL
    return psycopg.connect(url, row_factory=dict_row)


def local_datetime(value):
    parsed = datetime.fromisoformat(value)
    return parsed if parsed.tzinfo is not None else parsed.replace(tzinfo=MOSCOW)


def csrf_token(request):
    if "csrf_token" not in request.session:
        request.session["csrf_token"] = secrets.token_urlsafe(32)
    return request.session["csrf_token"]


def check_csrf(request, token):
    if not secrets.compare_digest(csrf_token(request).encode(), token.encode()):
        raise HTTPException(403, "Обновите страницу и повторите действие.")


def find_account(connection, username):
    demo_account = DEMO_ACCOUNTS.get(username)
    if demo_account is None:
        return None

    label, role, phone, _ = demo_account
    if role == "customer":
        person = connection.execute(queries.CUSTOMER_ACCOUNT, (phone,)).fetchone()
    else:
        person = connection.execute(queries.EMPLOYEE_ACCOUNT, (phone, role)).fetchone()
    if person is not None:
        person["role"] = role
        person["label"] = label
    return person


def require_role(connection, request, role):
    person = find_account(connection, request.session.get("account"))
    if person is None or person["role"] != role:
        raise HTTPException(403, "У этой учётной записи нет доступа к действию.")
    return person


def login_page(request, error=None, status_code=200):
    return templates.TemplateResponse(
        request=request,
        name="login.html",
        context={"accounts": DEMO_ACCOUNTS, "csrf": csrf_token(request), "error": error},
        status_code=status_code,
    )


@router.get("/login", response_class=HTMLResponse)
def login(request: Request):
    return login_page(request)


@router.post("/login")
def sign_in(request: Request, username: str = Form(), password: str = Form(), csrf: str = Form()):
    check_csrf(request, csrf)
    username = username.strip().lower()
    account = DEMO_ACCOUNTS.get(username)
    if account is None or not secrets.compare_digest(account[3].encode(), password.encode()):
        return login_page(request, "Проверьте логин и пароль.", 401)

    with connect_database() as connection:
        person = find_account(connection, username)
    if person is None:
        return login_page(request, "Эта демонстрационная запись отсутствует в базе.", 403)

    request.session.clear()
    request.session["account"] = username
    return RedirectResponse("/dashboard", status_code=303)


@router.post("/logout")
def sign_out(request: Request, csrf: str = Form()):
    check_csrf(request, csrf)
    request.session.clear()
    return RedirectResponse("/login", status_code=303)


def dashboard_sections(connection, person):
    sections = []

    def add(title, columns, statement, parameters=(), actions=None):
        rows = connection.execute(statement, parameters).fetchall()
        sections.append({"title": title, "columns": columns, "rows": rows, "actions": actions})

    role = person["role"]
    station = (person["station_id"],)
    person_id = (person["person_id"],)
    if role == "customer":
        add("Мои прокаты", RENTAL_COLUMNS, queries.CUSTOMER_RENTALS, person_id)
        add("Мои платежи", (
            ("rental_id", "Прокат №"), ("type", "Тип"), ("cost", "Сумма, ₽"), ("status", "Статус"),
        ), queries.CUSTOMER_PAYMENTS, person_id)
        add("Мои запросы в поддержку", (
            ("request_id", "№"), ("text", "Запрос"), ("status", "Статус"), ("response", "Ответ"),
        ), queries.CUSTOMER_REQUESTS, person_id)
    elif role == "rental_assistant":
        add("Прокаты моего пункта", RENTAL_COLUMNS, queries.STATION_RENTALS, station, "rentals")
        add("Велосипеды моего пункта", (
            ("model", "Модель"), ("serial_number", "Велосипед"), ("status", "Состояние"),
        ), queries.STATION_BICYCLES, station)
    elif role == "mechanic":
        add("Технические работы", (
            ("serial_number", "Велосипед"), ("job_type", "Работа"),
            ("status", "Статус"), ("started_at", "Начало"),
        ), queries.SERVICE_JOBS, station, "jobs")
        add("Заявки на списание", WRITE_OFF_COLUMNS, queries.WRITE_OFF_REQUESTS, station, "write_offs")
    elif role == "station_administrator":
        add("Прокаты моего пункта", RENTAL_COLUMNS, queries.STATION_RENTALS, station)
        add("Заявки на списание", WRITE_OFF_COLUMNS, queries.WRITE_OFF_REQUESTS, station)
        add("Повреждения", (
            ("serial_number", "Велосипед"), ("description", "Повреждение"),
            ("responsibility", "Ответственный"), ("status", "Статус"),
        ), queries.DAMAGE_CASES, station, "damage")
    elif role == "network_manager":
        add("Сводка по сети", (
            ("address", "Пункт"), ("status", "Статус"), ("bookings", "Брони"),
            ("completed", "Завершено"), ("revenue", "Выручка, ₽"),
        ), queries.NETWORK_SUMMARY)
        add("Состояние парка", (
            ("address", "Пункт"), ("fleet_count", "Всего"),
            ("available_count", "Готовы к выдаче"), ("workshop_count", "На осмотре или обслуживании"),
        ), staff_queries.NETWORK_INCIDENTS)
    if role in ("rental_assistant", "station_administrator"):
        add("Мои обращения в поддержку", (
            ("request_id", "№"), ("text", "Запрос"), ("status", "Статус"), ("response", "Ответ"),
        ), staff_queries.EMPLOYEE_REQUESTS, person_id)
    return sections


@router.get("/dashboard", response_class=HTMLResponse)
def dashboard(request: Request):
    with connect_database() as connection:
        person = find_account(connection, request.session.get("account"))
        if person is None:
            return RedirectResponse("/login", status_code=303)

        sections = dashboard_sections(connection, person)
        requests = []
        bicycles = []
        specialists = []
        if person["role"] == "technical_support_specialist":
            requests = connection.execute(queries.SUPPORT_REQUESTS, (person["person_id"],)).fetchall()
        if person["role"] == "mechanic":
            bicycles = connection.execute(queries.STATION_BICYCLES, (person["station_id"],)).fetchall()
        if person["role"] in ("rental_assistant", "station_administrator"):
            specialists = connection.execute(staff_queries.SUPPORT_SPECIALISTS).fetchall()

    return templates.TemplateResponse(
        request=request,
        name="dashboard.html",
        context={
            "person": person,
            "sections": sections,
            "support_requests": requests,
            "station_bicycles": bicycles,
            "support_specialists": specialists,
            "csrf": csrf_token(request),
            "message": request.session.pop("message", None),
        },
    )


@router.post("/bookings")
def book_bicycle(
    request: Request,
    bicycle_id: int = Form(),
    start_at: str = Form(),
    end_at: str = Form(),
    csrf: str = Form(),
):
    check_csrf(request, csrf)
    try:
        start = local_datetime(start_at)
        end = local_datetime(end_at)
    except ValueError as error:
        raise HTTPException(400, "Проверьте дату и время проката.") from error
    if start >= end or start <= datetime.now(MOSCOW):
        raise HTTPException(400, "Выберите будущий интервал. Окончание должно быть позже начала.")

    with connect_database() as connection:
        # Блокируем велосипед и перепроверяем расписание отдельной командой.
        connection.execute("SET TRANSACTION ISOLATION LEVEL READ COMMITTED")
        person = require_role(connection, request, "customer")
        connection.execute(queries.LOCK_BICYCLE, (bicycle_id,))
        booking = connection.execute(queries.CREATE_BOOKING, {
            "customer_id": person["person_id"],
            "bicycle_id": bicycle_id,
            "start": start,
            "end": end,
        }).fetchone()
        if booking is None:
            raise HTTPException(409, "Велосипед недоступен на это время. Выберите другой интервал.")

    request.session["message"] = f"Бронь №{booking['rental_id']} создана."
    return RedirectResponse("/dashboard", status_code=303)


@router.post("/requests/{request_id}/resolve")
def resolve_request(
    request: Request,
    request_id: int,
    decision: str = Form(),
    response: str = Form(),
    csrf: str = Form(),
):
    check_csrf(request, csrf)
    response = response.strip()
    if decision not in ("approved", "rejected") or not 1 <= len(response) <= 1000:
        raise HTTPException(400, "Выберите решение и напишите ответ длиной до 1000 символов.")

    with connect_database() as connection:
        person = require_role(connection, request, "technical_support_specialist")
        saved = connection.execute(
            queries.RESOLVE_REQUEST, (decision, response, request_id, person["person_id"])
        ).fetchone()
        if saved is None:
            raise HTTPException(409, "Запрос уже рассмотрен или назначен другому специалисту.")

    request.session["message"] = f"Ответ на запрос №{request_id} сохранён."
    return RedirectResponse("/dashboard", status_code=303)
