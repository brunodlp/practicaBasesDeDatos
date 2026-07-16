SELECT c.nro_cliente, c.nombre, c.apellido, COUNT(DISTINCT t.nro_autor) AS cant_autores
FROM cliente c
JOIN venta v ON c.nro_cliente = v.nro_cliente
JOIN volumen vol ON v.id_venta = vol.id_venta
JOIN libro l ON vol.ISBN = l.ISBN
JOIN titulo t ON l.nro_trabajo = t.nro_trabajo
GROUP BY c.nro_cliente, c.nombre, c.apellido
HAVING COUNT(DISTINCT t.nro_autor) >= 3
ORDER BY c.nro_cliente
