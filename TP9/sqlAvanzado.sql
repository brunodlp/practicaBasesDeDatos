--EJERCICIO 1
--Se desea obtener un listado de todos los voluntarios incluyendo identificador de voluntario,
--nombre, apellido, email, identificador de institución, horas aportadas y por cada voluntario
--el total de horas aportadas por todos los voluntarios de su misma institución. Ordenado
--por el total de horas aportadas por institución en orden descendente.

SELECT v.nro_voluntario, v.nombre, v.apellido, v.e_mail, v.id_institucion, v.horas_aportadas,
SUM(v.horas_aportadas) OVER(PARTITION BY v.id_institucion) AS total_horas
FROM unc_esq_voluntario.voluntario v
ORDER BY total_horas DESC;

--EJERCICIO 2
--Se desea obtener un listado de todos los voluntarios incluyendo su identificador, nombre,
--apellido, y la tarea que desempeñan. Además, se requiere calcular un ranking por tarea,
--que indique la posición de cada voluntario dentro de su tarea según la cantidad de horas
--aportadas, ubicando en los primeros puestos a quienes más horas han contribuido.

SELECT v.nro_voluntario, v.nombre, v.apellido, v.id_tarea, v.horas_aportadas,
rank() OVER (PARTITION BY v.id_tarea ORDER BY v.horas_aportadas DESC) AS ranking_horas
FROM unc_esq_voluntario.voluntario v;

--EJERCICIO 3
--Utilizando la consulta anterior, cómo se modificaría para obtener sólo aquellos voluntarios que
--aportan más horas por tarea.

WITH ranking AS (
    SELECT v.nro_voluntario, v.nombre, v.apellido, v.id_tarea, v.horas_aportadas,
    rank() OVER (PARTITION BY v.id_tarea ORDER BY v.horas_aportadas DESC) AS puesto
    FROM unc_esq_voluntario.voluntario v
)
SELECT * FROM ranking
WHERE puesto = 1
ORDER BY id_tarea;

--EJERCICIO 4
--Se desea obtener un informe con la cantidad de voluntarios agrupada a distintos niveles
--geográficos: por continente, por país y por ciudad. Probar variantes de GROUPING SETS,
--CUBE, y ROLLUP.

--ROLLUP
SELECT co.nombre_continente, p.nombre_pais, d.ciudad, COUNT (v.nro_voluntario) AS cant_voluntarios
FROM unc_esq_voluntario.voluntario v
JOIN unc_esq_voluntario.institucion i ON v.id_institucion = i.id_institucion
JOIN unc_esq_voluntario.direccion d ON i.id_direccion = d.id_direccion
JOIN unc_esq_voluntario.pais p ON d.id_pais = p.id_pais
JOIN unc_esq_voluntario.continente co ON p.id_continente = co.id_continente
GROUP BY ROLLUP (co.nombre_continente, p.nombre_pais, d.ciudad)
ORDER BY co.nombre_continente, p.nombre_pais, d.ciudad;

--GROUPING SETS
SELECT co.nombre_continente, p.nombre_pais, d.ciudad, COUNT (v.nro_voluntario) AS cant_voluntarios
FROM unc_esq_voluntario.voluntario v
JOIN unc_esq_voluntario.institucion i ON v.id_institucion = i.id_institucion
JOIN unc_esq_voluntario.direccion d ON i.id_direccion = d.id_direccion
JOIN unc_esq_voluntario.pais p ON d.id_pais = p.id_pais
JOIN unc_esq_voluntario.continente co ON p.id_continente = co.id_continente
GROUP BY GROUPING SETS (
    (p.nombre_pais),
    (co.nombre_continente),
    (d.ciudad),
    ()
    )
ORDER BY co.nombre_continente, p.nombre_pais, d.ciudad;

--CUBE
SELECT
    co.nombre_continente,
    p.nombre_pais,
    d.ciudad,
    COUNT(v.nro_voluntario) AS cantidad_voluntarios
FROM unc_esq_voluntario.voluntario v
JOIN unc_esq_voluntario.institucion i ON v.id_institucion = i.id_institucion
JOIN unc_esq_voluntario.direccion d ON i.id_direccion = d.id_direccion
JOIN unc_esq_voluntario.pais p ON d.id_pais = p.id_pais
JOIN unc_esq_voluntario.continente co ON p.id_continente = co.id_continente
GROUP BY CUBE (co.nombre_continente, p.nombre_pais, d.ciudad)
ORDER BY co.nombre_continente, p.nombre_pais, d.ciudad;

