--1
INSERT INTO ventas_diarias (fecha, monto_total_vendido, cantidad_libros)
SELECT v.fecha_venta, SUM(vol.precio_vendido), count(vol.ISBN)
FROM venta v
JOIN volumen vol ON (v.id_venta = vol.id_venta)
GROUP BY v.fecha_venta;

--2
CREATE OR REPLACE FUNCTION fn_actualizar_ventas_diarias()
RETURNS TRIGGER AS
    $$
        DECLARE
            fecha_afectada DATE;
        BEGIN
            IF tg_op = 'DELETE' THEN
                fecha_afectada := OLD.fecha_venta;
            ELSE
                fecha_afectada := NEW.fecha_venta;
            END IF;
            DELETE FROM ventas_diarias WHERE fecha = fecha_afectada;
            INSERT INTO ventas_diarias (fecha, monto_total_vendido, cantidad_libros)
            SELECT v.fecha_venta, SUM(vol.precio_vendido), count(vol.ISBN)
            FROM venta v
            JOIN volumen vol ON v.id_venta = vol.id_venta
            WHERE v.fecha_venta = fecha_afectada
            GROUP BY v.fecha_venta;
            IF tg_op = 'DELETE' THEN
                RETURN OLD;
            ELSE
                RETURN NEW;
            end if;
        END;
    $$
language 'plpgsql';

CREATE TRIGGER tr_actualizar_ventas_diarias
AFTER INSERT OR DELETE OR UPDATE OF fecha_venta, monto_total_venta
ON venta
FOR EACH ROW
EXECUTE FUNCTION fn_actualizar_ventas_diarias();