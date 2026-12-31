import os

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.routers import usuarios, ingredientes, perfil, puntos_venta, recetas, reportes

app = FastAPI(
    title="BuenProvecho API",
    description="Backend para la plataforma de ahorro de comidas para estudiantes.",
    version="1.0.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=[o.strip() for o in os.getenv("CORS_ORIGINS", "").split(",") if o.strip()],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(usuarios.router, prefix="/api")
app.include_router(perfil.router, prefix="/api")
app.include_router(ingredientes.router, prefix="/api")
app.include_router(puntos_venta.router, prefix="/api")
app.include_router(recetas.router, prefix="/api")
app.include_router(reportes.router, prefix="/api")


@app.get("/", tags=["Root"])
async def root():
    return {"mensaje": "BuenProvecho API funcionando 🚀"}
