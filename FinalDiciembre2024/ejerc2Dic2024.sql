CREATE VIEW Vista_Libros_Cuero AS
SELECT l.ISBN, t.titulo, l.id_editorial, l.edicion, l.anio_copyright
FROM libro l JOIN titulo t ON l.nro_trabajo = t.nro_trabajo
WHERE l.encuadernacion = 'cuero';

--No es actualizable ya que participa mas de 1 tabla. Pero se puede hacer actualizable mediante triggers especificos
