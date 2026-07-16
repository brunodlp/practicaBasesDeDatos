--Se requiere incorporar la siguiente restricción según SQL estándar utilizando el recurso declarativo más restrictivo posible y utilizando las tabla/s y atributo/s
--necesarios. Justifique el tipo de chequeo utilizado.

--El año de inicio de una obra debe ser anterior o igual al año de fin (si existe).

--Restriccion de tipo Tupla (CHECK a nivel tabla) Ya que solo participa la tabla obra

ALTER TABLE obra ADD CONSTRAINT ck_anio_inicio_menor_igual
CHECK (
    anio_fin IS NULL OR anio_inicio <= anio_fin
);