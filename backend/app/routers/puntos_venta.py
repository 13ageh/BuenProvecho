from fastapi import APIRouter, Depends, Query
from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession

from app.db import get_db
from app.schemas import PuntoVenta

router = APIRouter(prefix="/puntos-venta", tags=["Puntos de venta"])


@router.get("", response_model=list[PuntoVenta])
async def listar_puntos_venta(
    tipo: str | None = Query(None),
    db: AsyncSession = Depends(get_db),
):
    query = "SELECT * FROM public.puntos_venta WHERE 1=1"
    params = {}
    if tipo:
        query += " AND tipo ILIKE :tipo"
        params["tipo"] = f"%{tipo}%"
    query += " ORDER BY id"

    result = await db.execute(text(query), params)
    return [PuntoVenta(**dict(r)) for r in result.mappings().all()]


@router.get("/cercanos", response_model=list[PuntoVenta])
async def puntos_cercanos(
    lat: float = Query(...),
    lon: float = Query(...),
    limite: int = Query(5, ge=1, le=20),
    db: AsyncSession = Depends(get_db),
):
    query = text(
        """
        SELECT id, nombre, tipo, latitud, longitud, precio_promedio_comida,
            (6371000 * acos(
                cos(radians(:lat)) * cos(radians(latitud)) *
                cos(radians(longitud) - radians(:lon)) +
                sin(radians(:lat)) * sin(radians(latitud))
            )) AS distancia_metros
        FROM public.puntos_venta
        WHERE latitud IS NOT NULL AND longitud IS NOT NULL
        ORDER BY distancia_metros ASC
        LIMIT :limite
        """
    )
    result = await db.execute(query, {"lat": lat, "lon": lon, "limite": limite})
    return [
        PuntoVenta(**{k: v for k, v in r.items() if k in PuntoVenta.model_fields})
        for r in result.mappings().all()
    ]