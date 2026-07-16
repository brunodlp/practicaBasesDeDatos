CREATE VIEW v1 AS
SELECT m.* FROM mision m
WHERE EXISTS(
    SELECT 1 FROM detalle_mision d
        WHERE m.id_mision = d.id_mision
        AND d.consumo_energia > 2000
)