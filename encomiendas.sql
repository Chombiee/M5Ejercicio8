-- SISTEMA DE ENVÍO DE ENCOMIENDAS

-- ENTIDADES:
-- Cliente, Encomienda, Sucursal, Tarifa, Estado, HistorialEstado, Repartidor

-- RELACIONES:
-- Cliente (1) -> (N) Encomienda
-- Sucursal (1) -> (N) Encomienda
-- Tarifa (1) -> (N) Encomienda
-- Repartidor (1) -> (N) Encomienda
-- Encomienda (1) -> (N) HistorialEstado
-- Estado (1) -> (N) HistorialEstado

-- NORMALIZACIÓN (3FN):
-- - Atributos atómicos
-- - Sin dependencias parciales
-- - Sin dependencias transitivas
-- - Cada entidad cumple una sola función

-- DDL

CREATE TABLE cliente (
  id_cliente SERIAL PRIMARY KEY,
  nombre     VARCHAR(100) NOT NULL,
  email      VARCHAR(120) UNIQUE
);

CREATE TABLE sucursal (
  id_sucursal SERIAL PRIMARY KEY,
  nombre      VARCHAR(100) NOT NULL,
  direccion   VARCHAR(150) NOT NULL
);

CREATE TABLE repartidor (
  id_repartidor SERIAL PRIMARY KEY,
  nombre        VARCHAR(100) NOT NULL,
  telefono      VARCHAR(20),
  activo        BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE tarifa (
  id_tarifa   SERIAL PRIMARY KEY,
  descripcion VARCHAR(100),
  precio_base NUMERIC(10,2) NOT NULL CHECK (precio_base >= 0)
);

CREATE TABLE encomienda (
  id_encomienda SERIAL PRIMARY KEY,
  id_cliente    INT NOT NULL REFERENCES cliente(id_cliente),
  id_sucursal   INT NOT NULL REFERENCES sucursal(id_sucursal),
  id_tarifa     INT NOT NULL REFERENCES tarifa(id_tarifa),
  id_repartidor INT REFERENCES repartidor(id_repartidor),
  peso_kg       NUMERIC(6,2) NOT NULL CHECK (peso_kg > 0),
  fecha_envio   DATE NOT NULL
);

CREATE TABLE estado (
  id_estado SERIAL PRIMARY KEY,
  nombre    VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE historial_estado (
  id_historial  SERIAL PRIMARY KEY,
  id_encomienda INT NOT NULL REFERENCES encomienda(id_encomienda) ON DELETE CASCADE,
  id_estado     INT NOT NULL REFERENCES estado(id_estado),
  fecha_estado  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

--Insert de datos de prueba
INSERT INTO cliente (nombre, email)
VALUES ('Juan Pérez', 'juan@mail.com');

INSERT INTO sucursal (nombre, direccion)
VALUES ('Sucursal Central', 'Av. Principal 123');

INSERT INTO repartidor (nombre, telefono, activo)
VALUES ('Carlos Soto', '912345678', TRUE);

INSERT INTO tarifa (descripcion, precio_base)
VALUES ('Envío estándar', 5000);

INSERT INTO estado (nombre)
VALUES ('En tránsito');

INSERT INTO encomienda (
  id_cliente, id_sucursal, id_tarifa, id_repartidor, peso_kg, fecha_envio
)
VALUES (1, 1, 1, 1, 2.5, CURRENT_DATE);

INSERT INTO historial_estado (id_encomienda, id_estado)
VALUES (1, 1);

--Select de verificación
SELECT
  e.id_encomienda,
  c.nombre AS cliente,
  r.nombre AS repartidor,
  es.nombre AS estado,
  e.fecha_envio
FROM encomienda e
JOIN cliente c ON e.id_cliente = c.id_cliente
JOIN repartidor r ON e.id_repartidor = r.id_repartidor
JOIN historial_estado he ON e.id_encomienda = he.id_encomienda
JOIN estado es ON he.id_estado = es.id_estado;
