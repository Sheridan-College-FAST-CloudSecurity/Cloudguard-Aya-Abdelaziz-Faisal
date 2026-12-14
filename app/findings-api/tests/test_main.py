from fastapi.testclient import TestClient
from main import app

client = TestClient(app)


def test_health():
    r = client.get("/health")
    assert r.status_code == 200
    assert r.json() == {"status": "healthy"}


def test_post_without_api_key():
    r = client.post("/findings", json={})
    assert r.status_code in (401, 422)


def test_post_bad_body():
    r = client.post(
        "/findings", json={"check": "x"}, headers={"X-API-Key": "wrong"}
    )
    assert r.status_code == 422
