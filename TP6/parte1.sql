--EJERCICIO 1
--C)Cada palabra clave puede aparecer como máximo en 5 artículos.
CREATE OR REPLACE FUNCTION FN_MAXIMO_PALABRAS RETURNS
Trigger AS $$
BEGIN
    IF (SELECT COUNT(*)
        FROM p5p2e3_contiene
        WHERE cod_palabra = NEW.cod_palabra
        AND idioma = NEW.idioma) > 4 THEN
        RAISE EXCEPTION '% Supera la cant de palabras claves en el articulo',
        NEW.cod_palabra;
    END IF;
RETURN NEW;
END
$$ LANGUAGE 'plpgsql';

CREATE TRIGGER TR_MAXIMO_PALABRAS_CLAVE
BEFORE INSERT OR UPDATE OF cod_palabra, idioma
ON p5p2e3_contiene
FOR EACH ROW
EXECUTE FUNCTION FN_MAXIMO_PALABRAS();

--D) Sólo los autores argentinos pueden publicar artículos que contengan más de 10 palabras
--claves, pero con un tope de 15 palabras, el resto de los autores sólo pueden publicar
--artículos que contengan hasta 10 palabras claves.
CREATE OR REPLACE FUNCTION FN_TOPE_PALABRAS_CLAVES_CONTIENE RETURNS
TRIGGER AS $$
DECLARE
    cant INT;
    nac varchar;
BEGIN
        SELECT count(*) INTO cant
        FROM unc_46900721.p5p2e3_contiene
        WHERE id_articulo = NEW.id_articulo;
        SELECT p5p2e3_articulo.nacionalidad INTO nac
        FROM p5p2e3_articulo
        WHERE id_articulo = NEW.id_articulo;
            IF ((nac='ARG' AND cant>5) OR (nac!='ARG' AND cant>3))
            THEN
                RAISE EXCEPTION 'ERROR, muchas palabras!';
        END IF;
        RETURN NEW;

END;
$$ LANGUAGE 'plpgsql';

CREATE TRIGGER TR_TOPE_PALABRAS_CLAVE
BEFORE INSERT OR UPDATE OF id_articulo
ON p5p2e3_contiene
FOR EACH ROW
EXECUTE FUNCTION FN_TOPE_PALABRAS_CLAVES_CONTIENE();

CREATE OR REPLACE FUNCTION FN_TOPE_PALABRAS_CLAVES_ARTICULO
RETURNS TRIGGER AS $$
    DECLARE
        cant integer;
    BEGIN
        SELECT count(*) into cant
        FROM p5p2e3_contiene
        WHERE id_articulo = NEW.id_articulo;
        IF ((NEW.nacionalidad = 'ARG' AND cant > 5) OR (NEW.nacionalidad != 'ARG' AND cant > 3))
            THEN
                RAISE EXCEPTION 'ERROR, muchas palabras';
        end if;
        RETURN NEW;
    end
    $$
language 'plpgsql';

CREATE TRIGGER TR_TOPE_PALABRAS_CLAVE_ART
BEFORE UPDATE OF nacionalidad ON p5p2e3_articulo
FOR EACH ROW
EXECUTE FUNCTION FN_TOPE_PALABRAS_CLAVES_ARTICULO();

--EJERCICIO 2
--C) Agregue dos atributos de tipo fecha a las tablas Imagen_medica y Procesamiento, una indica la fecha de la imagen y la otra la fecha de procesamiento de la imagen y controle que la segunda no sea menor que la primera.
CREATE OR REPLACE FUNCTION fn_fecha_procesamiento()
RETURNS TRIGGER AS $$
    DECLARE
        fecha date;
    BEGIN
        SELECT fecha_img INTO fecha
        FROM p5p2e4_imagen_medica
        WHERE id_imagen = NEW.id_imagen AND id_paciente = NEW.id_paciente;
        IF (NEW.fecha_procesamiento_img < fecha)
        THEN
            RAISE EXCEPTION 'La fecha del procesamiento debe ser mayor a la fecha de imagen';
        END IF;
        RETURN NEW;
    end
    $$
language 'plpgsql';

CREATE TRIGGER tr_fecha_procesamiento
BEFORE INSERT OR UPDATE OF fecha_procesamiento_img, id_imagen, id_paciente
ON p5p2e4_procesamiento
FOR EACH ROW EXECUTE PROCEDURE fn_fecha_procesamiento();

CREATE OR REPLACE FUNCTION fn_fecha_imagen_medica()
RETURNS TRIGGER AS
$$
DECLARE
    fecha_proc date;
    begin
        SELECT fecha_procesamiento_img INTO fecha_proc
        FROM p5p2e4_procesamiento
        WHERE id_imagen = NEW.id_imagen AND id_paciente = NEW.id_paciente;
        IF (fecha_proc < NEW.fecha_img)
        THEN
            RAISE EXCEPTION 'La fecha de procesamiento debe ser mayor a la fecha de imagen';
        end if;
        RETURN NEW;
    end
    $$
language 'plpgsql';

CREATE TRIGGER tr_fecha_imagen_medica
BEFORE UPDATE OF fecha_img
ON p5p2e4_imagen_medica
FOR EACH ROW EXECUTE PROCEDURE fn_fecha_imagen_medica();

--EJERCICIO 4
CREATE TABLE Pelicula AS
SELECT * FROM unc_esq_peliculas.pelicula;

CREATE TABLE estadistica AS
SELECT genero, COUNT(*) total_peliculas, count (distinct idioma) cantidad_idiomas FROM Pelicula GROUP BY genero;

--Cree un trigger que cada vez que se realice una modificación en la tabla película (la creada en su esquema) tiene que actualizar la tabla estadística.No se olvide de identificar:
--i) la granularidad del trigger.
--ii) Eventos ante los cuales se debe disparar.
--iii) Analice si conviene modificar por cada operación de actualización o reconstruirla de cero.

--i)FOR EACH STATEMENT

CREATE OR REPLACE FUNCTION fn_actualizar_estadisticas()
RETURNS TRIGGER AS
    $$
        BEGIN
            DELETE FROM estadistica;
            INSERT INTO estadistica (genero, total_peliculas, cantidad_idiomas)
            SELECT genero, COUNT(*) AS total_peliculas, count (distinct idioma) AS cantidad_idiomas
            FROM Pelicula
            GROUP BY genero;
            RETURN NULL;
        END;
    $$
language 'plpgsql';

CREATE TRIGGER tr_actualizar_estadisticas
AFTER INSERT OR DELETE OR UPDATE OF genero, idioma
ON Pelicula
FOR EACH STATEMENT
EXECUTE PROCEDURE fn_actualizar_estadisticas();

