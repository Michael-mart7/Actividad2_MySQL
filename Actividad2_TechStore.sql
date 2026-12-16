-- PARTE A: DDL
-- A1. Crea la base de datos techstore con juego de caracteres utf8mb4.
DROP DATABASE IF EXISTS techstore;
CREATE DATABASE techstore
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;
USE techstore;
SET NAMES utf8mb4;

-- A2. Creación de las tablas con sus respectivas reglas
-- Tabla categoria
-- Cada categoria tiene un identificador y un nombre unico.
CREATE TABLE categoria (
    id INT NOT NULL AUTO_INCREMENT,
    nombre VARCHAR(100) NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT uq_categoria_nombre UNIQUE (nombre)
) ENGINE = InnoDB;

-- Tabla cliente
-- La fecha de registro toma la fecha actual por defecto
CREATE TABLE cliente (
    id INT NOT NULL AUTO_INCREMENT,
    nombre VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL,
    ciudad VARCHAR(80) NOT NULL,
    fecha_registro DATE NOT NULL DEFAULT (CURRENT_DATE),
    PRIMARY KEY (id)
) ENGINE = InnoDB;

-- Tabla producto
-- La categoria es opcional y se establece en NULL si se elimina la categoria relacionada.
CREATE TABLE producto (
    id INT NOT NULL AUTO_INCREMENT,
    nombre VARCHAR(150) NOT NULL,
    descripcion TEXT,
    precio DECIMAL(10,2) NOT NULL,
    stock INT NOT NULL DEFAULT 0,
    id_categoria INT NULL,
    PRIMARY KEY (id),
    CONSTRAINT chk_producto_precio
        CHECK (precio > 0),
    CONSTRAINT fk_producto_categoria
        FOREIGN KEY (id_categoria)
        REFERENCES categoria (id)
        ON DELETE SET NULL
        ON UPDATE NO ACTION
) ENGINE = InnoDB;

