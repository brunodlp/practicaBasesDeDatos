--Provea una implementación completa en PostgreSQL mediante el recurso que considere más adecuado para
--resolver cada uno de los siguientes requerimientos sobre el esquema dado, y justifique incluyendo los aspectos
--teóricos correspondientes:

--3.a) dada una cierta fecha, brindada por un usuario, se debe verificar si se ha superado el 75% de ocupación de
--     habitaciones en el centro de salud y registrar en una tabla auxiliar (ya creada) si esto sucede, indicando tal
--     fecha y el porcentaje de capacidad alcanzada.

CREATE OR REPLACE FUNCTION fn_ocupacion_habitaciones(
    p_fecha DATE
)
RETURNS VOID AS
    $$
        DECLARE
            v_total_habitaciones INT;
            v_habitaciones_ocupadas INT;
            v_porcentaje NUMERIC;
        BEGIN
            SELECT count(*) INTO v_total_habitaciones
            FROM habitacion;

            SELECT COUNT(DISTINCT (id_area, nro_habitacion)) INTO v_habitaciones_ocupadas
            FROM internacion
            WHERE fecha_ingreso <= p_fecha AND (fecha_salida >= p_fecha OR fecha_salida IS NULL);

            IF v_total_habitaciones > 0 THEN
                v_porcentaje := (v_habitaciones_ocupadas::NUMERIC / v_total_habitaciones) * 100;
                IF v_porcentaje > 75 THEN
                    INSERT INTO table_auxiliar (fecha, porcentaje)
                    VALUES (p_fecha, v_porcentaje);
                end if;
            end if;
        end;
    $$
language 'plpgsql';


--3.b) se debe mantener automáticamente actualizada la cantidad de habitaciones disponibles en cada área a
--     medida que se ocupan o desocupan camas de pacientes internados (considere que los valores actuales de
--     dicho atributo son consistentes con los datos existentes en la base).
CREATE OR REPLACE FUNCTION fn_camas_disponibles ()
RETURNS TRIGGER AS
    $$
        BEGIN
            IF TG_OP = 'INSERT' THEN
                UPDATE area
                SET cant_habit_disponibles = cant_habit_disponibles - 1
                WHERE id_area = NEW.id_area;
            end if;
            IF TG_OP = 'UPDATE' THEN
                IF OLD.fecha_salida IS NULL AND NEW.fecha_salida IS NOT NULL THEN
                    UPDATE area
                    SET cant_habit_disponibles = cant_habit_disponibles + 1
                    WHERE id_area = NEW.id_area;
                end if;
            end if;
            IF TG_OP = 'DELETE' THEN
                IF OLD.fecha_salida IS NULL THEN
                    UPDATE area
                    SET cant_habit_disponibles = cant_habit_disponibles + 1
                    WHERE id_area = OLD.id_area;
                end if;
            end if;
            RETURN NULL;
        END
    $$
language 'plpgsql';

CREATE TRIGGER tr_camas_disponibles
AFTER INSERT OR UPDATE OF fecha_salida OR DELETE
ON internacion
FOR EACH ROW
EXECUTE FUNCTION fn_camas_disponibles();