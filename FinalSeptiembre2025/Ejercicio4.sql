-- Listar todas las imágenes capturadas mostrando el id_imagen, fecha_captura, id_sensor y un número de fila
--ordenado por fecha de captura dentro de cada sensor además de la fecha de la primera imagen tomada por
--ese sensor.

SELECT id_imagen, id_sensor, fecha_captura,
rank() OVER (PARTITION BY id_sensor ORDER BY fecha_captura ASC) AS numero_fila,
min(fecha_captura) OVER (PARTITION BY id_sensor) AS fecha_primera_imagen
FROM imagenes_capturadas;



--
