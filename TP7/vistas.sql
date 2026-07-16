--EJERCICIO 1

--Considere las siguientes sentencias de creación de vistas en el esquema de Películas:
--Nota: el planteo es sólo teórico porque no podrá insertar registros en unc_esq_peliculas por los permisos

--CREATE VIEW Distribuidor_200 AS
--SELECT id_distribuidor, nombre, tipo
--FROM unc_esq_peliculas.distribuidor
--WHERE id_distribuidor > 200;

--CREATE VIEW Departamento_dist_200 AS
--SELECT id_departamento, nombre, id_ciudad, jefe_departamento
--FROM unc_esq_peliculas.departamento
--WHERE id_distribuidor > 200;

--a) Discuta si las vistas son actualizables o no y justifique.

--La primera es actualizable ya que mantiene todas sus PK, no tiene funciones de agregacion o info derivada
--No incluye la clausula DISTINCT ni incluye subconsultas EN EL SELECT

--La segunda no es actualizable ya que le falta la PK id_distribuidor



--EJERCICIO 2
--1.Cree una vista EMPLEADO_DIST que liste el nombre, apellido, sueldo, y fecha_nacimiento de los empleados que pertenecen al distribuidor cuyo identificador es 20.
--1)
CREATE VIEW EMPLEADO_DIST AS
SELECT nombre, apellido, sueldo, fecha_nacimiento
FROM unc_esq_peliculas.empleado
WHERE id_distribuidor = 20;
--2) No es actualizable ya que no se selecciona su PK. Es de Proyeccion-Seleccion.


--2.Sobre la vista anterior defina otra vista EMPLEADO_DIST_2000 con el nombre, apellido y sueldo de los empleados que cobran más de 2000.
CREATE VIEW EMPLEADO_DIST_2000 AS
SELECT nombre, apellido, sueldo
FROM EMPLEADO_DIST
WHERE sueldo > 2000;
--2) No es actualizable, ya que al usar la vista anterior, que tampoco era, hereda la capacidad esa. Es de Proyeccion-Seleccion porque usa solo la tabla empleado

--3.Sobre la vista EMPLEADO_DIST cree la vista EMPLEADO_DIST_20_70 con aquellos empleados que han nacido en la década del 70 (entre los años 1970 y 1979).
CREATE VIEW EMPLEADO_DIST_20_70 AS
SELECT nombre, apellido, fecha_nacimiento
FROM EMPLEADO_DIST
WHERE extract(YEAR FROM fecha_nacimiento) BETWEEN 1970 AND 1979;
--2)No es actualizable, idem al item de arriba. Es de Proyeccion-Seleccion

--4.Cree una vista PELICULAS_ENTREGADA que contenga el código de la película y la cantidad de unidades entregadas
CREATE VIEW PELICULAS_ENTREGADA AS
SELECT codigo_pelicula, SUM(cantidad) AS cantidad
FROM unc_esq_peliculas.renglon_entrega
GROUP BY codigo_pelicula;
--2) No es actualizable porque contiene funciones de agregacion y agrupacion. Es de Proyeccion-Seleccion porque es de una sola tabla

--5. Cree una vista ACCION_2000 con el código, el titulo el idioma y el formato de las películas del género ‘Acción’ entregadas en el año 2006.
CREATE VIEW ACCION_2000 AS
SELECT p.codigo_pelicula, p.titulo, p.idioma, p.formato
FROM unc_esq_peliculas.pelicula p
JOIN unc_esq_peliculas.renglon_entrega re ON p.codigo_pelicula = re.codigo_pelicula
JOIN unc_esq_peliculas.entrega e ON re.nro_entrega = e.nro_entrega
WHERE p.genero = 'Accion' AND extract(YEAR FROM e.fecha_entrega) = 2006;
--2)No es actualizable porque utiliza multiples tablas. Es de Proyeccion-Seleccion-Ensamble porque utiliza mas de una tabla

--8. Cree la vista PELI_ARGENTINA con los datos completos de las productoras y las películas que fueron producidas por empresas productoras de nuestro país.
CREATE VIEW PELI_ARGENTINA AS
SELECT pe.codigo_pelicula, pe.titulo, pe.idioma, pe.formato, pe.genero, pe.codigo_productora,
        pr.nombre_productora, pr.id_ciudad
FROM unc_esq_peliculas.pelicula pe
JOIN unc_esq_peliculas.empresa_productora pr ON pe.codigo_productora = pr.codigo_productora
JOIN unc_esq_peliculas.ciudad c ON pr.id_ciudad = c.id_ciudad
JOIN unc_esq_peliculas.pais p ON c.id_pais = p.id_pais
WHERE p.nombre_pais = 'ARGENTINA';

