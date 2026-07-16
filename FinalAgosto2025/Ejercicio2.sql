--Sobre el esquema dado se requiere definir la siguiente vista, de manera que resulte automáticamente
--actualizable en PostgreSQL, siempre que sea posible:

--  V1: que contenga todos los datos de los pedidos cuyo monto total sea mayor a $100.000

--Considerando la siguiente definición para V1, seleccione la/s afirmación/es que considere correcta/s respecto
--de esta vista (Nota: tenga en cuenta que las opciones incorrectamente seleccionadas pueden restar puntaje) y
--justifíquela/s claramente (debajo de la pregunta 2.b).

CREATE VIEW V1 AS
SELECT * FROM pedido p
WHERE EXISTS (SELECT 1
    FROM detalle_pedido d
    WHERE p.id_pedido = d.id_pedido
    GROUP BY id_pedido
    HAVING SUM (precio_unitario * cantidad) > 100000);


--a. No está correctamente correlacionada la consulta con la subconsulta
--b. No es posible reformular la consulta para que cumpla con lo requerido (y sea automáticamente
--actualizable)
--c. Contiene todos los datos de los pedidos cuyo monto total sea mayor a $100.000
--d. Para cumplir lo requerido hay que reformular la consulta, sólo cambiando > por <=
--e. No resulta automáticamente actualizable en PostgreSQL
--f. Filtra correctamente los pedidos cuyo monto total es mayor a $100.000
--g. Es automáticamente actualizable en PostgreSQL
--h. Para cumplir lo requerido hay que reformular la consulta, el EXISTS por NOT EXISTS y el > (mayor) por <=
--   (menor igual)
--i. Ninguna de las opciones
--j. Está correctamente correlacionada la consulta con la subconsulta

--CORRECTAS: C, F, G, J.


--Sobre el esquema dado se requiere definir la siguiente vista, de manera que resulte automáticamente
--actualizable en PostgreSQL, siempre que sea posible, y que se verifique que no haya migración de tuplas de la
--vista. Resuelva según lo solicitado y justifique su solución.

-- V2: Que liste todos los productos indicando el nombre, precio, stock, el nombre de su categoría y el nombre de
--     su tipo categoría. Debe incluir los productos sin categoría.

CREATE VIEW V2 AS
SELECT pr.nombre, pr.precio, pr.stock, cat.nombre, tc.nombre_tipo_cat
FROM producto pr
LEFT JOIN categoria cat ON pr.id_categoria = cat.id_categoria and pr.id_tipo_cat = cat.id_tipo_cat
LEFT JOIN tipo_categoria tc on cat.id_tipo_cat = tc.id_tipo_cat;

