import os
from sqlalchemy.ext.asyncio import create_async_engine, AsyncSession, async_sessionmaker
from dotenv import load_dotenv

load_dotenv()

raw_url = os.getenv("DATABASE_URL")
if not raw_url:
    raise ValueError("Falta DATABASE_URL en el archivo .env")

# Convertir la URL al formato de SQLAlchemy asyncpg
url = raw_url.replace("postgresql://", "postgresql+asyncpg://", 1)

# Eliminar parámetros que asyncpg no soporta (channel_binding, sslmode)
# y quedarnos solo con los parámetros válidos para asyncpg
if "?" in url:
    base_url, params = url.split("?", 1)
    param_list = params.split("&")
    filtered_params = [
        p for p in param_list 
        if not p.startswith("channel_binding=") and not p.startswith("sslmode=")
    ]
    url = base_url + ("?" + "&".join(filtered_params) if filtered_params else "")

# Configurar SSL directamente como argumento de conexión (asyncpg usa 'ssl')
engine = create_async_engine(
    url,
    echo=False,
    pool_pre_ping=True,
    # SSL obligatorio, salvo que se desactive a propósito (pruebas locales)
    connect_args={"ssl": os.getenv("DB_SSL", "require")},
)

SessionLocal = async_sessionmaker(engine, class_=AsyncSession, expire_on_commit=False)


async def get_db():
    async with SessionLocal() as session:
        yield session
