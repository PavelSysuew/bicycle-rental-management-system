FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY app.py management.py payment_queries.py portal.py portal_queries.py staff_queries.py ./
COPY static ./static
COPY templates ./templates
RUN useradd --create-home app
USER app
CMD ["python", "-m", "uvicorn", "app:app", "--host", "0.0.0.0"]
