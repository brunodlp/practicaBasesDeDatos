-- Se debe incorporar la siguiente regla del negocio sobre el esquema dado:

-- cada usuario no puede tener más de 3 préstamos activos.

-- a) Implemente dicha restriccion de manera declarativa

-- b) Proponga una solucion completa para que mediante trigger en PostgreSQL permita controlar adecuadamente la regla.
CREATE ASSERTION as_limite_prestamos CHECK (
       NOT EXISTS (
            SELECT 1 FROM prestamo p
            WHERE situacion = 'A'
            GROUP BY nro_usuario
            HAVING count(*) > 3;
       )
);

CREATE OR REPLACE FUNCTION fn_limite_prestamos()
RETURNS TRIGGER AS
    $$
        DECLARE
            cant_activos int;
        BEGIN
            SELECT count(*) INTO cant_activos
            FROM prestamo p
            WHERE situacion = 'A' AND nro_usuario = NEW.nro_usuario;
            IF (cant_activos > 3) AND (NEW.situacion = 'A') THEN
                RAISE EXCEPTION 'Tiene mas de 3 prestamos activos!';
            end if;
            RETURN NEW;
        END;
    $$
language 'plpgsql';

CREATE TRIGGER tr_limite_prestamos
BEFORE INSERT OR UPDATE OF situacion, nro_usuario
ON prestamo
FOR EACH ROW
EXECUTE FUNCTION fn_limite_prestamos();