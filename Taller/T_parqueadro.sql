-- =========================================
-- LIMPIEZA SEGURA
-- =========================================

DROP TRIGGER IF EXISTS trg_calcular_valor ON registro_parqueo;
DROP FUNCTION IF EXISTS fn_calcular_valor();

DROP TABLE IF EXISTS registro_parqueo CASCADE;
DROP TABLE IF EXISTS vehiculo CASCADE;
DROP TABLE IF EXISTS cliente CASCADE;
DROP TABLE IF EXISTS espacio CASCADE;
DROP TABLE IF EXISTS personal CASCADE;
DROP TABLE IF EXISTS tipo_vehiculo CASCADE;


-- =========================================
-- 1. TIPOS VEHÍCULO
-- =========================================

CREATE TABLE tipo_vehiculo (
    id_tipo SERIAL PRIMARY KEY,
    nombre VARCHAR(50) UNIQUE NOT NULL,
    tarifa_hora NUMERIC(10,2) NOT NULL CHECK (tarifa_hora > 0)
);


-- =========================================
-- 2. CLIENTES
-- =========================================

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


-- =========================================
-- 3. ESPACIOS
-- =========================================

CREATE TABLE espacio (
    id_espacio SERIAL PRIMARY KEY,
    numero_espacio INT UNIQUE NOT NULL,
    tipo_espacio VARCHAR(50) NOT NULL,
    estado VARCHAR(20) NOT NULL DEFAULT 'disponible'
        CHECK (estado IN ('disponible','ocupado','mantenimiento'))
);


-- =========================================
-- 4. PERSONAL
-- =========================================

CREATE TABLE personal (
    id_personal SERIAL PRIMARY KEY,
    nombre_completo VARCHAR(150) NOT NULL,
    usuario VARCHAR(50) UNIQUE NOT NULL,
    rol VARCHAR(30) NOT NULL
        CHECK (rol IN ('Administrador','Operador'))
);


-- =========================================
-- 5. VEHICULOS
-- =========================================

CREATE TABLE vehiculo (
    placa VARCHAR(10) PRIMARY KEY,
    id_tipo_vehiculo INT NOT NULL REFERENCES tipo_vehiculo(id_tipo),
    id_cliente INT NOT NULL REFERENCES cliente(id_cliente),
    marca VARCHAR(50),
    color VARCHAR(30)
);


-- =========================================
-- 6. REGISTRO PARQUEO
-- =========================================

CREATE TABLE registro_parqueo (
    id_registro SERIAL PRIMARY KEY,
    placa VARCHAR(10) NOT NULL REFERENCES vehiculo(placa),
    id_espacio INT NOT NULL REFERENCES espacio(id_espacio),
    id_personal_ingreso INT NOT NULL REFERENCES personal(id_personal),
    id_personal_salida INT REFERENCES personal(id_personal),
    fecha_hora_ingreso TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_hora_salida TIMESTAMP,
    valor_total NUMERIC(10,2) DEFAULT 0,
    observaciones TEXT,
    CHECK (
        fecha_hora_salida IS NULL 
        OR fecha_hora_salida > fecha_hora_ingreso
    )
);


-- =========================================
-- EVITAR DOBLE OCUPACIÓN
-- =========================================

CREATE UNIQUE INDEX unq_espacio_activo
ON registro_parqueo(id_espacio)
WHERE fecha_hora_salida IS NULL;


-- =========================================
-- 7. TRIGGER CÁLCULO AUTOMÁTICO
-- =========================================

CREATE OR REPLACE FUNCTION fn_calcular_valor()
RETURNS TRIGGER AS $$
DECLARE
    tarifa NUMERIC;
    horas NUMERIC;
BEGIN

    IF NEW.fecha_hora_salida IS NOT NULL THEN

        SELECT tv.tarifa_hora
        INTO tarifa
        FROM vehiculo v
        JOIN tipo_vehiculo tv ON v.id_tipo_vehiculo = tv.id_tipo
        WHERE v.placa = NEW.placa;

        horas := EXTRACT(EPOCH FROM
                (NEW.fecha_hora_salida - NEW.fecha_hora_ingreso)) / 3600;

        NEW.valor_total := CEIL(horas) * tarifa;

    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


CREATE TRIGGER trg_calcular_valor
BEFORE UPDATE OF fecha_hora_salida
ON registro_parqueo
FOR EACH ROW
EXECUTE FUNCTION fn_calcular_valor();


-- =========================================
-- 8. DATOS DE PRUEBA (SIN ROMPER SERIAL)
-- =========================================

INSERT INTO tipo_vehiculo (nombre,tarifa_hora) VALUES
('Bicicleta',1500),
('Moto',3000),
('Automóvil',5500),
('Camioneta/Pesado',8000);

INSERT INTO personal (nombre_completo,usuario,rol) VALUES
('Admin General','admin_root','Administrador'),
('Carlos Tulande','ctulande','Operador'),
('Ana Maria Paz','ampaz','Operador');

INSERT INTO espacio (numero_espacio,tipo_espacio,estado) VALUES
(101,'General','disponible'),
(102,'General','disponible'),
(201,'Motos','disponible');

INSERT INTO cliente
(nombre,apellido,tipo_documento,num_documento,telefono,correo,estado)
VALUES
('Juan','Perez','Cedula','1061700100','3157008090','jperez@email.com',true),
('Marta','Lopez','Cedula','1061700200','3004506070','mlopez@email.com',true);

INSERT INTO vehiculo VALUES
('KJF-123',3,1,'Mazda','Rojo'),
('XYZ-987',2,1,'Yamaha','Negro'),
('ABC-001',4,2,'Toyota','Blanco');


-- =========================================
-- 9. PRUEBA SEGURA (NO ROMPE CHECK)
-- =========================================

-- ingreso con hora pasada
INSERT INTO registro_parqueo
(placa,id_espacio,id_personal_ingreso,fecha_hora_ingreso)
VALUES ('KJF-123',1,2,CURRENT_TIMESTAMP - INTERVAL '2 hours');

-- salida -> trigger calcula
UPDATE registro_parqueo
SET fecha_hora_salida = CURRENT_TIMESTAMP,
    id_personal_salida = 3
WHERE fecha_hora_salida IS NULL;


-- =========================================
-- 10. CONSULTAS DEL TALLER
-- =========================================

-- vehículos dentro
SELECT * FROM registro_parqueo
WHERE fecha_hora_salida IS NULL;

-- espacios disponibles
SELECT * FROM espacio
WHERE estado='disponible';

-- ocupación actual
SELECT COUNT(*) AS ocupados
FROM registro_parqueo
WHERE fecha_hora_salida IS NULL;

-- historial cliente
SELECT *
FROM registro_parqueo rp
JOIN vehiculo v ON rp.placa=v.placa
WHERE v.id_cliente=1;
