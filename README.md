# BuenProvecho

Aplicación para que estudiantes planeen comidas económicas según su presupuesto, preferencias y alergias. Proyecto modular de CUCEI, Universidad de Guadalajara.

## Estructura

| Carpeta | Contenido |
|---|---|
| `app/` | Aplicación móvil en Flutter |
| `backend/` | API en FastAPI |
| `backend/db/migraciones/` | Scripts SQL de PostgreSQL, en orden |
| `backend/db/datos/` | Correcciones y carga de datos; se ejecutan después de las migraciones |
| `docs/` | [Arquitectura](docs/arquitectura.md) y [base de datos](docs/base-de-datos.md) |

## Backend

Requiere Python 3.11 o posterior.

```bash
cd backend
python -m venv venv
venv\Scripts\activate            # Linux/macOS: source venv/bin/activate
pip install -r requirements.txt
copy .env.example .env           # Linux/macOS: cp .env.example .env
uvicorn app.main:app --reload --port 8001
```

Completa `.env` antes de iniciar. La documentación de la API queda en `http://127.0.0.1:8001/docs`.

### Migraciones

- **Base actual de Neon:** ejecuta `002` y después `003`, una sola vez cada uno, primero en una rama de desarrollo de Neon.
- **Base nueva:** ejecuta todos los scripts, en orden.

### Pruebas

Necesitan un PostgreSQL **local** con una base vacía llamada `buenprovecho_test`. Las pruebas borran su contenido, por lo que rechazan cualquier base que no sea local.

```bash
pip install -r requirements-dev.txt
pytest
```

Usan `postgresql://postgres:postgres@localhost:5432/buenprovecho_test`; se puede cambiar con `TEST_DATABASE_URL`.

## App

```bash
cd app
flutter pub get
flutter run
```

Para probarla en web usa `flutter run -d chrome --web-port 3000`, el puerto permitido en `.env.example`.

En el emulador de Android y en web, la app busca la API en el puerto 8001 de tu computadora. Para usar otra dirección:

```bash
flutter run --dart-define=API_URL=https://tu-servidor/api
```

Pruebas de la app: `flutter test`.
