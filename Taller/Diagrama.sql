-- =====================================
-- TABLAS BASE
-- =====================================

CREATE TABLE tipo_vehiculo (
    id_tipo SERIAL PRIMARY KEY,
    nombre VARCHAR(50) UNIQUE NOT NULL,
    tarifa_hora NUMERIC(10,2) NOT NULL
);

CREATE TABLE cliente (
    id_cliente SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    tipo_documento VARCHAR(20) NOT NULL,
    num_documento VARCHAR(20) UNIQUE NOT NULL,
    telefono VARCHAR(15),
    correo VARCHAR(100),
    estado BOOLEAN DEFAULT TRUE
);

CREATE TABLE personal (
    id_personal SERIAL PRIMARY KEY,
    nombre_completo VARCHAR(150) NOT NULL,
    usuario VARCHAR(50) UNIQUE NOT NULL,
    rol VARCHAR(30) NOT NULL
);

CREATE TABLE espacio (
    id_espacio SERIAL PRIMARY KEY,
    numero_espacio INT UNIQUE NOT NULL,
    tipo_espacio VARCHAR(50) NOT NULL,
    estado VARCHAR(20) NOT NULL
);

CREATE TABLE vehiculo (
    placa VARCHAR(10) PRIMARY KEY,
    id_tipo_vehiculo INT NOT NULL,
    id_cliente INT NOT NULL,
    marca VARCHAR(50),
    color VARCHAR(30),

    CONSTRAINT fk_vehiculo_tipo
        FOREIGN KEY (id_tipo_vehiculo)
        REFERENCES tipo_vehiculo(id_tipo),

    CONSTRAINT fk_vehiculo_cliente
        FOREIGN KEY (id_cliente)
        REFERENCES cliente(id_cliente)
);

CREATE TABLE registro_parqueo (
    id_registro SERIAL PRIMARY KEY,
    placa VARCHAR(10) NOT NULL,
    id_espacio INT NOT NULL,
    id_personal_ingreso INT NOT NULL,
    id_personal_salida INT,
    fecha_hora_ingreso TIMESTAMP NOT NULL,
    fecha_hora_salida TIMESTAMP,
    valor_total NUMERIC(10,2),
    observaciones TEXT,

    CONSTRAINT fk_registro_vehiculo
        FOREIGN KEY (placa)
        REFERENCES vehiculo(placa),

    CONSTRAINT fk_registro_espacio
        FOREIGN KEY (id_espacio)
        REFERENCES espacio(id_espacio),

    CONSTRAINT fk_registro_personal_ingreso
        FOREIGN KEY (id_personal_ingreso)
        REFERENCES personal(id_personal),

    CONSTRAINT fk_registro_personal_salida
        FOREIGN KEY (id_personal_salida)
        REFERENCES personal(id_personal)
);
