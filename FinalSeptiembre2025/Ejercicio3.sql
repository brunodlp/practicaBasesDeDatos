--3) Para el esquema dado, es necesario consultar los contactos de un satélite realizados después de una
--determinada fecha, mostrando: estación, fecha del contacto y duración; el satélite y la fecha son datos que se
--aportan. Resuelva con el recurso que considere más conveniente

CREATE OR REPLACE FUNCTION fn_consulta_contactos (
    satelite_p INT, fecha_p TIMESTAMP
)
RETURNS TABLE (
    estacion INT,
    fecha_del_contacto TIMESTAMP,
    duracion INT
) AS $$
        BEGIN
            RETURN QUERY
            SELECT id_estacion, fecha_contacto, duracion_minutos
            FROM contacto_estacion
            WHERE id_satelite = satelite_p AND fecha_contacto > fecha_p;
        end;
    $$
language 'plpgsql';