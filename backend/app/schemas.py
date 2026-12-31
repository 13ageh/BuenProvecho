from decimal import Decimal
from typing import Literal

from pydantic import BaseModel, EmailStr, Field, field_validator


# ---------- USUARIOS ----------
class RegisterRequest(BaseModel):
    nombre: str = Field(..., min_length=1, max_length=100)
    email: EmailStr
    password: str = Field(..., min_length=8)

    @field_validator("password")
    @classmethod
    def validar_password(cls, v: str) -> str:
        if len(v.encode("utf-8")) > 72:
            raise ValueError("La contraseña es demasiado larga.")
        return v


class LoginRequest(BaseModel):
    email: EmailStr
    password: str


class UsuarioPublico(BaseModel):
    id: int
    nombre: str
    email: EmailStr


class RegisterResponse(BaseModel):
    mensaje: str
    usuario: UsuarioPublico


class LoginResponse(BaseModel):
    mensaje: str
    token: str
    usuario: UsuarioPublico


# ---------- INGREDIENTES ----------
class Ingrediente(BaseModel):
    id: int
    nombre: str
    categoria: str | None = None
    unidad_base: str | None = None
    calorias_por_100g: float | None = None
    proteina_por_100g: float | None = None
    carbohidratos_por_100g: float | None = None
    grasas_por_100g: float | None = None
    es_temporada: bool = False
    precio_actual_estimado: float | None = None


# ---------- PUNTOS DE VENTA ----------
class PuntoVenta(BaseModel):
    id: int
    nombre: str
    tipo: str | None = None
    latitud: float | None = None
    longitud: float | None = None
    precio_promedio_comida: float | None = None


# ---------- RECETAS ----------
class IngredienteEnReceta(BaseModel):
    ingrediente_id: int
    nombre: str
    cantidad_gramos: float
    precio_unitario: float | None = None
    costo_estimado: float | None = None


class RecetaResumen(BaseModel):
    id: int
    nombre: str
    tiempo_preparacion_min: int | None = None
    porciones: int | None = None
    costo_total_estimado: float
    costo_por_porcion: float
    # False si falta algún precio, cantidad o peso por unidad: el costo real es mayor o desconocido
    costo_completo: bool
    ingredientes: list[IngredienteEnReceta]


class RecetaDetalle(RecetaResumen):
    instrucciones: str | None = None


# ---------- REPORTES DE PRECIO ----------
class ReportePrecioCreate(BaseModel):
    ingrediente_id: int
    precio: float = Field(..., gt=0)
    lugar: str = Field(..., min_length=1, max_length=100)


class ReportePrecioOut(BaseModel):
    id: int
    ingrediente_id: int
    usuario_id: int
    precio: float
    lugar: str
    fecha_reporte: str | None = None


# ---------- PERFIL ----------
class OpcionCatalogo(BaseModel):
    id: int
    nombre: str


class Perfil(UsuarioPublico):
    avatar: str | None = None
    presupuesto: float | None = None
    periodo_presupuesto: Literal["diario", "semanal", "mensual"] | None = None
    alergias: list[OpcionCatalogo]
    preferencias: list[OpcionCatalogo]


class PerfilUpdate(BaseModel):
    nombre: str | None = Field(None, max_length=100)
    avatar: str | None = Field(None, max_length=255)
    presupuesto: Decimal | None = Field(None, ge=0, max_digits=10, decimal_places=2)
    periodo_presupuesto: Literal["diario", "semanal", "mensual"] | None = None

    @field_validator("nombre")
    @classmethod
    def validar_nombre(cls, v: str | None) -> str:
        if v is None or len(v.strip()) < 2:
            raise ValueError("El nombre debe tener al menos 2 caracteres.")
        return v.strip()


class SeleccionIds(BaseModel):
    ids: list[int] = Field(..., max_length=100)

    @field_validator("ids")
    @classmethod
    def sin_repetidos(cls, v: list[int]) -> list[int]:
        return list(dict.fromkeys(v))
