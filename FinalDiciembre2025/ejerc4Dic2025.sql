--Implemente las siguientes vistas sobre el esquema dado, de manera que resulten automáticamente
--actualizables en PostgreSQL siempre que sea posible; en caso contrario, justifique la/s razón/es. En ambos casos,
--explique las posibilidades de actualización sobre cada vista.

--4.a) V1, con identificador y denominación de la/s área/s con la mayor cantidad de internaciones en el año
--actual.

CREATE VIEW V1 AS
SELECT a.id_area, a.denominacion
FROM area a
JOIN habitacion h ON a.id_area = h.id_area
JOIN internacion i ON h.id_area = i.id_area and h.nro_habitacion = i.nro_habitacion
WHERE extract(YEAR FROM i.fecha_ingreso) = extract(YEAR FROM CURRENT_DATE)
GROUP BY a.id_area, a.denominacion
HAVING COUNT(*) >= ALL(
    SELECT COUNT(*)
    FROM habitacion h2
    JOIN internacion i2 ON h2.id_area = i2.id_area and h2.nro_habitacion = i2.nro_habitacion
    WHERE extract(YEAR FROM i2.fecha_ingreso) = extract(YEAR FROM CURRENT_DATE)
    GROUP BY h2.id_area
    );
--NO ES ACTUALIZABLE PORQUE CRUZA MAS DE UNA TABLA Y USA HAVING COUNT

--4.b) V2, con datos de todos los pacientes con obra social, junto con el número total de internaciones que han
--     tenido en los últimos 5 años y el promedio de duración de las mismas (si no registra internaciones, estos valores
--     deben ser 0).
CREATE VIEW V2 AS
SELECT p.obra_social, p.matr_med_cabecera, p.apellido, p.nombre, p.id_paciente, p.tipo_mat_med_cabecera,
       count(i.id_paciente) AS total_internaciones, COALESCE(avg(i.fecha_salida - i.fecha_ingreso), 0) AS promedio
FROM paciente p
LEFT JOIN internacion i ON p.id_paciente = i.id_paciente AND i.fecha_ingreso >= (CURRENT_DATE - INTERVAL '5 years')
WHERE p.obra_social IS NOT NULL
GROUP BY p.obra_social, p.matr_med_cabecera, p.apellido, p.nombre, p.id_paciente, p.tipo_mat_med_cabecera;
--NO ES ACTUALIZABLE PORQUE USA 2 TABLAS, USA COUNT, Y AVG Y GROUP BY

--4.c) V3, con apellido y nombre de los médicos de especialidad cardiología asignados únicamente a
--    internaciones realizadas en el área de cardiología.
CREATE VIEW V3 AS
SELECT m.apellido, m.nombre
FROM MEDICO m
WHERE m.especialidad = 'cardiologia'
-- Condición 1: Que SÍ tenga internaciones asignadas en el área de cardiología
AND EXISTS (
    SELECT 1
    FROM INTERNACION i
    JOIN AREA a ON i.id_area = a.id_area
    WHERE i.matr_med_asignado = m.nro_matricula
      AND i.tipo_matr_med_asig = m.tipo_matricula
      AND a.denominacion = 'cardiologia'
)
-- Condición 2 (LA TRAMPA): Que NO tenga internaciones asignadas en otras áreas
AND NOT EXISTS (
    SELECT 1
    FROM INTERNACION i2
    JOIN AREA a2 ON i2.id_area = a2.id_area
    WHERE i2.matr_med_asignado = m.nro_matricula
      AND i2.tipo_matr_med_asig = m.tipo_matricula
      AND a2.denominacion <> 'cardiologia'
);
