# Base de datos

```mermaid
erDiagram
    usuarios ||--o| perfiles : tiene
    usuarios ||--o{ usuario_alergias : declara
    alergias ||--o{ usuario_alergias : ""
    usuarios ||--o{ usuario_preferencias : elige
    preferencias_alimenticias ||--o{ usuario_preferencias : ""
    usuarios |o--o{ reportes_precio : reporta
    ingredientes |o--o{ reportes_precio : ""
    ingredientes ||--o{ ingrediente_alergias : contiene
    alergias ||--o{ ingrediente_alergias : ""
    recetas_base ||--o{ receta_ingredientes : usa
    ingredientes ||--o{ receta_ingredientes : ""
    recetas_base ||--o{ receta_preferencias : cumple
    preferencias_alimenticias ||--o{ receta_preferencias : ""
    usuarios ||--o{ menus : genera
    menus ||--o{ menu_recetas : incluye
    recetas_base ||--o{ menu_recetas : ""

    usuarios {
        int id PK
        varchar nombre
        varchar email UK
        varchar password_hash
        timestamp fecha_registro
    }
    perfiles {
        int usuario_id PK, FK
        varchar avatar
        numeric presupuesto
        varchar periodo_presupuesto
    }
    ingredientes {
        int id PK
        varchar nombre
        varchar categoria
        varchar unidad_base
        numeric calorias_por_100g
        numeric proteina_por_100g
        numeric carbohidratos_por_100g
        numeric grasas_por_100g
        boolean es_temporada
        numeric precio_actual_estimado
        numeric gramos_por_unidad
        boolean alergenos_revisados
    }
    recetas_base {
        int id PK
        varchar nombre
        text instrucciones
        int tiempo_preparacion_min
        int porciones
    }
    receta_ingredientes {
        int receta_id PK, FK
        int ingrediente_id PK, FK
        numeric cantidad_gramos
    }
    reportes_precio {
        int id PK
        int ingrediente_id FK
        int usuario_id FK
        numeric precio
        varchar lugar
        timestamp fecha_reporte
    }
    puntos_venta {
        int id PK
        varchar nombre
        varchar tipo
        numeric latitud
        numeric longitud
        numeric precio_promedio_comida
    }
    alergias {
        int id PK
        varchar nombre UK
    }
    preferencias_alimenticias {
        int id PK
        varchar nombre UK
    }
    menus {
        int id PK
        int usuario_id FK
        date fecha_inicio
        numeric costo_total
        float aptitud
        timestamptz creado_en
    }
    menu_recetas {
        int menu_id PK, FK
        smallint dia PK
        varchar comida PK
        int receta_id FK
    }
```

`puntos_venta` todavía no se relaciona con los reportes: el lugar se guarda como texto.
