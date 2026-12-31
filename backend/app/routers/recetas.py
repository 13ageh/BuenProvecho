from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession

from app.db import get_db
from app.schemas import RecetaDetalle, RecetaResumen

router = APIRouter(prefix="/recetas", tags=["Recetas"])


async def _cargar_recetas(db: AsyncSession, receta_id: int | None = None) -> list[dict]:
    """Carga todas las recetas, o solo una, siempre con dos consultas."""
    filtro_receta = "WHERE id = :rid" if receta_id is not None else ""
    filtro_ingredientes = "WHERE ri.receta_id = :rid" if receta_id is not None else ""
    params = {"rid": receta_id} if receta_id is not None else {}

    res = await db.execute(
        text(f"SELECT * FROM public.recetas_base {filtro_receta} ORDER BY id"), params
    )
    recetas = res.mappings().all()

    # El precio es por unidad_base (kg, litro o pieza), que pesa gramos_por_unidad.
    res = await db.execute(
        text(
            f"""
            SELECT ri.receta_id,
                   ri.ingrediente_id,
                   i.nombre,
                   COALESCE(ri.cantidad_gramos, 0) AS cantidad_gramos,
                   i.precio_actual_estimado AS precio_unitario,
                   ROUND(
                       ri.cantidad_gramos * i.precio_actual_estimado / i.gramos_por_unidad, 2
                   ) AS costo_estimado
            FROM public.receta_ingredientes ri
            JOIN public.ingredientes i ON i.id = ri.ingrediente_id
            {filtro_ingredientes}
            ORDER BY i.nombre
            """
        ),
        params,
    )
    por_receta: dict[int, list[dict]] = {}
    for fila in res.mappings():
        ingrediente = dict(fila)
        por_receta.setdefault(ingrediente.pop("receta_id"), []).append(ingrediente)

    resultado = []
    for receta in recetas:
        ingredientes = por_receta.get(receta["id"], [])
        costos = [i["costo_estimado"] for i in ingredientes]
        total = round(sum(float(c) for c in costos if c is not None), 2)
        porciones = receta["porciones"] or 1
        resultado.append(
            {
                "id": receta["id"],
                "nombre": receta["nombre"],
                "instrucciones": receta["instrucciones"],
                "tiempo_preparacion_min": receta["tiempo_preparacion_min"],
                "porciones": porciones,
                "costo_total_estimado": total,
                "costo_por_porcion": round(total / porciones, 2),
                "costo_completo": bool(costos) and None not in costos,
                "ingredientes": ingredientes,
            }
        )
    return resultado


@router.get("", response_model=list[RecetaResumen])
async def listar_recetas(db: AsyncSession = Depends(get_db)):
    return await _cargar_recetas(db)


@router.get("/{receta_id}", response_model=RecetaDetalle)
async def obtener_receta(receta_id: int, db: AsyncSession = Depends(get_db)):
    recetas = await _cargar_recetas(db, receta_id)
    if not recetas:
        raise HTTPException(status_code=404, detail="Receta no encontrada")
    return recetas[0]
