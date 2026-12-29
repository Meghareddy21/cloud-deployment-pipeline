from main import app


def test_home():
    res = app.test_client().get("/")
    assert res.status_code == 200
    assert res.get_json()["service"] == "cloud-deployment-pipeline"


def test_health():
    assert app.test_client().get("/health").get_json() == {"status": "ok"}
