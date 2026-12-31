import logging

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import text
from sqlalchemy.exc import IntegrityError
from sqlalchemy.ext.asyncio import AsyncSession

from app.db import get_db
from app.schemas import (
    RegisterRequest, RegisterResponse, UsuarioPublico,
    LoginRequest, LoginResponse,
)
from app.auth import hash_password, verify_password, create_access_token

logger = logging.getLogger(__name__)
router = APIRouter(prefix="/auth", tags=["Autenticación"])


@router.post("/register", response_model=RegisterResponse, status_code=status.HTTP_201_CREATED)
async def register(payload: RegisterRequest, db: AsyncSession = Depends(get_db)):
    password_hash = hash_password(payload.password)
    try:
        result = await db.execute(
            text(
                "INSERT INTO public.usuarios (nombre, email, password_hash) "
                "VALUES (:nombre, :email, :password_hash) RETURNING id, nombre, email"
            ),
            {
                "nombre": payload.nombre,
                "email": payload.email.lower(),
                "password_hash": password_hash,
            },
        )
        await db.commit()
        row = result.mappings().first()
        return RegisterResponse(
            mensaje="¡Cuenta creada correctamente!",
            usuario=UsuarioPublico(**dict(row)),
        )
    except IntegrityError:
        await db.rollback()
        raise HTTPException(status_code=409, detail="Ya existe una cuenta con ese correo.")
    except Exception:
        await db.rollback()
        logger.exception("Error al registrar usuario")
        raise HTTPException(status_code=500, detail="No se pudo crear la cuenta.")


@router.post("/login", response_model=LoginResponse)
async def login(payload: LoginRequest, db: AsyncSession = Depends(get_db)):
    try:
        result = await db.execute(
            text("SELECT id, nombre, email, password_hash FROM public.usuarios WHERE email = :email LIMIT 1"),
            {"email": payload.email.lower()},
        )
        row = result.mappings().first()

        if row is None or not verify_password(payload.password, row["password_hash"]):
            raise HTTPException(status_code=401, detail="Correo o contraseña incorrectos.")

        token = create_access_token(row["id"], row["email"])
        return LoginResponse(
            mensaje="Inicio de sesión correcto.",
            token=token,
            usuario=UsuarioPublico(id=row["id"], nombre=row["nombre"], email=row["email"]),
        )
    except HTTPException:
        raise
    except Exception:
        logger.exception("Error al iniciar sesión")
        raise HTTPException(status_code=500, detail="No se pudo iniciar sesión.")
