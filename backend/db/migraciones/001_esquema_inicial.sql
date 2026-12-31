-- Esquema que ya existe en Neon (diciembre de 2026).
-- Solo se ejecuta al crear una base NUEVA; en la base actual no hace falta.
BEGIN;

CREATE TABLE usuarios (
    id             SERIAL PRIMARY KEY,
    nombre         VARCHAR(100) NOT NULL,
    email          VARCHAR(150) NOT NULL UNIQUE,
    password_hash  VARCHAR(255) NOT NULL,
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE ingredientes (
    id                      SERIAL PRIMARY KEY,
    nombre                  VARCHAR(100) NOT NULL,
    categoria               VARCHAR(50),
    unidad_base             VARCHAR(50),
    calorias_por_100g       NUMERIC(6,2),
    proteina_por_100g       NUMERIC(6,2),
    carbohidratos_por_100g  NUMERIC(6,2),
    grasas_por_100g         NUMERIC(6,2),
    es_temporada            BOOLEAN DEFAULT FALSE,
    precio_actual_estimado  NUMERIC(10,2)
);

CREATE TABLE puntos_venta (
    id                      SERIAL PRIMARY KEY,
    nombre                  VARCHAR(150) NOT NULL,
    tipo                    VARCHAR(50),
    latitud                 NUMERIC(10,8),
    longitud                NUMERIC(11,8),
    precio_promedio_comida  NUMERIC(10,2)
);

CREATE TABLE recetas_base (
    id                      SERIAL PRIMARY KEY,
    nombre                  VARCHAR(150) NOT NULL,
    instrucciones           TEXT,
    tiempo_preparacion_min  INTEGER,
    porciones               INTEGER DEFAULT 1
);

CREATE TABLE receta_ingredientes (
    receta_id       INTEGER NOT NULL REFERENCES recetas_base(id) ON DELETE CASCADE,
    ingrediente_id  INTEGER NOT NULL REFERENCES ingredientes(id) ON DELETE CASCADE,
    cantidad_gramos NUMERIC(10,2),
    PRIMARY KEY (receta_id, ingrediente_id)
);

CREATE TABLE reportes_precio (
    id             SERIAL PRIMARY KEY,
    ingrediente_id INTEGER REFERENCES ingredientes(id) ON DELETE CASCADE,
    usuario_id     INTEGER REFERENCES usuarios(id) ON DELETE CASCADE,
    precio         NUMERIC(8,2),
    lugar          VARCHAR(100),
    fecha_reporte  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

COMMIT;
