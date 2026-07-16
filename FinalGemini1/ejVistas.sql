--Vista 1 (La barrera de contención): Mostrar solo reservas activas y bloquear por base de datos
-- que alguien intente insertar una reserva con estado 'F' a través de esa vista.

CREATE VIEW v1 AS
SELECT * FROM reserva r
WHERE r.estado = 'A'
WITH CHECK OPTION;

--Vista 2 (El contador exigente): Mostrar TODOS los locatarios y contar cuántos autos distintos
-- alquilaron en su vida (con trampa de que si no alquilaron ninguno, debe mostrar 0).

CREATE VIEW v2 AS
SELECT l.nombre, l.id_locatario, count(DISTINCT r.id_rodado) AS cant_autos
FROM locatario l
LEFT JOIN reserva r ON l.id_locatario = r.id_locatario
GROUP BY l.nombre, l.id_locatario;
