--Sobre el esquema dado (link), incorpore los siguientes controles en SQL estándar mediante el recurso declarativo
--más restrictivo y utilizando sólo las tablas y atributos necesarios. Justifique el tipo de restricción definida en cada
--caso.

--a) Los clientes con menos de 3 años de antigüedad pueden tener hasta 3 servicios instalados de cada tipo.
CREATE ASSERTION as_ej_1_a CHECK (
       NOT EXISTS (
               SELECT 1
        FROM cliente_final c
        JOIN instalacion i ON c.zona = i.zona and c.nroc = i.nroc
        JOIN servicio s ON i.idserv = s.idserv
        WHERE c.fecha_alta > (CURRENT_DATE - INTERVAL '3 years')
        GROUP BY c.nroc, c.zona, s.tiposerv
        HAVING COUNT(*) > 3
       )
);

--b) La fecha de instalación de cada servicio no puede ser anterior ni posterior a los años de comienzo y de fin,
--respectivamente, asociadas a dicho servicio.
CREATE ASSERTION as_fechas CHECK(
       NOT EXISTS (
               SELECT 1
        FROM instalacion i
        JOIN servicio s ON i.idserv = s.idserv
        WHERE (extract(YEAR FROM i.fecha_instalacion) < s.anio_comienzo) OR (s.anio_fin IS NOT NULL AND extract (YEAR FROM i.fecha_instalacion) > s.anio_fin)
       )
)

--c) El año de comienzo de los servicios que son de vigilancia debe ser posterior a 2020
ALTER TABLE servicio ADD CONSTRAINT ck_año_comienzo
CHECK (
        tiposerv <> 'V' OR anio_comienzo > 2020
    );


