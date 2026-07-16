--3) Para el esquema dado, se ha creado la tabla productos_cliente donde se requiere registrar la siguiente
--información para todos los clientes que están registrados en la base:
--id_cliente, nombre, apellido, email, cantidad_productos, fecha_ultimo_pedido
--donde, para cada cliente:
--      - cantidad_productos corresponde a la cantidad de productos pedidos.
--      - fecha_ultimo_pedido es la fecha correspondiente al último pedido.

--Nota: en caso que un cliente no registre pedidos, se deberá indicar apropiadamente.

--a) Implemente el método más adecuado en PostgreSQL que permita completar dicha tabla con la información
--de todos los clientes a partir de los datos existentes en la base. Explique su solución e incluya la sentencia que
--debería utilizar un usuario para la ejecución del mismo.
--Nota: no puede utilizar sentencias de bucle (for, loop, etc.) para resolverlo.

INSERT INTO productos_cliente (id_cliente, nombre, apellido, email, cantidad_productos, fecha_ultimo_pedido)
SELECT c.id_cliente, c.nombre, c.apellido, c.email, COALESCE(SUM(dp.cantidad),0) AS cantidad_productos, MAX (pe.fecha) AS fecha_ultimo_pedido
FROM cliente c
LEFT JOIN direccion_entrega de ON c.id_cliente = de.cliente_id
LEFT JOIN pedido pe ON de.id_direccion = pe.id_direccion
LEFT JOIN detalle_pedido dp ON pe.id_pedido = dp.id_pedido
GROUP BY c.id_cliente, c.nombre, c.apellido, c.email;

--3.b) Indique y justifique todos los eventos críticos necesarios para mantener los datos actualizados en la tabla
--     productos_cliente cuando se produzcan actualizaciones en la base. Incluya la declaración de los triggers
--     correspondientes en PostgreSQL y escriba la implementación de la/s función/es requerida/s para operaciones
--     de insert.

CREATE OR REPLACE FUNCTION fn_insertar_detalle()
RETURNS TRIGGER AS
    $$
        DECLARE
            v_id_cliente int;
        BEGIN
            SELECT d.cliente_id INTO v_id_cliente
            FROM pedido pe
            JOIN direccion_entrega d ON pe.id_direccion = d.id_direccion
            WHERE NEW.id_pedido = pe.id_pedido;
            UPDATE productos_cliente
            SET cantidad_productos = cantidad_productos + NEW.cantidad
            WHERE v_id_cliente = id_cliente;
            RETURN NEW;
        END;
    $$
language 'plpgsql';

CREATE OR REPLACE FUNCTION fn_insertar_cliente()
RETURNS TRIGGER AS
    $$
        BEGIN
            INSERT INTO productos_cliente (id_cliente, nombre, apellido, email, cantidad_productos, fecha_ultimo_pedido)
            VALUES (NEW.id_cliente, NEW.nombre, NEW.apellido, NEW.email, 0, NULL);
            RETURN NEW;
        end;
    $$
LANGUAGE 'plpgsql';

CREATE OR REPLACE FUNCTION fn_insertar_pedido()
RETURNS TRIGGER AS
    $$
        DECLARE
            v_id_cliente INT;
        BEGIN
            SELECT cliente_id INTO v_id_cliente
            FROM direccion_entrega WHERE id_direccion = NEW.id_direccion;
            UPDATE productos_cliente
            SET fecha_ultimo_pedido = NEW.fecha
            WHERE id_cliente = v_id_cliente;
            RETURN NEW;
        END;
    $$
language 'plpgsql';

CREATE TRIGGER tr_insertar_detalle
AFTER INSERT ON detalle_pedido
FOR EACH ROW
EXECUTE FUNCTION fn_insertar_detalle();

CREATE TRIGGER tr_insertar_cliente
AFTER INSERT ON cliente
FOR EACH ROW
EXECUTE FUNCTION fn_insertar_cliente();

CREATE TRIGGER tr_insertar_pedido
AFTER INSERT ON pedido
FOR EACH ROW
EXECUTE FUNCTION fn_insertar_pedido();



