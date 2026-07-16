-- Tabla LOCATARIO (Para reemplazar al Cliente)
CREATE TABLE LOCATARIO (
    id_locatario INT NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    tipo_licencia VARCHAR(20) NOT NULL,
    deuda_total NUMERIC(10, 2) NOT NULL DEFAULT 0,
    CONSTRAINT PK_LOCATARIO PRIMARY KEY (id_locatario)
);

-- Tabla RODADO (Para reemplazar al Vehiculo)
CREATE TABLE RODADO (
    id_rodado INT NOT NULL,
    patente VARCHAR(15) NOT NULL,
    categoria VARCHAR(20) NOT NULL, -- 'Standard', 'Premium', 'Utilitario'
    en_reparacion BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT PK_RODADO PRIMARY KEY (id_rodado)
);

-- Tabla RESERVA (Para reemplazar al Alquiler)
CREATE TABLE RESERVA (
    id_reserva INT NOT NULL,
    id_locatario INT NOT NULL,
    id_rodado INT NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin_estimada DATE NOT NULL,
    estado CHAR(1) NOT NULL, -- 'A' = Activa, 'F' = Finalizada
    CONSTRAINT PK_RESERVA PRIMARY KEY (id_reserva),
    CONSTRAINT FK_RESERVA_LOCATARIO FOREIGN KEY (id_locatario)
        REFERENCES LOCATARIO (id_locatario),
    CONSTRAINT FK_RESERVA_RODADO FOREIGN KEY (id_rodado)
        REFERENCES RODADO (id_rodado)
);

