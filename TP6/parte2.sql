--Para el esquema unc_voluntarios considere que se quiere mantener un registro de quién y
--cuándo realizó actualizaciones sobre la tabla TAREA en la tabla HIS_TAREA. Dicha tabla tiene la
--siguiente estructura:
--HIS_TAREA(nro_registro, fecha, operación, usuario)
--a) Provea el/los trigger/s necesario/s para mantener en forma automática la tabla HIS_TAREA
--cuando se realizan actualizaciones (insert, update o delete) en la tabla TAREA.
--b) Muestre los resultados de las tablas si se ejecuta la operación:

--DELETE FROM TAREA
--WHERE id_tarea like ‘AD%’;
--Según el o los triggers definidos sean FOR EACH ROW o FOR EACH STATEMENT.
--Evalúe la diferencia entre ambos tipos de granularidad.

CREATE TABLE HIS_TAREA(
    nro_registro SERIAL NOT NULL,
    fecha date,
    operacion varchar(30),
    usuario varchar(30)
);

CREATE OR REPLACE FUNCTION fn_actualizar_his_tarea()
RETURNS TRIGGER AS
$$
BEGIN
    DELETE FROM his_tarea;
    INSERT INTO his_tarea(nro_registro, fecha, operacion, usuario)
    VALUES (DEFAULT, now(), tg_op, current_user);
    RETURN NULL;
END
$$
language 'plpgsql';

CREATE TRIGGER tr_actualizar_his_tarea
AFTER INSERT OR DELETE OR UPDATE
ON tp5_p2_voluntario_tarea
FOR EACH STATEMENT
EXECUTE FUNCTION fn_actualizar_his_tarea();

--Ejercicio 2
--A partir del esquema unc_peliculas, realice procedimientos para:

--c) Completar una tabla denominada MAS_ENTREGADAS con los datos de las 20 películas
--  más entregadas en los últimos seis meses desde la ejecución del procedimiento. Esta tabla
--  por lo menos debe tener las columnas código_pelicula, nombre, cantidad_de_entregas (en
--  caso de coincidir en cantidad de entrega ordenar por código de película).

CREATE TABLE MAS_ENTREGADAS(
    codigo_pelicula SERIAL NOT NULL,
    nombre varchar(40),
    cantidad_de_entregas int
);

CREATE OR REPLACE PROCEDURE pr_peliculas_mas_entregadas()
LANGUAGE plpgsql
AS $$
BEGIN
   TRUNCATE TABLE MAS_ENTREGADAS;

   INSERT INTO MAS_ENTREGADAS (codigo_pelicula, nombre, cantidad_de_entregas)
   SELECT re.codigo_pelicula, p.titulo, count(re.nro_entrega) AS cantidad
   FROM unc_esq_peliculas.renglon_entrega re
   JOIN unc_esq_peliculas.pelicula p ON re.codigo_pelicula = p.codigo_pelicula
   JOIN unc_esq_peliculas.entrega e ON re.nro_entrega = e.nro_entrega
   WHERE e.fecha_entrega BETWEEN (CURRENT_DATE - INTERVAL '6 months') AND CURRENT_DATE
   GROUP BY re.codigo_pelicula, p.titulo
   ORDER BY cantidad DESC, re.codigo_pelicula ASC
   LIMIT 20;
END;
$$;

-- d) Generar los datos para una tabla denominada SUELDOS, con los datos de los empleados
--  cuyas comisiones superen a la media del departamento en el que trabajan. Esta tabla debe
--  tener las columnas id_empleado, apellido, nombre, sueldo, porc_comision.

CREATE TABLE SUELDOS(
    id_empleado SERIAL NOT NULL,
    apellido varchar(30),
    nombre varchar(30),
    sueldo int,
    porc_comision int
);

CREATE OR REPLACE PROCEDURE pr_sueldos_comisiones()
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO SUELDOS(id_empleado, apellido, nombre, sueldo, porc_comision)
    SELECT e1.id_empleado, e1.apellido, e1.nombre, e1.sueldo, e1.porc_comision
    FROM unc_esq_peliculas.empleado e1
    WHERE e1.porc_comision > (
        SELECT AVG(e2.porc_comision)
        FROM unc_esq_peliculas.empleado e2
        WHERE e2.id_departamento = e1.id_departamento
        );
END;
$$;

--e) Cambiar el distribuidor de las entregas sucedidas a partir de una fecha dada, siendo que el
--  par de valores de distribuidor viejo y distribuidor nuevo es variable.

--3)Para el esquema unc_voluntarios se desea conocer la cantidad de voluntarios que hay en cada
--  tarea al inicio de cada mes y guardarla a lo largo de los meses. Para esto es necesario hacer un
--  procedimiento que calcule la cantidad y la almacene en una tabla denominada
--CANT_VOLUNTARIOSXTAREA con la siguiente estructura:
--  CANT_VOLUNTARIOSXTAREA (anio, mes, id_tarea, nombre_tarea, cant_voluntarios)

CREATE TABLE CANT_VOLUNTARIOSXTAREA(
    anio int,
    mes int,
    id_tarea int,
    nombre_tarea varchar(30),
    cant_voluntarios int
);

CREATE OR REPLACE PROCEDURE pr_cant_voluntarios_tarea()
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO CANT_VOLUNTARIOSXTAREA(anio, mes, id_tarea, nombre_tarea, cant_voluntarios)
    SELECT extract(YEAR FROM CURRENT_DATE), extract(MONTH FROM CURRENT_DATE), t.id_tarea, t.nombre_tarea, COUNT(v.nro_voluntario)
    FROM unc_esq_voluntario.tarea t
    LEFT JOIN unc_esq_voluntario.voluntario v ON t.id_tarea = v.id_tarea
    GROUP BY t.id_tarea, t.nombre_tarea;
END;
$$;







