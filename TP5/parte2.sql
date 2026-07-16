--1a) No puede haber voluntarios de más de 70 años. Aquí como la edad es un dato que
-- depende de la fecha actual lo deberíamos controlar de otra manera.
-- A.Bis - Controlar que los voluntarios deben ser mayores a 18 años.
ALTER TABLE unc_46900721.tp5_p2_voluntario_voluntario ADD CONSTRAINT check_edad
CHECK (
    fecha_nacimiento <= (CURRENT_DATE - INTERVAL '18 years')
    );


-- 1B). Ningún voluntario puede aportar más horas que las de su coordinador.
-- No se puede probar ya que PostgreSQL no soporta ASSERTION, entonces hay que crear un trigger
-- Atributos: id_voluntario, id_coordinador, horas_aportadas
CREATE ASSERTION ck_horas_coordinador CHECK (
       NOT EXISTS (
        SELECT 1 FROM unc_46900721.tp5_p2_voluntario_voluntario v
        JOIN unc_46900721.tp5_p2_voluntario_voluntario c ON v.id_coordinador = c.nro_voluntario
        WHERE v.horas_aportadas > c.horas_aportadas
       )
);

-- 1C. Las horas aportadas por los voluntarios deben estar dentro de los valores máximos y
-- mínimos consignados en la tarea.
-- ASSERTION ya que involucra 2 tablas
-- atributos involucrados: id_tarea, horas_aportadas, min_horas, max_horas
CREATE ASSERTION ck_horas_entre_valores CHECK (
       NOT EXISTS (
            SELECT 1 FROM unc_46900721.tp5_p2_voluntario_voluntario v
            JOIN unc_46900721.tp5_p2_voluntario_tarea t ON v.id_tarea = t.id_tarea
            WHERE v.horas_aportadas NOT BETWEEN t.min_horas AND t.max_horas
       )
)

--1D. Todos los voluntarios deben realizar la misma tarea que su coordinador.
CREATE ASSERTION ck_misma_tarea CHECK (
       NOT EXISTS (
        SELECT 1 FROM unc_46900721.tp5_p2_voluntario_voluntario v
        JOIN unc_46900721.tp5_p2_voluntario_voluntario c ON v.id_coordinador = c.nro_voluntario
        WHERE v.id_tarea <> c.id_tarea
       )
);

--1E. Los voluntarios no pueden cambiar de institución más de tres veces al año.
CREATE ASSERTION cambio_institucion CHECK (
       NOT EXISTS (
            SELECT 1 FROM unc_46900721.tp5_p2_voluntario_historico h
            GROUP BY h.nro_voluntario, extract(YEAR FROM fecha_fin)
            HAVING COUNT(h.id_institucion) > 3
       )
);

--1F. En el histórico, la fecha de inicio debe ser siempre menor que la fecha de finalización.
ALTER TABLE unc_46900721.tp5_p2_voluntario_historico
ADD CONSTRAINT ck_historico
CHECK (fecha_inicio < fecha_fin);

--prueba
INSERT INTO unc_46900721.tp5_p2_voluntario_historico
(nro_voluntario, fecha_inicio, fecha_fin, id_tarea, id_institucion)
VALUES
(1, '2026-07-04', '2025-01-01', 'T001', 10);

--EJERCICIO 2 ES IGUAL PERO CON ESQUEMAS DE PELICULAS

--EJERCICIO 3
-- tables
-- Table: P5P2E3_ARTICULO
CREATE TABLE P5P2E3_ARTICULO (
    id_articulo int  NOT NULL,
    titulo varchar(120)  NOT NULL,
    autor varchar(30)  NOT NULL,
    fecha_publicacion date  NOT NULL,
    nacionalidad varchar(15)  NOT NULL,
    CONSTRAINT AK_P5P1E1_ARTICULO UNIQUE (titulo) NOT DEFERRABLE  INITIALLY IMMEDIATE,
    CONSTRAINT PK_P5P2E3_ARTICULO PRIMARY KEY (id_articulo)
);

-- Table: P5P2E3_CONTIENE
CREATE TABLE P5P2E3_CONTIENE (
    id_articulo int  NOT NULL,
    idioma char(2)  NOT NULL,
    cod_palabra int  NOT NULL,
    CONSTRAINT PK_P5P2E3_CONTIENE PRIMARY KEY (id_articulo,idioma,cod_palabra)
);

-- Table: P5P2E3_PALABRA
CREATE TABLE P5P2E3_PALABRA (
    idioma char(2)  NOT NULL,
    cod_palabra int  NOT NULL,
    descripcion varchar(25)  NOT NULL,
    CONSTRAINT PK_P5P2E3_PALABRA PRIMARY KEY (idioma,cod_palabra)
);

-- foreign keys
-- Reference: FK_P5P2E3_CONTIENE_ARTICULO (table: P5P2E3_CONTIENE)
ALTER TABLE P5P2E3_CONTIENE ADD CONSTRAINT FK_P5P2E3_CONTIENE_ARTICULO
    FOREIGN KEY (id_articulo)
    REFERENCES P5P2E3_ARTICULO (id_articulo)
    NOT DEFERRABLE
    INITIALLY IMMEDIATE
;

-- Reference: FK_P5P2E3_CONTIENE_PALABRA (table: P5P2E3_CONTIENE)
ALTER TABLE P5P2E3_CONTIENE ADD CONSTRAINT FK_P5P2E3_CONTIENE_PALABRA
    FOREIGN KEY (idioma, cod_palabra)
    REFERENCES P5P2E3_PALABRA (idioma, cod_palabra)
    NOT DEFERRABLE
    INITIALLY IMMEDIATE
