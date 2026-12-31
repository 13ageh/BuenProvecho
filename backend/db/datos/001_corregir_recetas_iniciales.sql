-- Corrige las 5 recetas iniciales, que se cargaron con id de ingredientes
-- equivocados. Usa nombres, no id. Si algo no coincide, no cambia nada.
BEGIN;

-- Densidad aproximada del aceite vegetal: 920 g por litro
UPDATE ingredientes SET gramos_por_unidad = 920
    WHERE nombre = 'Aceite vegetal' AND lower(trim(unidad_base)) = 'litro';

CREATE TEMP TABLE correccion (receta TEXT, ingrediente TEXT, gramos NUMERIC) ON COMMIT DROP;
INSERT INTO correccion VALUES
    ('Sopa de pasta con verduras', 'Pasta (sopa)',   80),
    ('Sopa de pasta con verduras', 'Jitomate',       50),
    ('Sopa de pasta con verduras', 'Zanahoria',      40),
    ('Sopa de pasta con verduras', 'Cebolla',        30),
    ('Sopa de pasta con verduras', 'Aceite vegetal',  5),
    ('Frijoles charros rápidos',   'Frijol negro',  100),
    ('Frijoles charros rápidos',   'Jitomate',       40),
    ('Frijoles charros rápidos',   'Cebolla',        30),
    ('Frijoles charros rápidos',   'Aceite vegetal',  5),
    ('Tortas de huevo con nopal',  'Huevo',         100),
    ('Tortas de huevo con nopal',  'Nopal',          50),
    ('Tortas de huevo con nopal',  'Cebolla',        20),
    ('Tortas de huevo con nopal',  'Pan blanco',     60),
    ('Tortas de huevo con nopal',  'Aceite vegetal',  5),
    ('Arroz con plátano y leche',  'Arroz blanco',   80),
    ('Arroz con plátano y leche',  'Leche entera',  200),
    ('Arroz con plátano y leche',  'Plátano',        50),
    ('Lentejas con papa',          'Lenteja',       100),
    ('Lentejas con papa',          'Papa',           80),
    ('Lentejas con papa',          'Cebolla',        40),
    ('Lentejas con papa',          'Aceite vegetal',  5);

DELETE FROM receta_ingredientes
WHERE receta_id IN (SELECT id FROM recetas_base WHERE nombre IN (SELECT receta FROM correccion));

INSERT INTO receta_ingredientes (receta_id, ingrediente_id, cantidad_gramos)
SELECT r.id, i.id, c.gramos
FROM correccion c
JOIN recetas_base r ON r.nombre = c.receta
JOIN ingredientes i ON i.nombre = c.ingrediente;

DO $$
DECLARE
    total INTEGER;
BEGIN
    SELECT count(*) INTO total
    FROM receta_ingredientes ri JOIN recetas_base r ON r.id = ri.receta_id
    WHERE r.nombre IN (SELECT receta FROM correccion);
    IF total <> 21 THEN
        RAISE EXCEPTION 'Se esperaban 21 ingredientes y se encontraron %. No se guardó nada.', total;
    END IF;
END $$;

COMMIT;
