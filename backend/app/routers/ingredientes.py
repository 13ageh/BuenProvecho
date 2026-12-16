from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession

from app.db import get_db
from app.schemas import Ingrediente

router = APIRouter(prefix="/ingredientes", tags=["Ingredientes"])


@router.get("", response_model=list[Ingrediente])
async def listar_ingredientes(
    categoria: str | None = Query(None),
    solo_temporada: bool | None = Query(None),
    db: AsyncSession = Depends(get_db),
):
    query = "SELECT * FROM public.ingredientes WHERE 1=1"
    params = {}
    if categoria:
        query += " AND categoria ILIKE :categoria"
        params["categoria"] = f"%{categoria}%"
    if solo_temporada is not None:
        query += " AND es_temporada = :temporada"
        params["temporada"] = solo_temporada
    query += " ORDER BY id"

    result = await db.execute(text(query), params)
    return [Ingrediente(**dict(r)) for r in result.mappings().all()]


@router.get("/{ingrediente_id}", response_model=Ingrediente)
async def obtener_ingrediente(ingrediente_id: int, db: AsyncSession = Depends(get_db)):
    result = await db.execute(
        text("SELECT * FROM public.ingredientes WHERE id = :id"),
        {"id": ingrediente_id},
    )
    row = result.mappings().first()
    if not row:
        raise HTTPException(status_code=404, detail="Ingrediente no encontrado")
    return Ingrediente(**dict(row))