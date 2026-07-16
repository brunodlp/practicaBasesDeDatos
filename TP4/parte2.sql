-- 1.1. Listar todas las películas que poseen entregas de películas de idioma inglés durante
-- el año 2006. (P)
SELECT p.codigo_pelicula FROM unc_esq_peliculas.pelicula p
WHERE p.idioma = 'Inglés' AND EXISTS (
    SELECT 1 FROM unc_esq_peliculas.renglon_entrega re
        JOIN unc_esq_peliculas.entrega e ON re.nro_entrega = e.nro_entrega
        WHERE re.codigo_pelicula = p.codigo_pelicula
        AND extract(YEAR FROM e.fecha_entrega) = 2006
);

--1.2. Indicar la cantidad de películas que han sido entregadas en 2006 por un distribuidor
-- nacional. Trate de resolverlo utilizando ensambles.(P)
SELECT p.codigo_pelicula FROM unc_esq_peliculas.pelicula p
JOIN unc_esq_peliculas.renglon_entrega re ON p.codigo_pelicula = re.codigo_pelicula
JOIN unc_esq_peliculas.entrega e ON re.nro_entrega = e.nro_entrega
JOIN unc_esq_peliculas.distribuidor d ON e.id_distribuidor = d.id_distribuidor
WHERE extract(YEAR FROM e.fecha_entrega) = 2006 AND d.tipo = 'N';

--1.4. Liste las películas que nunca han sido entregadas por un distribuidor nacional.(P)
SELECT p.titulo FROM unc_esq_peliculas.pelicula p
WHERE NOT EXISTS (
    SELECT 1 FROM unc_esq_peliculas.renglon_entrega re
        JOIN unc_esq_peliculas.entrega e ON re.nro_entrega = e.nro_entrega
        JOIN unc_esq_peliculas.distribuidor d ON e.id_distribuidor = d.id_distribuidor
        WHERE re.codigo_pelicula = p.codigo_pelicula AND d.tipo = 'N'
);

-- 1.5. Determinar los jefes que poseen personal a cargo y cuyos departamentos (los del
-- jefe) se encuentren en la Argentina.
SELECT * FROM unc_esq_peliculas.empleado e
WHERE e.id_empleado IN (
    SELECT d.jefe_departamento FROM unc_esq_peliculas.departamento d
    WHERE d.id_ciudad IN (
        SELECT c.id_ciudad FROM unc_esq_peliculas.ciudad c
        WHERE c.id_pais IN (
            SELECT p.id_pais FROM unc_esq_peliculas.pais p
            WHERE p.nombre_pais LIKE 'ARGENTINA'
            )
        )
);

--1.7. Indicar la cantidad de películas entregadas a partir del 2010, por género.
SELECT p.genero, count(p.codigo_pelicula) FROM unc_esq_peliculas.pelicula p
JOIN unc_esq_peliculas.renglon_entrega re ON p.codigo_pelicula = re.codigo_pelicula
JOIN unc_esq_peliculas.entrega e ON re.nro_entrega = e.nro_entrega
WHERE extract(YEAR FROM e.fecha_entrega) >= 2010
GROUP BY p.genero;

--1.9. Listar, para cada ciudad, el nombre de la ciudad y la cantidad de empleados
--mayores de edad que desempeñan tareas en departamentos de la misma y que posean al
--menos 30 empleados.

SELECT c.nombre_ciudad, count(e.id_empleado) FROM unc_esq_peliculas.ciudad c
JOIN unc_esq_peliculas.departamento d ON c.id_ciudad = d.id_ciudad
JOIN unc_esq_peliculas.empleado e ON d.id_departamento = e.id_departamento
WHERE extract(YEAR FROM age(e.fecha_nacimiento)) >= 18
AND EXISTS(
    SELECT 1 FROM unc_esq_peliculas.empleado e2
    WHERE e2.id_departamento = d.id_departamento
    GROUP BY e2.id_departamento
    HAVING count(*) >= 30)
    GROUP BY c.nombre_ciudad
)

--