--EJERCICIO 5
--Se desea obtener un listado de todos los voluntarios que incluya su número de voluntario, el
--identificador de la tarea que realiza, y la cantidad de horas aportadas. Además, se requiere
--calcular el promedio de horas aportadas por tarea y, para cada voluntario, la diferencia
--entre sus horas aportadas y ese promedio.
SELECT v.nro_voluntario, v.id_tarea, v.horas_aportadas,
avg(v.horas_aportadas) OVER w AS promedio_horas_tarea,
v.horas_aportadas - avg(v.horas_aportadas) OVER w AS dif_horas_aportadas
FROM unc_esq_voluntario.voluntario v
WINDOW w AS (PARTITION BY id_tarea);

--EJERCICIO 6
--Se desea generar un listado con los voluntarios que han superado las 100 horas aportadas
--en total. Para facilitar la consultas, se solicita utilizar una expresión común (CTE) que se
--defina previamente la lógica de filtrado de los voluntarios con alto nivel de participación.


WITH VoluntariosFiltro AS (
    SELECT * FROM unc_esq_voluntario.voluntario v
    WHERE v.horas_aportadas > 100
)
SELECT * FROM VoluntariosFiltro
ORDER BY horas_aportadas DESC;

--EJERCICIO 7
--Utilizando el esquema de películas, generar un informe donde aparezca la/s película/s más
--entregada/s por mes y año. Hacerlo con y sin funciones de ventana.
WITH ConteosPorMes AS (
    -- Paso 1: Igual que antes, contamos entregas por mes y peli
    SELECT
        EXTRACT(YEAR FROM e.fecha_entrega) AS anio,
        EXTRACT(MONTH FROM e.fecha_entrega) AS mes,
        p.titulo,
        COUNT(*) AS cantidad_entregas
    FROM unc_esq_peliculas.entrega e
    JOIN unc_esq_peliculas.renglon_entrega re ON e.nro_entrega = re.nro_entrega
    JOIN unc_esq_peliculas.pelicula p ON re.codigo_pelicula = p.codigo_pelicula
    GROUP BY EXTRACT(YEAR FROM e.fecha_entrega), EXTRACT(MONTH FROM e.fecha_entrega), p.titulo
),
MaximosPorMes AS (
    -- Paso 2: Agrupamos de nuevo para buscar cuál es el número máximo de entregas de cada mes
    SELECT
        anio,
        mes,
        MAX(cantidad_entregas) AS tope_entregas
    FROM ConteosPorMes
    GROUP BY anio, mes
)
-- Paso 3: Cruzamos los conteos con los máximos para poder traer el título
SELECT
    c.anio,
    c.mes,
    c.titulo,
    c.cantidad_entregas
FROM ConteosPorMes c
JOIN MaximosPorMes m
    ON c.anio = m.anio
    AND c.mes = m.mes
    AND c.cantidad_entregas = m.tope_entregas
ORDER BY c.anio, c.mes;

--CON WINDOWS FUNCTION
WITH ConteosPorMes AS (
    -- Paso 1: Contamos cuántas veces se entregó cada peli por mes y año
    SELECT
        EXTRACT(YEAR FROM e.fecha_entrega) AS anio,
        EXTRACT(MONTH FROM e.fecha_entrega) AS mes,
        p.titulo,
        COUNT(*) AS cantidad_entregas
    FROM unc_esq_peliculas.entrega e
    JOIN unc_esq_peliculas.renglon_entrega re ON e.nro_entrega = re.nro_entrega
    JOIN unc_esq_peliculas.pelicula p ON re.codigo_pelicula = p.codigo_pelicula
    GROUP BY EXTRACT(YEAR FROM e.fecha_entrega), EXTRACT(MONTH FROM e.fecha_entrega), p.titulo
),
RankingMensual AS (
    -- Paso 2: Le asignamos el puesto de ranking a cada peli dentro de cada mes
    SELECT
        anio,
        mes,
        titulo,
        cantidad_entregas,
        RANK() OVER (PARTITION BY anio, mes ORDER BY cantidad_entregas DESC) AS puesto
    FROM ConteosPorMes
)
-- Paso 3: Filtramos solo los que quedaron en el puesto 1
SELECT anio, mes, titulo, cantidad_entregas
FROM RankingMensual
WHERE puesto = 1
ORDER BY anio, mes;