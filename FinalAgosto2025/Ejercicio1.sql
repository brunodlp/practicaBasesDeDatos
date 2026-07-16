
-- tables
-- Table: CATEGORIA
CREATE TABLE CATEGORIA (
    id_tipo_cat int  NOT NULL,
    id_categoria int  NOT NULL,
    nombre varchar(100)  NOT NULL,
    descripcion text  NULL,
    CONSTRAINT Categorias_pk PRIMARY KEY (id_categoria,id_tipo_cat)
);

-- Table: CLIENTE
CREATE TABLE CLIENTE (
    id_cliente int  NOT NULL,
    nombre varchar(100)  NOT NULL,
    apellido varchar(100)  NOT NULL,
    email varchar(100)  NOT NULL,
    telefono varchar(20)  NULL,
    CONSTRAINT Clientes_pk PRIMARY KEY (id_cliente)
);

-- Table: DETALLE_PEDIDO
CREATE TABLE DETALLE_PEDIDO (
    id_producto int  NOT NULL,
    id_pedido int  NOT NULL,
    cantidad int  NOT NULL,
    precio_unitario decimal(10,2)  NOT NULL,
    CONSTRAINT DetallePedido_pk PRIMARY KEY (id_producto,id_pedido)
);

-- Table: DIRECCION_ENTREGA
CREATE TABLE DIRECCION_ENTREGA (
    id_direccion int  NOT NULL,
    cliente_id int  NOT NULL,
    direccion varchar(255)  NULL,
    ciudad varchar(100)  NULL,
    cp varchar(10)  NULL,
    CONSTRAINT DireccionesEntrega_pk PRIMARY KEY (id_direccion)
);

-- Table: HISTORIAL_CAMBIO_ESTADO
CREATE TABLE HISTORIAL_CAMBIO_ESTADO (
    id_historial int  NOT NULL,
    pedido_id int  NOT NULL,
    fecha date  NOT NULL,
    estado_anterior varchar(50)  NOT NULL,
    estado_nuevo varchar(50)  NOT NULL,
    CONSTRAINT HistorialCambiosEstado_pk PRIMARY KEY (id_historial)
);

-- Table: PEDIDO
CREATE TABLE PEDIDO (
    id_pedido int  NOT NULL,
    fecha date  NOT NULL,
    estado varchar(50)  NOT NULL,
    id_direccion int  NOT NULL,
    CONSTRAINT Pedidos_pk PRIMARY KEY (id_pedido)
);

-- Table: PRODUCTO
CREATE TABLE PRODUCTO (
    id_producto int  NOT NULL,
    nombre varchar(100)  NOT NULL,
    precio decimal(10,2)  NOT NULL,
    stock int  NOT NULL,
    id_proveedor int  NOT NULL,
    id_tipo_cat int  NULL,
    id_categoria int  NULL,
    CONSTRAINT Productos_pk PRIMARY KEY (id_producto)
);

-- Table: PROVEEDOR
CREATE TABLE PROVEEDOR (
    id_proveedor int  NOT NULL,
    nombre varchar(100)  NOT NULL,
    email varchar(100)  NOT NULL,
    telefono varchar(20)  NOT NULL,
    CONSTRAINT Proveedores_pk PRIMARY KEY (id_proveedor)
);

-- Table: TIPO_CATEGORIA
CREATE TABLE TIPO_CATEGORIA (
    id_tipo_cat int  NOT NULL,
    nombre_tipo_cat varchar(120)  NOT NULL,
    CONSTRAINT TIPO_CATEGORIA_pk PRIMARY KEY (id_tipo_cat)
);

-- foreign keys
-- Reference: CATEGORIA_TIPO_CATEGORIA (table: CATEGORIA)
ALTER TABLE CATEGORIA ADD CONSTRAINT CATEGORIA_TIPO_CATEGORIA
    FOREIGN KEY (id_tipo_cat)
    REFERENCES TIPO_CATEGORIA (id_tipo_cat)
    NOT DEFERRABLE
    INITIALLY IMMEDIATE
;

-- Reference: DetallePedido_Pedidos (table: DETALLE_PEDIDO)
ALTER TABLE DETALLE_PEDIDO ADD CONSTRAINT DetallePedido_Pedidos
    FOREIGN KEY (id_pedido)
    REFERENCES PEDIDO (id_pedido)
    NOT DEFERRABLE
    INITIALLY IMMEDIATE
;

-- Reference: DetallePedido_Productos (table: DETALLE_PEDIDO)
ALTER TABLE DETALLE_PEDIDO ADD CONSTRAINT DetallePedido_Productos
    FOREIGN KEY (id_producto)
    REFERENCES PRODUCTO (id_producto)
    NOT DEFERRABLE
    INITIALLY IMMEDIATE
;

-- Reference: FK_1 (table: PRODUCTO)
ALTER TABLE PRODUCTO ADD CONSTRAINT FK_1
    FOREIGN KEY (id_proveedor)
    REFERENCES PROVEEDOR (id_proveedor)
    NOT DEFERRABLE
    INITIALLY IMMEDIATE
;

-- Reference: FK_5 (table: DIRECCION_ENTREGA)
ALTER TABLE DIRECCION_ENTREGA ADD CONSTRAINT FK_5
    FOREIGN KEY (cliente_id)
    REFERENCES CLIENTE (id_cliente)
    NOT DEFERRABLE
    INITIALLY IMMEDIATE
;

-- Reference: FK_6 (table: HISTORIAL_CAMBIO_ESTADO)
ALTER TABLE HISTORIAL_CAMBIO_ESTADO ADD CONSTRAINT FK_6
    FOREIGN KEY (pedido_id)
    REFERENCES PEDIDO (id_pedido)
    NOT DEFERRABLE
    INITIALLY IMMEDIATE
;

-- Reference: PEDIDO_DIRECCION_ENTREGA (table: PEDIDO)
ALTER TABLE PEDIDO ADD CONSTRAINT PEDIDO_DIRECCION_ENTREGA
    FOREIGN KEY (id_direccion)
    REFERENCES DIRECCION_ENTREGA (id_direccion)
    NOT DEFERRABLE
    INITIALLY IMMEDIATE
;

-- Reference: PRODUCTO_CATEGORIA (table: PRODUCTO)
ALTER TABLE PRODUCTO ADD CONSTRAINT PRODUCTO_CATEGORIA
    FOREIGN KEY (id_categoria, id_tipo_cat)
    REFERENCES CATEGORIA (id_categoria, id_tipo_cat)
    NOT DEFERRABLE
    INITIALLY IMMEDIATE
;

-- End of file.

--1.b) En el esquema dado se requiere incorporar la siguiente restricción según SQL estándar utilizando el recurso
--declarativo más restrictivo posible (a nivel de atributo, de tupla, de tabla o general) y utilizando sólo las
--tablas/atributos necesarios.
--La fecha en el historial de cambios debe ser posterior o igual a la del pedido
--Resuelva según lo solicitado y justifique el tipo de chequeo utilizado.

CREATE ASSERTION ck_fecha_posterior CHECK (
       NOT EXISTS (
       SELECT 1 FROM historial_cambio_estado h
        JOIN pedido p ON h.id_pedido = p.id_pedido
        WHERE h.fecha < p.fecha;
       )
);



