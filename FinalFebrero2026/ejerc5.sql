--Se debe controlar que cada vez que se inserta una persona se inserte como constructor
-- o como albañil proponga los medios necesarios para implementarlo.

CREATE OR REPLACE FUNCTION fn_insertar_persona()
RETURNS TRIGGER AS
    $$
        BEGIN
            IF NEW.actividad = 'A' THEN
                INSERT INTO albanil (dni) VALUES (NEW.dni);
            ELSIF NEW.actividad = 'C' THEN
                INSERT INTO constructor(dni, anio_matr, matricula) VALUES (NEW.dni, NULL, NULL);
            END IF;
            RETURN NEW;
        end;
    $$
language 'plpgsql';

CREATE TRIGGER tr_insertar_persona
AFTER INSERT ON persona
FOR EACH ROW
EXECUTE FUNCTION fn_insertar_persona();