--9.De la vista anterior cree la vista ARGENTINAS_NO_ENTREGADA para las películas producidas por empresas argentinas pero que no han sido entregadas
CREATE VIEW ARGENTINAS_NO_ENTREGADA AS
SELECT *
FROM PELI_ARGENTINA pa
WHERE NOT EXISTS(
    SELECT 1 FROM unc_esq_peliculas.renglon_entrega re
    WHERE re.codigo_pelicula =  pa.codigo_pelicula
);

--10.Cree una vista PRODUCTORA_MARKETINERA con las empresas productoras que hayan entregado películas a TODOS los distribuidores.
CREATE VIEW PRODUCTORA_MARKETINERA AS
SELECT pr.codigo_productora, pr.nombre_productora
FROM unc_esq_peliculas.empresa_productora pr
JOIN unc_esq_peliculas.pelicula pe ON pr.codigo_productora = pe.codigo_productora
JOIN unc_esq_peliculas.renglon_entrega re ON pe.codigo_pelicula = re.codigo_pelicula
JOIN unc_esq_peliculas.entrega e ON re.nro_entrega = e.nro_entrega
GROUP BY pr.codigo_productora, pr.nombre_productora
HAVING COUNT(DISTINCT e.id_distribuidor) = (
    SELECT COUNT(*)
    FROM unc_esq_peliculas.distribuidor
    );


--EJERCICIO 3
--Analice cuáles serían los controles y el comportamiento ante actualizaciones sobre
-- las vistas EMPLEADO_DIST, EMPLEADO_DIST_2000 y EMPLEADO_DIST_20_70(agregue las columnas
-- necesarias para que las vistas sean actualizables) creadas en el ej. 2, si las mismas están definidas
-- con WITH CHECK OPTION LOCAL o CASCADEen cada una de ellas. Evalúe todas las alternativas.

CREATE OR REPLACE VIEW EMPLEADO_DIST AS
SELECT id_empleado, nombre, apellido, sueldo, fecha_nacimiento, id_distribuidor
FROM unc_esq_peliculas.empleado
WHERE id_distribuidor = 20;

CREATE OR REPLACE VIEW EMPLEADO_DIST_2000 AS
SELECT id_empleado, nombre, apellido, sueldo, id_distribuidor
FROM EMPLEADO_DIST
WHERE sueldo > 2000;

CREATE OR REPLACE VIEW EMPLEADO_DIST_20_70 AS
SELECT id_empleado, nombre, apellido, sueldo, fecha_nacimiento, id_distribuidor
FROM EMPLEADO_DIST
WHERE fecha_nacimiento BETWEEN '1970-01-01' AND '1979-12-31';

--SI A EMPLEADO_DIST SE LE AGREGA LOCAL O CASCADE NO CAMBIA NADA PORQUE NO TIENE VISTAS MADRES

--SI A EMPLEADO_DIST_2000 SE LE AGREGA WITH CASCADE CHECK OPTION
--      SI LE AGREGO UN REGISTRO CON SUELDO=1500 --> FALLA DEBIDO A QUE SU RESTRICCION ES >2000
--      SI LE AGREGO UN REGISTRO CON SUELDO=3000 E ID_DISTRIBUIDOR = 22 --> FALLA DEBIDO A LA RESTRICCION
--          DEL PADRE QUE ES ID_DISTRIBUIDOR=20

--SI A EMPLEADO_DIST_2000 SE LE AGREGA WITH LOCAL CHECK OPTION
--      SI LE AGREGO UN REGISTRO CON SUELDO=1500 --> FALLA DEBIDO A SU RESTRICCION ES >2000
--      SI LE AGREGO UN REGISTRO CON SUELDO=3000 E ID_DISTRIBUIDOR = 22 --> PASA DEBIDO A QUE NO MIRA LA
--          RESTRICCION DE SU VISTA MADRE, A MENOS QUE TENGA LA OPCION DE WITH CHECK OPTION

--PARA EMPLEADO_DIST_20_70 ES EXACTAMENTE IGUAL QUE EMPLEADO_DIST_2000




---EJERCICIO 4
--Transformar en actualizables para PostgreSQL las siguientes vistas:
CREATE VIEW V1 AS
SELECT
FROM p5p2e3_articulo JOIN p5p2e3_contiene
WHERE EXTRACT(year from fecha_publicacion) > 2015;

--Actualizable
CREATE OR REPLACE VIEW V1 AS
SELECT *
FROM p5p2e3_articulo
WHERE extract(YEAR FROM fecha_publicacion) > 2015
AND id_articulo IN (
    SELECT id_articulo FROM p5p2e3_contiene
    );


