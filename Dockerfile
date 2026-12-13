FROM python:3.11-slim-bookworm AS builder

WORKDIR /build

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

RUN python -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

COPY src/requirements.txt .
RUN pip install --no-cache-dir --upgrade pip && pip install --no-cache-dir -r requirements.txt

FROM gcr.io/distroless/python3-debian12:nonroot

WORKDIR /app

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1
ENV PYTHONPATH="/opt/venv/lib/python3.11/site-packages:/app"

COPY --from=builder /opt/venv /opt/venv
COPY src/ ./src/

EXPOSE 8000

ENTRYPOINT ["/usr/bin/python3", "-m", "uvicorn", "src.main:app", "--host", "0.0.0.0", "--port", "8000"]
