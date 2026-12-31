"""Las pruebas BORRAN y recrean la base, así que solo aceptan una base local."""
import asyncio
import os
from pathlib import Path
from urllib.parse import urlparse

import asyncpg
import pytest

URL = os.getenv("TEST_DATABASE_URL", "postgresql://postgres:postgres@localhost:5432/buenprovecho_test")
_partes = urlparse(URL)
if (
    _partes.hostname not in {"localhost", "127.0.0.1"}
    or not _partes.path.endswith("_test")
    or _partes.query
):
    raise RuntimeError(
        "TEST_DATABASE_URL debe ser local, terminar en _test y no llevar parámetros. Nunca uses Neon."
    )

# Se fijan antes de importar la app; load_dotenv no los sobrescribe.
os.environ.update(DATABASE_URL=URL, DB_SSL="disable", JWT_SECRET="solo-para-pruebas-" + "x" * 32)

from fastapi.testclient import TestClient  # noqa: E402

from app.main import app  # noqa: E402

MIGRACIONES = Path(__file__).parents[1] / "db" / "migraciones"


async def _recrear():
    con = await asyncpg.connect(URL, ssl=False)
    try:
        await con.execute("DROP SCHEMA public CASCADE; CREATE SCHEMA public")
        for archivo in sorted(MIGRACIONES.glob("*.sql")):
            await con.execute(archivo.read_text(encoding="utf-8"))
    finally:
        await con.close()


@pytest.fixture
def cliente():
    asyncio.run(_recrear())
    with TestClient(app) as c:
        yield c
        from app.db import engine

        c.portal.call(engine.dispose)


@pytest.fixture
def sesion(cliente):
    def _crear(email="ana@example.com"):
        datos = {"nombre": "Ana", "email": email, "password": "clave-segura-1"}
        assert cliente.post("/api/auth/register", json=datos).status_code == 201
        r = cliente.post("/api/auth/login", json={"email": email, "password": datos["password"]})
        return {"Authorization": f"Bearer {r.json()['token']}"}

    return _crear
