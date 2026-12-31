# Arquitectura

Línea continua: existe en el código. Línea punteada: pendiente.

```mermaid
flowchart LR
    A[App Flutter] -->|REST + JWT| B[API FastAPI]
    A -.->|WebSocket: precios| B
    B -->|SQL sobre TLS| C[(PostgreSQL en Neon)]
    B -.-> D[Algoritmo genético: menús]
```

## Estado

| Componente | Estado |
|---|---|
| Base de datos en la nube | Listo |
| Perfil, alergias y preferencias en la API | Listo |
| Login, registro y perfil conectados en la app | Listo |
| API desplegada en la nube con HTTPS | Pendiente |
| Precios en tiempo real por WebSocket | Pendiente |
| Generador de menús con algoritmo genético | Pendiente |

## Decisiones

- **Un solo backend (FastAPI).** Se retiró el de Node y MySQL porque duplicaba usuarios y recetas en otra base. Su código sigue en el historial de Git.
- **PostgreSQL.** Los datos tienen relaciones claras y necesitan integridad referencial.
- **Alérgenos sin revisar no son seguros.** `alergenos_revisados` distingue "no tiene" de "nadie lo ha comprobado".
