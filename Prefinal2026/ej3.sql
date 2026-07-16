SELECT DISTINCT
    e.id_estacion,
    e.nombre,
    o.tipo_operador,
    COUNT(o.id_operador) OVER (PARTITION BY e.id_estacion, o.tipo_operador) AS operadores_por_tipo,
    COUNT(o.id_operador) OVER (PARTITION BY e.id_estacion) AS total_operadores
FROM ESTACION_TERRESTRE e
JOIN OPERADOR_SATELITAL o ON e.id_estacion = o.id_estacion
WHERE o.tipo_operador <> 'Especialista'
ORDER BY total_operadores DESC;