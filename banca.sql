-- SISTEMA ADMINISTRADOR DE CUENTAS BANCARIAS

-- ENTIDADES:
-- Cliente, Cuenta, Transaccion, TipoTransaccion, Sucursal

-- RELACIONES:
-- Cliente (1) -> (N) Cuenta
-- Sucursal (1) -> (N) Cuenta
-- Cuenta (1) -> (N) Transaccion
-- TipoTransaccion (1) -> (N) Transaccion

-- NORMALIZACIÓN (3FN):
-- - Atributos atómicos
-- - Catálogos separados
-- - Sin dependencias transitivas

-- DDL

CREATE TABLE cliente (
  id_cliente SERIAL PRIMARY KEY,
  nombre     VARCHAR(100) NOT NULL,
  rut        VARCHAR(12) NOT NULL UNIQUE
);

CREATE TABLE sucursal (
  id_sucursal SERIAL PRIMARY KEY,
  nombre      VARCHAR(100) NOT NULL,
  direccion   VARCHAR(150) NOT NULL
);

CREATE TABLE cuenta (
  id_cuenta   SERIAL PRIMARY KEY,
  id_cliente  INT NOT NULL REFERENCES cliente(id_cliente),
  id_sucursal INT NOT NULL REFERENCES sucursal(id_sucursal),
  numero      VARCHAR(20) NOT NULL UNIQUE,
  saldo       NUMERIC(14,2) NOT NULL DEFAULT 0 CHECK (saldo >= 0)
);

CREATE TABLE tipo_transaccion (
  id_tipo SERIAL PRIMARY KEY,
  nombre  VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE transaccion (
  id_transaccion SERIAL PRIMARY KEY,
  id_cuenta      INT NOT NULL REFERENCES cuenta(id_cuenta),
  id_tipo        INT NOT NULL REFERENCES tipo_transaccion(id_tipo),
  monto          NUMERIC(12,2) NOT NULL CHECK (monto > 0),
  fecha          TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);


--Insert de datos de prueba
INSERT INTO cliente (nombre, rut)
VALUES ('Pedro González', '12345678-9');

INSERT INTO sucursal (nombre, direccion)
VALUES ('Sucursal Norte', 'Calle Banco 456');

INSERT INTO cuenta (
  id_cliente, id_sucursal, numero, saldo
)
VALUES (1, 1, '00012345', 100000);

INSERT INTO tipo_transaccion (nombre)
VALUES ('Depósito');

INSERT INTO transaccion (
  id_cuenta, id_tipo, monto
)
VALUES (1, 1, 50000);


--Select de verificación
SELECT
  t.id_transaccion,
  c.nombre AS cliente,
  tt.nombre AS tipo_transaccion,
  t.monto,
  t.fecha
FROM transaccion t
JOIN cuenta cu ON t.id_cuenta = cu.id_cuenta
JOIN cliente c ON cu.id_cliente = c.id_cliente
JOIN tipo_transaccion tt ON t.id_tipo = tt.id_tipo;
