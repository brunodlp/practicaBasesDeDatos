--Escribí la sentencia SQL para modificar la tabla RESERVA y agregarle una restricción
-- que garantice que la fecha_fin_estimada sea siempre mayor o igual a la fecha_inicio.

ALTER TABLE reserva ADD CONSTRAINT ck_fecha
CHECK (
    fecha_fin_estimada >= fecha_inicio
    );