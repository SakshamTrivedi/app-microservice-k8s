import os
import socket
from fastapi import FastAPI, Response
from prometheus_client import Counter, generate_latest, CONTENT_TYPE_LATEST

app = FastAPI(title="DevOps Portfolio Microservice", version="1.0.0")

REQUEST_COUNT = Counter("app_requests_total", "Total HTTP requests processed", ["method", "endpoint"],)

@app.get("/")
def root():
	REQUEST_COUNT.labels(method="GET", endpoint="/").inc()
	return {
		"service": os.getenv("APP_NAME", "portfolio-api"),
		"environment": os.getenv("APP_ENV", "local"),
		"pod_hostname": socket.gethostname(),
		"status": "running",
	}

@app.get("/health")
def health_check():
	return {"ststus": "healthy"}

@app.get("/metrics")
def metrics():
	return Response(content=generate_latest(), media_type=CONTENT_TYPE_LATEST)