;

-- End of file.
--3A. Controlar que las nacionalidades sean Argentina; Español; Inglés; Alemán; o Chilena.
ALTER TABLE unc_46900721.p5p2e3_articulo
ADD CONSTRAINT ck_nacionalidad
CHECK (nacionalidad in ('Argentina', 'Español', 'Inglés', 'Alemán', 'Chilena'));

--3C. Cada palabra clave puede aparecer como máximo en 5 artículos.
ALTER TABLE unc_46900721.p5p2e3_contiene
ADD CONSTRAINT ck_max_articulos
CHECK ( NOT EXISTS(
    SELECT 1 FROM p5p2e3_contiene
    GROUP BY idioma, id_articulo
    HAVING count(id_articulo) > 5
) );

--3D. Sólo los autores argentinos pueden publicar artículos que contengan más de 10 palabras
--claves, pero con un tope de 15 palabras, el resto de los autores sólo pueden publicar
--artículos que contengan hasta 10 palabras claves.
CREATE ASSERTION chk_limites_palabras CHECK (
    NOT EXISTS (
        SELECT 1
        FROM P5P2E3_ARTICULO a
        JOIN P5P2E3_CONTIENE c ON a.id_articulo = c.id_articulo
        GROUP BY a.id_articulo, a.nacionalidad
        HAVING (a.nacionalidad = 'Argentina' AND COUNT(c.cod_palabra) > 15)
            OR (a.nacionalidad != 'Argentina' AND COUNT(c.cod_palabra) > 10)
    )
);

--4
-- tables
-- Table: P5P2E4_ALGORITMO
CREATE TABLE P5P2E4_ALGORITMO (
    id_algoritmo int  NOT NULL,
    nombre_metadata varchar(40)  NOT NULL,
    descripcion varchar(256)  NOT NULL,
    costo_computacional varchar(15)  NOT NULL,
    CONSTRAINT PK_P5P2E4_ALGORITMO PRIMARY KEY (id_algoritmo)
);

-- Table: P5P2E4_IMAGEN_MEDICA
CREATE TABLE P5P2E4_IMAGEN_MEDICA (
    id_paciente int  NOT NULL,
    id_imagen int  NOT NULL,
    modalidad varchar(80)  NOT NULL,
    descripcion varchar(180)  NOT NULL,
    descripcion_breve varchar(80)  NULL,
    CONSTRAINT PK_P5P2E4_IMAGEN_MEDICA PRIMARY KEY (id_paciente,id_imagen)
);

-- Table: P5P2E4_PACIENTE
CREATE TABLE P5P2E4_PACIENTE (
    id_paciente int  NOT NULL,
    apellido varchar(80)  NOT NULL,
    nombre varchar(80)  NOT NULL,
    domicilio varchar(120)  NOT NULL,
    fecha_nacimiento date  NOT NULL,
    CONSTRAINT PK_P5P2E4_PACIENTE PRIMARY KEY (id_paciente)
);

-- Table: P5P2E4_PROCESAMIENTO
CREATE TABLE P5P2E4_PROCESAMIENTO (
    id_algoritmo int  NOT NULL,
    id_paciente int  NOT NULL,
    id_imagen int  NOT NULL,
    nro_secuencia int  NOT NULL,
    parametro decimal(15,3)  NOT NULL,
    CONSTRAINT PK_P5P2E4_PROCESAMIENTO PRIMARY KEY (id_algoritmo,id_paciente,id_imagen,nro_secuencia)
);

-- foreign keys
-- Reference: FK_P5P2E4_IMAGEN_MEDICA_PACIENTE (table: P5P2E4_IMAGEN_MEDICA)
ALTER TABLE P5P2E4_IMAGEN_MEDICA ADD CONSTRAINT FK_P5P2E4_IMAGEN_MEDICA_PACIENTE
    FOREIGN KEY (id_paciente)
    REFERENCES P5P2E4_PACIENTE (id_paciente)
    NOT DEFERRABLE
    INITIALLY IMMEDIATE
;

-- Reference: FK_P5P2E4_PROCESAMIENTO_ALGORITMO (table: P5P2E4_PROCESAMIENTO)
ALTER TABLE P5P2E4_PROCESAMIENTO ADD CONSTRAINT FK_P5P2E4_PROCESAMIENTO_ALGORITMO
    FOREIGN KEY (id_algoritmo)
    REFERENCES P5P2E4_ALGORITMO (id_algoritmo)
    NOT DEFERRABLE
    INITIALLY IMMEDIATE
;

-- Reference: FK_P5P2E4_PROCESAMIENTO_IMAGEN_MEDICA (table: P5P2E4_PROCESAMIENTO)
ALTER TABLE P5P2E4_PROCESAMIENTO ADD CONSTRAINT FK_P5P2E4_PROCESAMIENTO_IMAGEN_MEDICA
    FOREIGN KEY (id_paciente, id_imagen)
    REFERENCES P5P2E4_IMAGEN_MEDICA (id_paciente, id_imagen)
    NOT DEFERRABLE
    INITIALLY IMMEDIATE
;

ALTER TABLE p5p2e4_imagen_medica ADD COLUMN fecha_img date;
ALTER TABLE p5p2e4_procesamiento ADD COLUMN fecha_procesamiento_img date;

CREATE ASSERTION ck_fecha_imagen CHECK(
       NOT EXISTS(
        SELECT 1 FROM p5p2e4_imagen_medica i
        JOIN p5p2e4_procesamiento p ON i.id_imagen = p.id_imagen
        WHERE p.fecha_procesamiento_img < i.fecha_img;
       )
);

