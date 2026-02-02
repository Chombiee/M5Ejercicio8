-- SISTEMA DE VENTA DE PRODUCTOS RETAIL

-- ENTIDADES:
-- Cliente, Pedido, Producto, Categoria, DetallePedido, Pago, Proveedor

-- RELACIONES:
-- Cliente (1) -> (N) Pedido
-- Pedido (1) -> (N) DetallePedido
-- Producto (1) -> (N) DetallePedido
-- Categoria (1) -> (N) Producto
-- Proveedor (1) -> (N) Producto
-- Pedido (1) -> (1) Pago

-- NORMALIZACIÓN (3FN):
-- - Atributos atómicos
-- - Relaciones N-M resueltas con tabla intermedia
-- - Sin dependencias transitivas

-- DDL

CREATE TABLE cliente (
  id_cliente SERIAL PRIMARY KEY,
  nombre     VARCHAR(100) NOT NULL,
  email      VARCHAR(120) UNIQUE
);

CREATE TABLE proveedor (
  id_proveedor SERIAL PRIMARY KEY,
  nombre       VARCHAR(100) NOT NULL,
  telefono     VARCHAR(20)
);

CREATE TABLE categoria (
  id_categoria SERIAL PRIMARY KEY,
  nombre       VARCHAR(80) NOT NULL UNIQUE
);

CREATE TABLE producto (
  id_producto  SERIAL PRIMARY KEY,
  nombre       VARCHAR(120) NOT NULL,
  precio       NUMERIC(10,2) NOT NULL CHECK (precio >= 0),
  id_categoria INT NOT NULL REFERENCES categoria(id_categoria),
  id_proveedor INT NOT NULL REFERENCES proveedor(id_proveedor)
);

CREATE TABLE pedido (
  id_pedido  SERIAL PRIMARY KEY,
  id_cliente INT NOT NULL REFERENCES cliente(id_cliente),
  fecha      DATE NOT NULL
);

CREATE TABLE detalle_pedido (
  id_pedido       INT NOT NULL REFERENCES pedido(id_pedido),
  id_producto     INT NOT NULL REFERENCES producto(id_producto),
  cantidad        INT NOT NULL CHECK (cantidad > 0),
  precio_unitario NUMERIC(10,2) NOT NULL CHECK (precio_unitario >= 0),
  PRIMARY KEY (id_pedido, id_producto)
);

CREATE TABLE pago (
  id_pago   SERIAL PRIMARY KEY,
  id_pedido INT NOT NULL UNIQUE REFERENCES pedido(id_pedido),
  monto     NUMERIC(12,2) NOT NULL CHECK (monto >= 0),
  metodo    VARCHAR(50) NOT NULL
);


--Insert de datos de prueba
INSERT INTO cliente (nombre, email)
VALUES ('María López', 'maria@mail.com');

INSERT INTO proveedor (nombre, telefono)
VALUES ('Proveedor ABC', '987654321');

INSERT INTO categoria (nombre)
VALUES ('Electrónica');

INSERT INTO producto (nombre, precio, id_categoria, id_proveedor)
VALUES ('Mouse USB', 8000, 1, 1);

INSERT INTO pedido (id_cliente, fecha)
VALUES (1, CURRENT_DATE);

INSERT INTO detalle_pedido (
  id_pedido, id_producto, cantidad, precio_unitario
)
VALUES (1, 1, 2, 8000);

INSERT INTO pago (id_pedido, monto, metodo)
VALUES (1, 16000, 'Tarjeta');

--Select de verificación
SELECT
  p.id_pedido,
  c.nombre AS cliente,
  pr.nombre AS producto,
  dp.cantidad,
  dp.precio_unitario
FROM pedido p
JOIN cliente c ON p.id_cliente = c.id_cliente
JOIN detalle_pedido dp ON p.id_pedido = dp.id_pedido
JOIN producto pr ON dp.id_producto = pr.id_producto;
