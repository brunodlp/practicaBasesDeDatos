--Considere que se ha planteado la siguiente consulta sobre el esquema de Películas (unc_esq_peliculas) a fin de
--recuperar la información sobre las películas en idioma Italiano incluidas en alguna entrega de distribuidores
--nacionales.

SELECT *
FROM pelicula p JOIN unc_esq_peliculas.renglon_entrega re ON (p.codigo_pelicula =re.codigo_pelicula)
JOIN unc_esq_peliculas.entrega e ON (e.nro_entrega = re.nro_entrega)
JOIN unc_esq_peliculas.video v ON e.id_video = v.id_video
JOIN unc_esq_peliculas.distribuidor d ON (d.id_distribuidor =e.id_distribuidor)
JOIN unc_esq_peliculas.nacional n ON (n.id_distribuidor = d.id_distribuidor)
WHERE d.tipo = 'N' and p.idioma = 'Italiano';

--Analice si la consulta permite responder a lo solicitado y si representa una consulta optimizada o no. Si su
--respuesta es SÍ, justifique por qué, de lo contrario reescriba la consulta justificando las estrategias consideradas
--para su optimización.

--No esta optimizada ya que hay JOINs de mas, como Nacional y Video
SELECT p.* FROM unc_esq_peliculas.pelicula p
JOIN unc_esq_peliculas.renglon_entrega re ON p.codigo_pelicula = re.codigo_pelicula
JOIN unc_esq_peliculas.entrega e ON e.nro_entrega = re.nro_entrega
JOIN unc_esq_peliculas.distribuidor d ON d.id_distribuidor = e.id_distribuidor
WHERE d.tipo = 'N' AND p.idioma = 'Italiano';

--MAS OPTIMIZADA, NOTA 10
--SE FILTRA ANTES LAS PELICULAS EN ITALIANO Y LOS DISTRIBUIDORES NACIONALES PARA NO BUSCAR REGISTROS AL DOPE
SELECT p.*
FROM
    (SELECT * FROM unc_esq_peliculas.pelicula WHERE idioma = 'Italiano') p
    JOIN unc_esq_peliculas.renglon_entrega re ON p.codigo_pelicula = re.codigo_pelicula
    JOIN unc_esq_peliculas.entrega e ON e.nro_entrega = re.nro_entrega
    JOIN (SELECT * FROM unc_esq_peliculas.distribuidor WHERE tipo = 'N') d ON d.id_distribuidor = e.id_distribuidor;
