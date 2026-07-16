--Considere las siguientes restricciones sobre el esquema dado debidas a políticas de la institución:

--A- Al menos el 50% de las camas de cada área deben tener lugar para acompañante.
--B- Los pacientes de la obra social PAMI deben tener un médico de cabecera.
--C- El médico asignado a una internación debe tener la misma especialidad que el médico responsable del
--área correspondiente.

--Para cada una de las condiciones anteriores:

--2.a) plantee la implementación completa en SQL estándar, mediante el recurso declarativo más restrictivo
--posible (justifique su elección).

--A: Interviene la tabla habitacion --> ALTER TABLE

ALTER TABLE habitacion ADD CONSTRAINT ck_lugar_acompañante
CHECK (
    NOT EXISTS(
        SELECT 1 FROM habitacion h1
        WHERE acompaniante IS TRUE
        GROUP BY id_area
        HAVING COUNT(*) < 0.5 * (SELECT COUNT(*)
            FROM habitacion h2
            WHERE h2.id_area = h1.id_area
            GROUP BY id_area))
    );


--B:Interviene la tabla paciente --> ALTER TABLE
ALTER TABLE paciente ADD CONSTRAINT ck_pami
CHECK (
        (obra_social <> 'PAMI' OR obra_social IS NULL)
        OR (matr_med_cabecera IS NOT NULL)
    );

--C: ASSERTION porque involucra 2 o mas tablas

CREATE ASSERTION as_especialidad CHECK (
       NOT EXISTS (
        SELECT 1 FROM internacion i
        JOIN medico m ON i.matr_med_asignado = m.nro_matricula and i.tipo_matr_med_asig = m.tipo_matricula
        JOIN area a ON m.nro_matricula = a.matr_medico_resp and m.tipo_matricula = a.tipo_matr_medico_resp
        JOIN medico m_jefe ON a.matr_medico_resp = m_jefe.nro_matricula AND a.tipo_matr_medico_resp = m_jefe.tipo_matricula
        WHERE m.especialidad <> m_jefe.especialidad
       )
);

--2.b) para aquellas restricciones que no puedan incorporarse en PostgreSQL según lo implementado en 2.a),
--indique y justifique cada uno de los eventos críticos que deben ser chequeados y provea las declaraciones de
--los triggers correspondientes.

CREATE OR REPLACE FUNCTION fn_especialidad ()
RETURNS TRIGGER AS
    $$
        DECLARE
            v_especialidad_jefe varchar;
            v_especialidad_asignado varchar;
        BEGIN
            IF TG_TABLE_NAME = 'internacion' THEN
                SELECT m.especialidad INTO v_especialidad_jefe
                FROM area a
                JOIN medico m ON a.matr_medico_resp = m.nro_matricula and a.tipo_matr_medico_resp = m.tipo_matricula
                WHERE a.id_area = NEW.id_area;
                SELECT m.especialidad INTO v_especialidad_asignado
                FROM medico m
                WHERE m.nro_matricula = NEW.nro_matricula;
                IF v_especialidad_jefe <> v_especialidad_asignado THEN
                    RAISE EXCEPTION 'Las especialidades son diferentes!';
                end if;
            end if;
            IF TG_TABLE_NAME = 'area' THEN
                IF EXISTS(
                    SELECT 1 FROM internacion i
                    JOIN medico m_asig ON i.matr_med_asignado = m.nro_matricula and i.tipo_matr_med_asig = m.tipo_matricula
                    JOIN medico m_jefe_nuevo ON NEW.matr_medico_resp = m_jefe_nuevo.nro_matricula AND NEW.tipo_matr_medico_resp = m_jefe_nuevo.tipo_matricula
                    WHERE i.id_area = NEW.id_area AND m_asig.especialidad <> m_jefe_nuevo.especialidad
                    ) THEN
                    RAISE EXCEPTION 'No se puede cambiar el jefe del area: Hay internaciones activas con medicos de otra especialidad';
                end if;
            end if;
            IF TG_TABLE_NAME = 'medico' THEN
                IF EXISTS (
                    SELECT 1
                    FROM INTERNACION i
                    JOIN AREA a ON i.id_area = a.id_area
                    JOIN MEDICO m_jefe ON a.matr_medico_resp = m_jefe.nro_matricula
                        AND a.tipo_matr_medico_resp = m_jefe.tipo_matricula
                    WHERE i.matr_med_asignado = NEW.nro_matricula
                      AND i.tipo_matr_med_asig = NEW.tipo_matricula
                      AND m_jefe.especialidad <> NEW.especialidad
                ) THEN
                    RAISE EXCEPTION 'El médico tiene internaciones asignadas en áreas de otra especialidad.';
                END IF;

    -- Sub-Caso B: ¿Este médico es JEFE de algún área con internaciones de otra especialidad?[cite: 1]
                IF EXISTS (
                    SELECT 1
                    FROM AREA a
                    JOIN INTERNACION i ON a.id_area = i.id_area
                    JOIN MEDICO m_asig ON i.matr_med_asignado = m_asig.nro_matricula
                        AND i.tipo_matr_med_asig = m_asig.tipo_matricula
                    WHERE a.matr_medico_resp = NEW.nro_matricula
                      AND a.tipo_matr_medico_resp = NEW.tipo_matricula
                      AND m_asig.especialidad <> NEW.especialidad
                ) THEN
                    RAISE EXCEPTION 'El médico es Jefe de un Área que tiene internaciones con médicos de otra especialidad.';
                END IF;
            end if;
            RETURN NEW;
        END
    $$
language 'plpgsql';

-- 1. Trigger en INTERNACION
CREATE TRIGGER tr_val_c_internacion
BEFORE INSERT OR UPDATE OF matr_med_asignado, tipo_matr_med_asig, id_area
ON INTERNACION
FOR EACH ROW EXECUTE FUNCTION fn_especialidad();
-- 2. Trigger en AREA
CREATE TRIGGER tr_val_c_area
BEFORE UPDATE OF matr_medico_resp, tipo_matr_medico_resp
ON AREA
FOR EACH ROW EXECUTE FUNCTION fn_especialidad();
-- 3. Trigger en MEDICO
CREATE TRIGGER tr_val_c_medico
BEFORE UPDATE OF especialidad
ON MEDICO
FOR EACH ROW EXECUTE FUNCTION fn_especialidad();



