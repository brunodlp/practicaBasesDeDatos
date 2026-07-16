--Sobre el esquema dado (link) construya una vista que contenga lo indicado en cada caso y que resulte
--automáticamente actualizable en PostgreSQL siempre que sea posible (justifique por qué es posible o no):

--a) datos de los clientes dados de alta el año actual que poseen únicamente instalaciones de servicios de
--vigilancia

--b) datos completos asociados a cada servicio incluyendo su situación o su característica, según sea su tipo

--Para aquella/s vista/s que no soporte/n actualización automática en PostgreSQL, provea una implementación
--procedural que permita propagar convenientemente operaciones de inserción sobre la vista. Explique
--brevemente cómo funciona su solución.

--a)
CREATE VIEW v1 AS
SELECT c.*
FROM cliente_final c
WHERE extract(YEAR FROM c.fecha_alta) = extract(YEAR FROM current_date)
AND EXISTS(
    SELECT 1
    FROM instalacion i
    JOIN servicio s ON i.idserv = s.idserv
    WHERE i.zona = c.zona AND i.nroc = c.nroc AND s.tiposerv = 'V'
)
AND NOT EXISTS(
    SELECT 1
    FROM instalacion i
    JOIN servicio s ON i.idserv = s.idserv
    WHERE i.zona = c.zona AND i.nroc = c.nroc AND s.tiposerv = 'M'
);
--ES ACTUALIZABLE ya que la consulta principal solo participa una sola tabla
--NO USA FUNCIONES DE AGREGACION NI GROUP BY
-- NO USA DISTINCT

--b)
CREATE OR REPLACE VIEW V2 AS
SELECT s.*, COALESCE(sm.caracteristica, sv.situacion) carc_or_sit

FROM servicio s
LEFT JOIN serv_monitoreo sm ON s.idserv = sm.idserv
LEFT JOIN serv_vigilancia sv ON s.idserv = sv.idserv;

--NO ES ACTUALIZABLE PORQUE USA COALESCE
--HAY QUE HACER UN TRIGGER INSTEAD OF

CREATE OR REPLACE FUNCTION fn_ejb ()
RETURNS TRIGGER AS
    $$
        BEGIN
            INSERT INTO servicio(idserv, nombreserv, anio_comienzo, anio_fin, tiposerv) values (NEW.idserv, NEW.nombreserv, NEW.anio_comienzo, NEW.anio_fin, NEW.tiposerv);
            IF (NEW.tiposerv = 'V') THEN
                INSERT INTO serv_vigilancia(idserv, situacion) VALUES (NEW.idserv, NEW.carc_or_sit);
            ELSE
                INSERT INTO serv_monitoreo(idserv, caracteristica) VALUES (NEW.idserv, NEW.carc_or_sit);
            END IF;
            RETURN NULL;
        end;
    $$
language 'plpgsql';

CREATE OR REPLACE TRIGGER tr_ejb
INSTEAD OF INSERT
ON servicio
FOR EACH ROW
EXECUTE FUNCTION fn_ejb();


