--Plantear la consulta SQL para listar los datos completos de las personas e incluir un solo telefono si lo tienen.

SELECT p.DNI, p.nombre, p.apellido, p.direccion, p.actividad, MAX(t.telefono) AS telefono
FROM persona p
LEFT JOIN telefono t ON p.dni = t.dni
GROUP BY p.DNI, p.nombre, p.apellido, p.direccion, p.actividad;

