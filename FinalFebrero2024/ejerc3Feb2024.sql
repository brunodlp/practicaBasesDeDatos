--Dados los siguientes servicios requeridos sobre el esquema de Películas (unc_esq_peliculas), plantee el SQL que
-- lo resuelve

--1. ¿Cuántos distribuidores nacionales han realizado exactamente 10 entregas?
SELECT count(*) AS cant_distribuidores
FROM (
    SELECT d.id_distribuidor
    FROM unc_esq_peliculas.distribuidor d
    JOIN unc_esq_peliculas.entrega e ON d.id_distribuidor = e.id_distribuidor
    WHERE d.tipo = 'N'
    GROUP BY d.id_distribuidor
    HAVING count(e.nro_entrega) = 10
) AS distribuidores_filtrados;

--2. Listar el/los distribuidor/es con la mayor cantidad de entregas realizadas, indicando cuál es dicha cantidad
SELECT d.nombre, count(e.nro_entrega) AS cant_entregadas
FROM unc_esq_peliculas.distribuidor d
JOIN unc_esq_peliculas.entrega e ON d.id_distribuidor = e.id_distribuidor
GROUP BY d.nombre
HAVING count(e.nro_entrega) = (
    SELECT MAX(conteo)
    FROM (
            SELECT count(nro_entrega) AS conteo
            FROM unc_esq_peliculas.entrega
            GROUP BY id_distribuidor
         ) AS tabla_conteos
    );