--4b) Es posible plantear con una sentencia declarativa un control que no permita agregar imágenes a satélites
--que están activos? Si su respuesta es positiva plantee el control; caso contrario justifique porque.

CREATE ASSERTION ck_agregar_imagenes
CHECK (
        NOT EXISTS (
        SELECT 1 FROM imagenes_capturadas i
        JOIN sensor se ON i.id_sensor = se.id_sensor
        JOIN satelite sa ON se.id_satelite = sa.id_satelite
        WHERE sa.estado = 'ACTIVO'
        )
);

--5b) En caso de que sea posible plantee de manera procedural lo requerido en el punto 5.a)
CREATE OR REPLACE FUNCTION fn_agregar_imagenes()
RETURNS TRIGGER AS
    $$
        DECLARE
            v_estado varchar(5);
        BEGIN
            SELECT s.estado INTO v_estado
            FROM sensor se
            JOIN satelite s ON se.id_satelite = s.id_satelite
            WHERE se.id_sensor = NEW.id_sensor;
            IF v_estado = 'ACTIVO' THEN
                RAISE EXCEPTION 'Incorrecto: Sensor es de un satelite activo';
            end if;
            RETURN NEW;
        END
    $$
language 'plpgsql';

CREATE TRIGGER tr_agregar_imagenes
BEFORE INSERT OR UPDATE OF id_sensor
ON imagenes_capturadas
FOR EACH ROW
EXECUTE FUNCTION fn_agregar_imagenes();

CREATE OR REPLACE FUNCTION fn_sensor()
RETURNS TRIGGER AS
    $$
        DECLARE
            v_estado varchar(5);
        BEGIN
            SELECT estado INTO v_estado
            FROM satelite
            WHERE id_satelite = NEW.id_satelite;
            IF v_estado = 'ACTIVO' THEN
                IF EXISTS(SELECT 1 FROM imagenes_capturadas
                          WHERE id_sensor = NEW.id_sensor) THEN
                    RAISE EXCEPTION 'El estado destino del satelite es ACTIVO, Denegado!';
                end if;
            end if;
            RETURN NEW;
        END;
    $$
language 'plpgsql';

CREATE TRIGGER tr_sensor
BEFORE UPDATE OF id_satelite ON sensor
FOR EACH ROW
EXECUTE FUNCTION fn_sensor();

--Y EL DE TABLA SATELITE PERO ME DIO PAJA ES BASTANTE PARECIDO AL DE SENSOR JE

