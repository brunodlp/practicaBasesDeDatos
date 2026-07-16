--Considere que en la tabla Servicio del esquema dado (link), se ha agregado un atributo cant_clientes en el cual
--se requiere registrar la cantidad de clientes a los que se ha instalado cada servicio.
--Explique e implemente en forma completa y de modo eficiente en PostgreSQL una solución que en cada caso
--permita:

--a) establecer el valor inicial de cant_clientes a partir de los datos ya existentes en la BD
UPDATE servicio s SET cant_clientes = (
    SELECT count(*)
    FROM instalacion i
    WHERE i.idserv = s.idserv);

--b) mantener automáticamente actualizado el atributo cant_clientes ante operaciones sobre la BD.
CREATE OR REPLACE FUNCTION fn_actualizar_cant_clientes ()
RETURNS TRIGGER AS
    $$
        BEGIN
            IF tg_op = 'INSERT' THEN
                UPDATE servicio s SET cant_clientes = cant_clientes + 1
                WHERE idServ = NEW.idServ;
                RETURN NEW;
            ELSE
                IF tg_op = 'UPDATE' THEN
                UPDATE servicio s SET cant_clientes = cant_clientes + 1
                WHERE idServ = NEW.idServ;
                UPDATE servicio s SET cant_clientes = cant_clientes - 1
                WHERE idServ = OLD.idServ;
                RETURN NEW;
            ELSE
                IF tg_op = 'DELETE' THEN
                    UPDATE servicio s SET cant_clientes = cant_clientes - 1
                    WHERE idserv = OLD.idServ;
                RETURN OLD;
                END IF;
            RETURN NULL;
        end;
    $$
language 'plpgsql';

CREATE TRIGGER tr_actualizar_cant_clientes
AFTER INSERT OR DELETE OR UPDATE OF idServ
ON instalacion
FOR EACH ROW
EXECUTE FUNCTION fn_actualizar_cant_clientes();



