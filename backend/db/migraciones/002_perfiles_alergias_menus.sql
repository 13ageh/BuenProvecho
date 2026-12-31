-- Perfiles, alergias, preferencias y menús. Solo agrega: no borra ni cambia
-- datos existentes. Pruébala primero en una rama de desarrollo de Neon.
BEGIN;

CREATE TABLE perfiles (
    usuario_id          INTEGER PRIMARY KEY REFERENCES usuarios(id) ON DELETE CASCADE,
    avatar              VARCHAR(255),
    presupuesto         NUMERIC(10,2) CHECK (presupuesto >= 0),
    periodo_presupuesto VARCHAR(10)
        CHECK (periodo_presupuesto IN ('diario', 'semanal', 'mensual'))
);

CREATE TABLE alergias (
    id     SERIAL PRIMARY KEY,
    nombre VARCHAR(80) NOT NULL UNIQUE
);

CREATE TABLE preferencias_alimenticias (
    id     SERIAL PRIMARY KEY,
    nombre VARCHAR(80) NOT NULL UNIQUE
);

CREATE TABLE usuario_alergias (
    usuario_id INTEGER NOT NULL REFERENCES usuarios(id) ON DELETE CASCADE,
    alergia_id INTEGER NOT NULL REFERENCES alergias(id) ON DELETE RESTRICT,
    PRIMARY KEY (usuario_id, alergia_id)
);

CREATE TABLE usuario_preferencias (
    usuario_id     INTEGER NOT NULL REFERENCES usuarios(id) ON DELETE CASCADE,
    preferencia_id INTEGER NOT NULL REFERENCES preferencias_alimenticias(id) ON DELETE RESTRICT,
    PRIMARY KEY (usuario_id, preferencia_id)
);

-- FALSE = nadie ha revisado qué alérgenos tiene. El generador de menús no debe
-- tratar un ingrediente sin revisar como si fuera seguro.
ALTER TABLE ingredientes
    ADD COLUMN alergenos_revisados BOOLEAN NOT NULL DEFAULT FALSE;

CREATE TABLE ingrediente_alergias (
    ingrediente_id INTEGER NOT NULL REFERENCES ingredientes(id) ON DELETE CASCADE,
    alergia_id     INTEGER NOT NULL REFERENCES alergias(id) ON DELETE RESTRICT,
    PRIMARY KEY (ingrediente_id, alergia_id)
);

CREATE TABLE receta_preferencias (
    receta_id      INTEGER NOT NULL REFERENCES recetas_base(id) ON DELETE CASCADE,
    preferencia_id INTEGER NOT NULL REFERENCES preferencias_alimenticias(id) ON DELETE RESTRICT,
    PRIMARY KEY (receta_id, preferencia_id)
);

CREATE TABLE menus (
    id           SERIAL PRIMARY KEY,
    usuario_id   INTEGER NOT NULL REFERENCES usuarios(id) ON DELETE CASCADE,
    fecha_inicio DATE NOT NULL,
    costo_total  NUMERIC(10,2) NOT NULL CHECK (costo_total >= 0),
    aptitud      DOUBLE PRECISION,
    creado_en    TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE menu_recetas (
    menu_id   INTEGER NOT NULL REFERENCES menus(id) ON DELETE CASCADE,
    dia       SMALLINT NOT NULL CHECK (dia BETWEEN 1 AND 7),
    comida    VARCHAR(10) NOT NULL CHECK (comida IN ('desayuno', 'comida', 'cena')),
    receta_id INTEGER NOT NULL REFERENCES recetas_base(id) ON DELETE RESTRICT,
    PRIMARY KEY (menu_id, dia, comida)
);

CREATE INDEX idx_reportes_ingrediente_fecha ON reportes_precio (ingrediente_id, fecha_reporte DESC);
CREATE INDEX idx_menus_usuario ON menus (usuario_id, creado_en DESC);

INSERT INTO alergias (nombre) VALUES
    ('Cacahuate'), ('Crustáceos'), ('Frutos secos'), ('Gluten'), ('Huevo'),
    ('Lácteos'), ('Moluscos'), ('Pescado'), ('Sésamo'), ('Soya');

INSERT INTO preferencias_alimenticias (nombre) VALUES
    ('Alta en proteína'), ('Baja en carbohidratos'), ('Vegana'), ('Vegetariana');

COMMIT;
