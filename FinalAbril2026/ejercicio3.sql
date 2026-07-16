--a) Para las vistas que se indican sobre el esquema dado, se requiere en cada caso completar adecuadamente
--   los espacios con .... en la implementación provista en PostgreSQL (sin modificarla):
--   vista1, que contenga los datos de los usuarios que tienen más de 3 préstamos activos sin fecha de devolución establecida.

CREATE VIEW vista1 AS
SELECT *
FROM usuario u
WHERE EXISTS(
    SELECT nro_usuario
    FROM prestamo p
    WHERE situacion = 'A'
    AND p.nro_usuario = u.nro_usuario
    AND fecha_devolucion IS NULL
    GROUP BY nro_usuario
    HAVING count(*) > 3
);

--vista2, que contenga todos los números de usuario junto con el total de préstamos que tienen activos y la última fecha de retiro de un ejemplar.
CREATE VIEW vista2 AS
SELECT u.nro_usuario, count(p.nro_ejemplar) AS prestamos_activos, MAX(p.fecha_retiro) AS ultima_fecha_retiro
FROM usuario u
LEFT JOIN prestamo p ON u.nro_usuario = p.nro_usuario AND p.situacion = 'A'
GROUP BY u.nro_usuario;