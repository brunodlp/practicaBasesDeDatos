
CREATE ASSERTION as_control_fechas
CHECK (
    NOT EXISTS(
        SELECT 1 FROM satelite s
        JOIN mision m ON s.id_satelite = m.id_satelite
        WHERE m.fecha_inicio > s.fecha_lanzamiento + INTERVAL '30 days'
    )
);
