--Regla 1 (Aserción):

--"Los locatarios no pueden tener más de 2 reservas Activas ('A') de rodados de categoría 'Premium'
-- en el mismo año calendario."
CREATE ASSERTION as_reservas_maximas CHECK(
       NOT EXISTS (
        SELECT 1 FROM reserva r
        JOIN rodado ro ON r.id_rodado = ro.id_rodado
        WHERE r.estado = 'A' AND ro.categoria = 'Premium'
        GROUP BY r.id_locatario, extract(YEAR FROM r.fecha_inicio)
        HAVING count(*) > 2
       )
);


--Regla 2 (Trigger):

--"No se puede registrar una nueva reserva Activa, ni pasar una existente a estado Activo,
-- si el locatario asociado tiene una deuda_total mayor a $50.000. Excepción: Esta regla no aplica
-- si el rodado reservado es de categoría 'Utilitario'."

--Eventos criticos
--Tabla LOCATARIO: UPDATE: deuda_total
--Tabla RESERVA: INSERT con un locatario que tenga deuda mayor a 50.000
--               UPDATE: id_cliente si se le pone un cliente con deuda mayor a 50.000
--               UPDATE: estado si se le pone una 'A' hay que revisar la deuda
--               UPDATE: id_rodado si se le pone rodado de cat 'Utilitario' a 'Premium' y tiene deuda mayor a 50k



CREATE OR REPLACE FUNCTION fn_reserva_activa()
RETURNS TRIGGER AS
    $$
        DECLARE
            v_deuda numeric;
            v_categoria varchar;
        BEGIN
            IF NEW.estado = 'A' THEN
                SELECT deuda_total INTO v_deuda
                FROM locatario
                WHERE id_locatario = NEW.id_locatario;
                SELECT categoria INTO v_categoria
                FROM rodado
                WHERE id_rodado = NEW.id_rodado;
                IF (v_deuda > 50000) AND (v_categoria <> 'Utilitario') THEN
                    RAISE EXCEPTION 'La deuda es mayor a 50.000 y el rodado no es Utilitario, ERROR!';
                end if;
            end if;
            RETURN NEW;
        END;
    $$
language 'plpgsql';

CREATE TRIGGER tr_reserva_activa
BEFORE INSERT OR UPDATE OF id_locatario, estado, id_rodado
ON reserva
FOR EACH ROW
EXECUTE FUNCTION fn_reserva_activa();
