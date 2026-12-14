import json
from datetime import datetime
from fastapi import FastAPI, Header, HTTPException
from pydantic import BaseModel
import pymysql

app = FastAPI()


def read_secret(name):
    # Docker mounts each secret as a file in /run/secrets
    with open(f"/run/secrets/{name}") as f:
        return f.read().strip()


class Finding(BaseModel):
    check: str
    severity: str
    resource_type: str
    resource_id: str
    region: str
    detected_at: datetime


def get_db():
    db = json.loads(read_secret("db_secret"))
    return pymysql.connect(
        host=db["host"],
        user=db["username"],
        password=db["password"],
        database=db["dbname"],
        cursorclass=pymysql.cursors.DictCursor,
    )


@app.on_event("startup")
def create_table():
    conn = get_db()
    with conn.cursor() as cur:
        cur.execute(
            """CREATE TABLE IF NOT EXISTS findings (
            id INT AUTO_INCREMENT PRIMARY KEY,
            check_name VARCHAR(100), severity VARCHAR(20),
            resource_type VARCHAR(100), resource_id VARCHAR(100),
            region VARCHAR(30), detected_at DATETIME)"""
        )
    conn.commit()
    conn.close()


@app.get("/health")
def health():
    return {"status": "healthy"}


@app.post("/findings", status_code=201)
def add_finding(finding: Finding, x_api_key: str = Header(None)):
    if x_api_key != read_secret("api_key"):
        raise HTTPException(status_code=401, detail="Invalid API key")
    conn = get_db()
    with conn.cursor() as cur:
        cur.execute(
            "INSERT INTO findings (check_name, severity, resource_type, "
            "resource_id, region, detected_at) "
            "VALUES (%s, %s, %s, %s, %s, %s)",
            (
                finding.check,
                finding.severity,
                finding.resource_type,
                finding.resource_id,
                finding.region,
                finding.detected_at,
            ),
        )
    conn.commit()
    conn.close()
    return {"status": "saved"}


@app.get("/findings")
def list_findings():
    conn = get_db()
    with conn.cursor() as cur:
        cur.execute("SELECT * FROM findings ORDER BY id DESC")
        rows = cur.fetchall()
    conn.close()
    return rows
