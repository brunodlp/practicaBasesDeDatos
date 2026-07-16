--2a) Sobre el esquema dado se requiere definir la siguiente vista, de manera que resulte automáticamente
--actualizable en PostgreSQL, siempre que sea posible:
-- V1: que contenga todos los datos de los satélites que aún no han hecho contacto con ninguna estación terrena

CREATE VIEW v1 AS
SELECT *
FROM satelite s
WHERE NOT EXISTS(
    SELECT 1 FROM contacto_estacion co
    WHERE s.id_satelite = co.id_satelite
);


--2b) Considerando la siguiente definición para V1, seleccione la/s afirmación/es que considere correcta/s
--  respecto de esta vista y justifíquela/s claramente.

CREATE VIEW V1 AS
SELECT * FROM satélite s
WHERE NOT EXISTS (SELECT 1 FROM tipo_satélite t WHERE s.id_tipo = t.id_tipo AND upper(descripcion) like
‘%RECONOCIMIENTO%’)

--a. Ninguna de las opciones es correcta
--b. No es posible reformular la consulta para seleccionar todos los satélites que son del tipo reconocimiento (y sea automáticamente actualizable)
--c. No resulta automáticamente actualizable en PostgreSQL
--d. Contiene todos los datos de los satélites de reconocimiento
--e. Es automáticamente actualizable en PostgreSQL
--f. Para seleccionar todos los satélites que son del tipo reconocimiento hay que reformular la consulta cambiando el NOT EXISTS por EXISTS
--g. No está correctamente correlacionada la consulta con la subconsulta
--h. Está correctamente correlacionada la consulta con la subconsulta

--CORRECTAS: E, F Y H PERRIIIIIIII
--E: porque no tiene nada fuera de lo permitido, participa una sola tabla en la consulta
--F: Porque se esta buscando los satelites que NO son del tipo reconocimiento, con el NOT EXISTS, buscas lo que NO es, lo contrario
--H:

--2c) Sobre el esquema dado se requiere definir la siguiente vista, de manera que resulte automáticamente
--actualizable en PostgreSQL, siempre que sea posible, y que se verifique que no haya migración de tuplas de la
--vista. Resuelva según lo solicitado y justifique su solución.
--- V2: Listar los satélites lanzados después del año 2024 que no poseen sensores.

CREATE VIEW V2 AS
SELECT * FROM satelite s
WHERE extract(YEAR FROM s.fecha_lanzamiento) > 2024 AND NOT EXISTS (
    SELECT 1 FROM sensor se
    WHERE se.id_satelite = s.id_satelite
)
WITH CHECK OPTION;

