-- A) Considere que deben definirse las siguientes restricciones sobre el esquema dado, incluya su implementación
-- completa según el estándar SQL con el recurso declarativo más restrictivo posible y justifique:
--
--1) Los usuarios no pertenecientes a la UNICEN que posean categoría estudiante pueden retirar
-- sólo hasta 10 ejemplares de libros en el mismo mes calendario.

CREATE ASSERTION as_limite_retiros CHECK (
       NOT EXISTS (
        SELECT 1 FROM prestamo p
        JOIN usuario u ON p.nro_usuario = u.nro_usuario
        WHERE u.institucion <> 'UNICEN' AND u.categoria = 'E'
        GROUP BY p.nro_usuario, extract(MONTH FROM p.fecha_retiro), extract(YEAR FROM p.fecha_retiro)
        HAVING count(*) > 10
       )
);
