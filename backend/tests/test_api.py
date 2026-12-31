import pytest


def test_registro_duplicado_y_login_incorrecto(cliente, sesion):
    sesion()
    datos = {"nombre": "Otra", "email": "ANA@example.com", "password": "clave-segura-1"}
    assert cliente.post("/api/auth/register", json=datos).status_code == 409
    r = cliente.post("/api/auth/login", json={"email": "ana@example.com", "password": "incorrecta"})
    assert r.status_code == 401


@pytest.mark.parametrize(
    "metodo,ruta",
    [("GET", "/api/perfil"), ("PATCH", "/api/perfil"),
     ("PUT", "/api/perfil/alergias"), ("PUT", "/api/perfil/preferencias")],
)
def test_perfil_exige_sesion(cliente, metodo, ruta):
    assert cliente.request(metodo, ruta, json={"ids": []}).status_code in (401, 403)


def test_perfil_nuevo_esta_vacio(cliente, sesion):
    p = cliente.get("/api/perfil", headers=sesion()).json()
    assert p["presupuesto"] is None and p["alergias"] == [] and p["preferencias"] == []


def test_actualizacion_parcial_conserva_lo_demas(cliente, sesion):
    h = sesion()
    cliente.patch("/api/perfil", headers=h, json={"presupuesto": 350.5, "periodo_presupuesto": "semanal"})
    p = cliente.patch("/api/perfil", headers=h, json={"nombre": "  Ana López "}).json()
    assert (p["nombre"], p["presupuesto"], p["periodo_presupuesto"]) == ("Ana López", 350.5, "semanal")
    assert cliente.patch("/api/perfil", headers=h, json={"presupuesto": None}).json()["presupuesto"] is None


@pytest.mark.parametrize(
    "cambio", [{"presupuesto": -1}, {"periodo_presupuesto": "anual"}, {"nombre": " "}, {"nombre": None}]
)
def test_perfil_rechaza_datos_invalidos(cliente, sesion, cambio):
    assert cliente.patch("/api/perfil", headers=sesion(), json=cambio).status_code == 422


@pytest.mark.parametrize("tipo", ["alergias", "preferencias"])
def test_seleccion_reemplaza_y_valida(cliente, sesion, tipo):
    h, otro = sesion(), sesion("beto@example.com")
    ids = [o["id"] for o in cliente.get(f"/api/{tipo}").json()]
    ruta = f"/api/perfil/{tipo}"
    assert len(cliente.put(ruta, headers=h, json={"ids": [ids[0], ids[1], ids[1]]}).json()) == 2
    # Un id inexistente se rechaza y no borra lo que ya estaba guardado
    assert cliente.put(ruta, headers=h, json={"ids": [ids[2], 9999]}).status_code == 400
    guardadas = {o["id"] for o in cliente.get("/api/perfil", headers=h).json()[tipo]}
    assert guardadas == {ids[0], ids[1]}
    assert cliente.get("/api/perfil", headers=otro).json()[tipo] == []
    assert cliente.put(ruta, headers=h, json={"ids": []}).json() == []


@pytest.mark.parametrize("ruta", ["ingredientes", "recetas", "puntos-venta", "reportes-precio"])
def test_consultas_existentes_funcionan(cliente, ruta):
    r = cliente.get(f"/api/{ruta}")
    assert r.status_code == 200 and r.json() == []


def _insertar_recetas():
    import asyncio

    import asyncpg

    from tests.conftest import URL

    async def _():
        con = await asyncpg.connect(URL, ssl=False)
        await con.execute(
            """
            INSERT INTO ingredientes (id, nombre, precio_actual_estimado, gramos_por_unidad)
                VALUES (1, 'Arroz', 30, 1000), (2, 'Frijol', 40, 1000), (3, 'Sin precio', NULL, 1000),
                       (4, 'Huevo', 3.5, 50), (5, 'Sin peso', 10, NULL);
            INSERT INTO recetas_base (id, nombre, instrucciones, porciones)
                VALUES (1, 'Arroz con frijol', 'Cocer.', 2), (2, 'Incompleta', NULL, 1),
                       (3, 'Vacía', NULL, 1), (4, 'Huevos', NULL, 1), (5, 'Sin peso', NULL, 1);
            INSERT INTO receta_ingredientes VALUES (1, 1, 200), (1, 2, 100), (2, 1, 100), (2, 3, 50),
                       (4, 4, 100), (5, 5, 20);
            """
        )
        await con.close()

    asyncio.run(_())


def test_recetas_calculan_costo_y_avisan_si_falta_precio(cliente):
    _insertar_recetas()
    completa, incompleta, vacia, por_pieza, sin_peso = cliente.get("/api/recetas").json()
    assert (completa["costo_total_estimado"], completa["costo_por_porcion"]) == (10, 5)
    assert completa["costo_completo"] is True
    assert [i["nombre"] for i in completa["ingredientes"]] == ["Arroz", "Frijol"]
    assert incompleta["costo_completo"] is False and vacia["costo_completo"] is False
    assert por_pieza["costo_total_estimado"] == 7  # 100 g = 2 huevos de $3.50
    assert sin_peso["costo_completo"] is False
    detalle = cliente.get("/api/recetas/1").json()
    assert detalle["instrucciones"] == "Cocer." and len(detalle["ingredientes"]) == 2
    assert cliente.get("/api/recetas/99").status_code == 404
