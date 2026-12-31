-- El precio de un ingrediente es por su unidad_base (kg, litro o pieza).
-- gramos_por_unidad dice cuánto pesa esa unidad, para calcular bien el costo.
-- Si queda en NULL, la API marca la receta como "costo incompleto".
BEGIN;

ALTER TABLE ingredientes
    ADD COLUMN gramos_por_unidad NUMERIC(8,2) CHECK (gramos_por_unidad > 0);

UPDATE ingredientes SET gramos_por_unidad = 1000 WHERE lower(trim(unidad_base)) = 'kg';

-- Pesos aproximados; ajústalos si usan otra presentación.
UPDATE ingredientes SET gramos_por_unidad = 1030
    WHERE nombre = 'Leche entera' AND lower(trim(unidad_base)) = 'litro';
UPDATE ingredientes SET gramos_por_unidad = 50
    WHERE nombre = 'Huevo' AND lower(trim(unidad_base)) = 'pieza';
UPDATE ingredientes SET gramos_por_unidad = 60
    WHERE nombre = 'Pan blanco' AND lower(trim(unidad_base)) = 'pieza';

COMMIT;
