from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession

from app.auth import get_current_user
from app.db import get_db
from app.schemas import OpcionCatalogo, Perfil, PerfilUpdate, SeleccionIds

router = APIRouter(tags=["Perfil"])

# Nombres de tabla fijos: nunca se arman con datos del usuario.
ALERGIAS = ("alergias", "usuario_alergias", "alergia_id")
PREFERENCIAS = ("preferencias_alimenticias", "usuario_preferencias", "preferencia_id")


async def _catalogo(db: AsyncSession, config) -> list[OpcionCatalogo]:
    res = await db.execute(text(f"SELECT id, nombre FROM public.{config[0]} ORDER BY nombre"))
    return [OpcionCatalogo(**r) for r in res.mappings()]


async def _seleccion(db: AsyncSession, config, usuario_id: int) -> list[OpcionCatalogo]:
    catalogo, relacion, columna = config
    res = await db.execute(
        text(
            f"SELECT c.id, c.nombre FROM public.{relacion} r "
            f"JOIN public.{catalogo} c ON c.id = r.{columna} "
            "WHERE r.usuario_id = :uid ORDER BY c.nombre"
        ),
        {"uid": usuario_id},
    )
    return [OpcionCatalogo(**r) for r in res.mappings()]


async def _bloquear_usuario(db: AsyncSession, usuario_id: int) -> None:
    """Comprueba que exista y evita que dos guardados simultáneos se mezclen."""
    res = await db.execute(
        text("SELECT id FROM public.usuarios WHERE id = :uid FOR UPDATE"), {"uid": usuario_id}
    )
    if res.first() is None:
        raise HTTPException(status_code=404, detail="Usuario no encontrado")


async def _reemplazar(db: AsyncSession, config, usuario_id: int, ids: list[int]):
    catalogo, relacion, columna = config
    await _bloquear_usuario(db, usuario_id)
    validos = {o.id for o in await _catalogo(db, config)}
    if not set(ids) <= validos:
        raise HTTPException(status_code=400, detail="Una o más opciones no existen en el catálogo.")
    await db.execute(
        text(f"DELETE FROM public.{relacion} WHERE usuario_id = :uid"), {"uid": usuario_id}
    )
    if ids:
        await db.execute(
            text(f"INSERT INTO public.{relacion} (usuario_id, {columna}) VALUES (:uid, :oid)"),
            [{"uid": usuario_id, "oid": i} for i in ids],
        )
    await db.commit()
    return await _seleccion(db, config, usuario_id)


async def _cargar_perfil(db: AsyncSession, usuario_id: int) -> Perfil:
    res = await db.execute(
        text(
            "SELECT u.id, u.nombre, u.email, p.avatar, p.presupuesto, p.periodo_presupuesto "
            "FROM public.usuarios u LEFT JOIN public.perfiles p ON p.usuario_id = u.id "
            "WHERE u.id = :uid"
        ),
        {"uid": usuario_id},
    )
    row = res.mappings().first()
    if row is None:
        raise HTTPException(status_code=404, detail="Usuario no encontrado")
    return Perfil(
        **row,
        alergias=await _seleccion(db, ALERGIAS, usuario_id),
        preferencias=await _seleccion(db, PREFERENCIAS, usuario_id),
    )


@router.get("/alergias", response_model=list[OpcionCatalogo])
async def catalogo_alergias(db: AsyncSession = Depends(get_db)):
    return await _catalogo(db, ALERGIAS)


@router.get("/preferencias", response_model=list[OpcionCatalogo])
async def catalogo_preferencias(db: AsyncSession = Depends(get_db)):
    return await _catalogo(db, PREFERENCIAS)


@router.get("/perfil", response_model=Perfil)
async def obtener_perfil(db: AsyncSession = Depends(get_db), user=Depends(get_current_user)):
    return await _cargar_perfil(db, user["id"])


@router.patch("/perfil", response_model=Perfil)
async def actualizar_perfil(
    payload: PerfilUpdate,
    db: AsyncSession = Depends(get_db),
    user=Depends(get_current_user),
):
    """Cambia solo los campos enviados; un valor null borra ese dato."""
    cambios = payload.model_dump(exclude_unset=True)
    uid = user["id"]
    await _bloquear_usuario(db, uid)
    if "nombre" in cambios:
        await db.execute(
            text("UPDATE public.usuarios SET nombre = :nombre WHERE id = :uid"),
            {"nombre": cambios.pop("nombre"), "uid": uid},
        )
    if cambios:
        # Las claves salen de PerfilUpdate, no del cuerpo de la petición.
        columnas = ", ".join(cambios)
        valores = ", ".join(f":{c}" for c in cambios)
        asignar = ", ".join(f"{c} = EXCLUDED.{c}" for c in cambios)
        await db.execute(
            text(
                f"INSERT INTO public.perfiles (usuario_id, {columnas}) VALUES (:uid, {valores}) "
                f"ON CONFLICT (usuario_id) DO UPDATE SET {asignar}"
            ),
            {**cambios, "uid": uid},
        )
    await db.commit()
    return await _cargar_perfil(db, uid)


@router.put("/perfil/alergias", response_model=list[OpcionCatalogo])
async def guardar_alergias(
    payload: SeleccionIds, db: AsyncSession = Depends(get_db), user=Depends(get_current_user)
):
    return await _reemplazar(db, ALERGIAS, user["id"], payload.ids)


@router.put("/perfil/preferencias", response_model=list[OpcionCatalogo])
async def guardar_preferencias(
    payload: SeleccionIds, db: AsyncSession = Depends(get_db), user=Depends(get_current_user)
):
    return await _reemplazar(db, PREFERENCIAS, user["id"], payload.ids)
