--EJERCICIO 1
--Con el comando EXPLAIN explique cómo transformó la consulta el optimizador de PostgreSQL
--armando el query plan en cada una de las sentencias:



--a) Listado de las entregas que poseen las película de terror (esquema Películas)
EXPLAIN
SELECT p.titulo, e.nro_entrega
FROM unc_esq_peliculas.pelicula p, unc_esq_peliculas.renglon_entrega re, unc_esq_peliculas.entrega e
WHERE p.codigo_pelicula = re.codigo_pelicula
AND re.nro_entrega = e.nro_entrega
AND p.genero = 'Terror';
--¿Es posible mejorarla?

--"El optimizador resolvió la consulta utilizando bucles anidados (Nested Loop). Inició con un Sequential Scan sobre la tabla pelicula para filtrar por género, lo cual representa el mayor costo de la consulta. Luego, cruzó los resultados con renglon_entrega y entrega aprovechando los índices existentes (Index Scan y Index Only Scan).
--Se puede mejorar sustancialmente de dos formas: > 1. Eliminando la tabla entrega del FROM, ya que el dato nro_entrega ya se obtiene del cruce con renglon_entrega, ahorrando un Nested Loop innecesario.
--2. Creando un índice sobre la columna genero de la tabla pelicula para evitar el barrido secuencial inicial."

--Si se puede mejorar eliminando la tabla entrega, ya que renglon_entrega contiene el nro_entrega
--Ademas se puede utilizar JOINs en vez de utilizar las comas y preguntar en el WHERE donde coincidan
--Se puede crear un indice para recorrer la tabla buscando el genero especificado

--b) Listado de los datos de contacto (nombre, apellido, email y teléfono) de todos los voluntarios
--que hayan desarrollado tareas de hasta 5000 hs (max_horas - min_horas) y que las hayan
--finalizado antes del 24/07/1998 (esquema Voluntario).
SELECT V.nombre, V.apellido, V.e_mail, V.telefono
FROM Voluntario V
WHERE V.nro_voluntario IN (SELECT H.nro_voluntario
 FROM Historico H
 WHERE H.fecha_fin < to_date('1998-07-24', ‘yyyy-mm-dd’) AND
 H.id_tarea IN (SELECT T.id_tarea
 FROM Tarea T
WHERE (T.max_horas - T.min_horas) <= 5000));
--Se pueden crear 2 indices:
--          Para calcular la resta T.max_horas - T.min_horas
--          Para calcular la fecha
--Usar un EXISTS CON JOIN INTERNO
--VERSION MEJORADA
SELECT V.nombre, V.apellido, V.e_mail, V.telefono
FROM unc_esq_voluntario.Voluntario V
WHERE EXISTS (
    SELECT 1
    FROM unc_esq_voluntario.Historico H
    JOIN unc_esq_voluntario.Tarea T ON H.id_tarea = T.id_tarea
    WHERE H.nro_voluntario = V.nro_voluntario
      AND H.fecha_fin < to_date('1998-07-24', 'yyyy-mm-dd')
      AND (T.max_horas - T.min_horas) <= 5000
);



--Ejercicio 2
--Dada la siguiente consulta sobre el esquema de voluntarios, analice su plan de ejecución. ¿Es
--posible mejorarla?
EXPLAIN
SELECT * FROM unc_esq_voluntario.tarea t
WHERE id_tarea IN (
    SELECT t.id_tarea
    FROM unc_esq_voluntario.tarea t join unc_esq_voluntario.voluntario v on (t.id_tarea = v.id_tarea)
    GROUP BY t.id_tarea
    HAVING COUNT(v.nro_voluntario) > 5);
--RECORRE 2 VECES LA TABLA TAREA, ADEMAS LA TABLA VOLUNTARIO YA CONTIENE ID_TAREA
--SE PUEDE BORRAR DE LA CONSULTA LA TABLA TAREA


SELECT * FROM unc_esq_voluntario.tarea t
WHERE id_tarea IN(
    SELECT v.id_tarea
    FROM unc_esq_voluntario.voluntario v
    GROUP BY v.id_tarea
    HAVING count(v.nro_voluntario) > 5
    )
