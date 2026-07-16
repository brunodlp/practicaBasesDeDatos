--Es necesario consultar las obras en las que participo un determinado albañil en un determinado
-- rango de años.
-- Se deben devolver el nombre y apellido del albañil, el identificador de la obra y el nombre
-- y apellido del constructor con el que trabajo. Resuelva con el recurso que considere más conveniente.

CREATE OR REPLACE FUNCTION fn_obras_albañil (
    p_anio1 int,
    p_anio2 int,
    p_albañil int
)
RETURNS TABLE (
    nombre varchar,
    apellido varchar,
    id_obra int,
    nombre_constructor varchar,
    apellido_constructor varchar
) AS
    $$
        BEGIN
            RETURN QUERY
            SELECT p_alb.nombre, p_alb.apellido, pa.id_obra, p_cons.nombre, p_cons.apellido
            FROM participa pa
            JOIN unc_46900721.obra o on pa.id_obra = o.id_obra
            JOIN persona p_alb ON p_alb.dni = pa.dni_albanil
            JOIN persona p_cons ON p_cons.dni = pa.dni_const
            WHERE p_albañil = pa.dni_albanil
            AND o.anio_inicio >= p_anio1
            AND (o.anio_fin <= p_anio2 OR o.anio_fin IS NULL);
        END;
    $$
language 'plpgsql';