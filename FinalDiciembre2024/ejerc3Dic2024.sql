--1. Para cada libro en stock (tabla Volumen) si el id de venta es distinto de nulo el precio vendido
--   tambien debe ser distinto de nulo

--Es restriccion de tipo Tupla con ALTER TABLE debido a que solo se utiliza una sola tabla
ALTER TABLE volumen ADD CONSTRAINT con_stock
CHECK (
    id_venta IS NULL OR precio_vendido IS NOT NULL
);

--2. Controlar que no haya mas de 10 volumenes nuevos (condicion del libro = 1) para cada libro en stock
--  (registros en la tabla Volumen)

--Restriccion de tipo Tabla
CREATE ASSERTION as_volumenes_nuevos CHECK (
    NOT EXISTS(
        SELECT 1 FROM volumen
        WHERE cod_condicion = 1
        GROUP BY ISBN
        HAVING COUNT(*) > 10
    )
);