-- Tabla pedido
-- Cada pedido pertenece obligatoriamente a un cliente.
CREATE TABLE pedido (
    id INT NOT NULL AUTO_INCREMENT,
    id_cliente INT NOT NULL,
    fecha DATE NOT NULL,
    estado ENUM('PENDIENTE', 'ENVIADO', 'ENTREGADO', 'CANCELADO') NOT NULL DEFAULT 'PENDIENTE',
    PRIMARY KEY (id),
    CONSTRAINT fk_pedido_cliente
        FOREIGN KEY (id_cliente)
        REFERENCES cliente (id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
) ENGINE = InnoDB;

-- Tabla detalle_pedido
-- Resuelve la relacion muchos a muchos entre pedido y producto.
-- Si se borra un pedido, sus detalles tambien se borran
CREATE TABLE detalle_pedido (
    idpedido INT NOT NULL,
    idproducto INT NOT NULL,
    cantidad INT NOT NULL,
    precio_unitario DECIMAL(10,2) NOT NULL, 
    PRIMARY KEY (idpedido, idproducto),
    CONSTRAINT chk_detalle_cantidad
        CHECK (cantidad > 0),
    CONSTRAINT fk_detalle_pedido
        FOREIGN KEY (idpedido)
        REFERENCES pedido (id)
        ON DELETE CASCADE
        ON UPDATE NO ACTION,
    CONSTRAINT fk_detalle_producto
        FOREIGN KEY (idproducto)
        REFERENCES producto (id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
) ENGINE = InnoDB;

-- A3. Agregar el telefono a la tabla cliente de manera opcional y se ubica despues del correo.
ALTER TABLE cliente ADD COLUMN telefono VARCHAR(20) NULL AFTER email;

-- A4. Creación de los siguientes índices con su respectiva explicación de utilidad
-- Este índice es útil dado que facilita las busquedas de clientes por ciudad
CREATE INDEX idxclienteciudad ON cliente (ciudad);
-- Este UNIQUE es útil para evitar que se repitan los correos de los clientes
CREATE UNIQUE INDEX idxclienteemail ON cliente (email);
-- Un índice compuesto como este ayuda en consultas que utilizan fecha y estado
CREATE INDEX idxpedidofecha_estado ON pedido (fecha, estado);
-- El índice FULLTEXT nos permite buscar palabras dentro de las descripciones
CREATE FULLTEXT INDEX idxproductodescripcion ON producto (descripcion);

-- A5. Por qué no conviene crear un índice solo sobre pedido.estado?
-- Porque al tener pocos valores posibles (4 posibles) el índice resulta poco selectivo a la hora de realizar consulta 
-- por eso viene mejor usar un índice compuesto que nos permita generar una consulta más exacta y selecta que una que depende solo de estado

-- PARTE B: DML
-- B1. Insertar los respectivos datos con su correspondiente orden
-- Tabla categorías
INSERT INTO categoria (nombre) VALUES ('Portátiles'), ('Celulares'), ('Accesorios'), ('Drones');

-- Tabla cliente (aquellos que no tienen dato se registran como NULL)
INSERT INTO cliente (nombre, email, telefono, ciudad, fecha_registro) VALUES
('Ana Gómez', 'ana@mail.com', '3001112233', 'Bucaramanga', '2026-01-10'),
('Luis Pérez', 'luis@mail.com', '3104445566', 'Bogotá', '2026-02-05'),
('María Rojas', 'maria@mail.com', NULL, 'Bucaramanga', '2026-03-12'),
('Carlos Díaz', 'carlos@mail.com', '3157778899', 'Medellín', '2026-04-20'),
('Sofía Torres', 'sofia@mail.com', NULL, 'Bogotá', '2026-05-02');

-- Tabla producto 
INSERT INTO producto (nombre, descripcion, precio, stock, id_categoria) VALUES
('Laptop Lenovo IdeaPad', 'Portátil liviano para estudiantes con 16GB RAM', 2800000, 10, 1),
('MacBook Air M3', 'Portátil Apple ultradelgado con gran batería', 5900000, 5, 1),
('Samsung Galaxy A55', 'Celular gama media con cámara de 50MP', 1600000, 20, 2),
('iPhone 15', 'Celular Apple con cámara avanzada', 4200000, 8, 2),
('Mouse inalámbrico', 'Mouse ergonómico inalámbrico recargable', 85000, 50, 3),
('Teclado mecánico', 'Teclado mecánico RGB para programadores', 320000, 15, 3),
('Cable HDMI 2m', 'Cable HDMI de alta velocidad 4K', 25000, 100, NULL);

-- Tabla pedido
INSERT INTO pedido (id_cliente, fecha, estado) VALUES
(1, '2026-06-01', 'ENTREGADO'),
(2, '2026-06-03', 'ENTREGADO'),
(1, '2026-07-15', 'ENVIADO'),
(3, '2026-08-20', 'PENDIENTE'),
(4, '2026-09-10', 'CANCELADO'),
(2, '2026-10-05', 'PENDIENTE');

-- Tabla detalle_pedido (aquí la clave primaria es compuesta por idpedido e idproducto)
INSERT INTO detalle_pedido (idpedido, idproducto, cantidad, precio_unitario) VALUES
(1, 1, 1, 2800000), 
(1, 5, 2, 85000),
(2, 3, 1, 1600000),
(2, 7, 3, 25000),
(3, 4, 1, 4200000),
(4, 5, 1, 85000),
(4, 7, 1, 25000),
(5, 2, 1, 5900000),
(6, 3, 2, 1600000),
(6, 5, 1, 85000);

-- B2. UPDATE: el pedido 4 ya fue despachado; cambia su estado a ENVIADO.
UPDATE pedido SET estado = 'ENVIADO' WHERE id = 4;

-- B3. Descontar del stock las unidades vendidas; Se excluyen los pedidos cancelados.
-- Se utiliza una subconsulta correlacionada para calcular las unidades vendidas de cada producto.
UPDATE producto AS p SET p.stock = p.stock - (
    SELECT COALESCE(SUM(dp.cantidad), 0)
    FROM detalle_pedido AS dp
    INNER JOIN pedido AS pe
        ON dp.idpedido = pe.id
    WHERE dp.idproducto = p.id
    AND pe.estado <> 'CANCELADO'
);

-- B4.  Insertar un cliente de prueba para comprobar DELETE.
INSERT INTO cliente (nombre, email, telefono, ciudad, fecha_registro) VALUES
('Cliente de prueba', 'test@mail.com', NULL, 'Cali', CURRENT_DATE);
-- Posteriormente eliminar el cliente de prueba utilizando su correo como referencia
DELETE FROM cliente WHERE email = 'test@mail.com';







