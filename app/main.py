import logging
import os

from flask import Flask, jsonify

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
app = Flask(__name__)


@app.get("/")
def home():
    app.logger.info("home requested")
    return jsonify(service="cloud-deployment-pipeline", version=os.getenv("APP_VERSION", "dev"))


@app.get("/health")
def health():
    return jsonify(status="ok")
