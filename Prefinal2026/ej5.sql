SELECT et.id_estacion, et.nombre, et.ubicacion
FROM estacion_terrestre et
WHERE et.id_agencia BETWEEN 1 AND 100
AND EXISTS(
    SELECT 1 FROM operador_satelital o
    WHERE et.id_estacion = o.id_estacion
    AND o.tipo_operador IN ('Junior', 'Senior', 'Especialista')
)
AND EXISTS(
    SELECT 1 FROM satelite s
    WHERE et.id_agencia = s.id_agencia
    AND s.estado = 'Activo'
);