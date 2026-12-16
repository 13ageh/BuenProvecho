from fastapi import APIRouter, Depends, Query
from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession

from app.db import get_db
from app.auth import get_current_user
from app.schemas import ReportePrecioCreate, ReportePrecioOut

router = APIRouter(prefix="/reportes-precio", tags=["Reportes de precio"])


@router.get("", response_model=list[ReportePrecioOut])
async def listar_reportes(
    ingrediente_id: int | None = Query(None),
    db: AsyncSession = Depends(get_db),
):
    query = "SELECT * FROM public.reportes_precio WHERE 1=1"
    params = {}
    if ingrediente_id:
        query += " AND ingrediente_id = :iid"
        params["iid"] = ingrediente_id
    query += " ORDER BY fecha_reporte DESC"

    res = await db.execute(text(query), params)
    return [
        ReportePrecioOut(**{
            **dict(r),
            "fecha_reporte": r["fecha_reporte"].isoformat() if r["fecha_reporte"] else None,
        })
        for r in res.mappings().all()
    ]


@router.post("", response_model=ReportePrecioOut, status_code=201)
async def crear_reporte(
    payload: ReportePrecioCreate,
    db: AsyncSession = Depends(get_db),
    user=Depends(get_current_user),
):
    res = await db.execute(
        text(
            """
            INSERT INTO public.reportes_precio (ingrediente_id, usuario_id, precio, lugar)
            VALUES (:iid, :uid, :precio, :lugar)
            RETURNING *
            """
        ),
        {
            "iid": payload.ingrediente_id,
            "uid": user["id"],
            "precio": payload.precio,
            "lugar": payload.lugar,
        },
    )
    await db.commit()
    row = res.mappings().first()
    return ReportePrecioOut(**{
        **dict(row),
        "fecha_reporte": row["fecha_reporte"].isoformat() if row["fecha_reporte"] else None,
    })