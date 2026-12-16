from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession

from app.db import get_db
from app.schemas import RecetaResumen, RecetaDetalle

router = APIRouter(prefix="/recetas", tags=["Recetas"])


async def _cargar_receta(receta_id: int, db: AsyncSession) -> dict:
    res = await db.execute(
        text("SELECT * FROM public.recetas_base WHERE id = :id"),
        {"id": receta_id},
    )
    receta = res.mappings().first()
    if not receta:
        raise HTTPException(status_code=404, detail="Receta no encontrada")

    res2 = await db.execute(
        text(
            """
            SELECT ri.ingrediente_id,
                   i.nombre,
                   ri.cantidad_gramos,
                   i.precio_actual_estimado AS precio_unitario,
                   ROUND((ri.cantidad_gramos * COALESCE(i.precio_actual_estimado, 0) / 1000.0), 2) AS costo_estimado
            FROM public.receta_ingredientes ri
            JOIN public.ingredientes i ON i.id = ri.ingrediente_id
            WHERE ri.receta_id = :rid
            ORDER BY i.nombre
            """
        ),
        {"rid": receta_id},
    )
    ingredientes = [dict(r) for r in res2.mappings().all()]
    costo_total = round(sum(float(i["costo_estimado"] or 0) for i in ingredientes), 2)
    porciones = receta["porciones"] or 1
    costo_porcion = round(costo_total / porciones, 2)

    return {
        "id": receta["id"],
        "nombre": receta["nombre"],
        "instrucciones": receta["instrucciones"],
        "tiempo_preparacion_min": receta["tiempo_preparacion_min"],
        "porciones": porciones,
        "costo_total_estimado": costo_total,
        "costo_por_porcion": costo_porcion,
        "ingredientes": ingredientes,
    }


@router.get("", response_model=list[RecetaResumen])
async def listar_recetas(db: AsyncSession = Depends(get_db)):
    res = await db.execute(text("SELECT id FROM public.recetas_base ORDER BY id"))
    ids = [r[0] for r in res.all()]
    recetas = []
    for rid in ids:
        receta = await _cargar_receta(rid, db)
        receta.pop("instrucciones", None)
        recetas.append(RecetaResumen(**receta))
    return recetas


@router.get("/{receta_id}", response_model=RecetaDetalle)
async def obtener_receta(receta_id: int, db: AsyncSession = Depends(get_db)):
    receta = await _cargar_receta(receta_id, db)
    return RecetaDetalle(**receta)