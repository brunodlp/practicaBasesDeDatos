CREATE OR REPLACE FUNCTION fn_volumenes_nuevos ()
RETURNS TRIGGER AS
    $$
        DECLARE
            cantidad INT;
        BEGIN
            SELECT count(*) INTO cantidad
            FROM volumen
            WHERE ISBN = NEW.ISBN AND cod_condicion = 1;
            IF cantidad > 9 THEN
                RAISE EXCEPTION 'Tiene mas de 10 volumenes ya!';
            end if;
            RETURN NEW;
        end;
    $$
language 'plpgsql';

CREATE TRIGGER tr_volumenes_nuevos
BEFORE INSERT OR UPDATE OF cod_condicion, ISBN
ON volumen
FOR EACH ROW
WHEN ( NEW.cod_condicion = 1 )
EXECUTE FUNCTION fn_volumenes_nuevos();