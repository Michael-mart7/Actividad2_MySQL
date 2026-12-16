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

-- PARTE C: DQL
-- C1. INNER JOIN: lista cada producto con el nombre de su categoría y su precio. ¿Por qué no aparece el Cable HDMI?
SELECT p.id, p.nombre AS producto, c.nombre AS categoria, p.precio FROM producto AS p
INNER JOIN categoria AS c ON p.id_categoria = c.id;
-- El cable HDMI no se muestra porque su id_categoria es NULL y al utilizar el INNER JOIN, solamente aparecen productos que tienen una categoría relacionada

-- C2. LEFT JOIN: lista todos los clientes con sus pedidos (id y fecha), incluso los que nunca han comprado.
SELECT c.id, c.nombre AS cliente, pe.id AS pedido, pe.fecha FROM cliente AS c
LEFT JOIN pedido AS pe
    ON c.id = pe.id_cliente
ORDER BY c.id, pe.id;

-- C3. LEFT JOIN + IS NULL: muestra solo los clientes que nunca han hecho un pedido.
-- Se usa LEFT JOIN que permite conservar clientes sin coincidencias mientras que el IS NULL identifica aquellos que no tienen pedidos asociados
SELECT c.id, c.nombre AS cliente
FROM cliente AS c
LEFT JOIN pedido AS pe
    ON c.id = pe.id_cliente
WHERE pe.id IS NULL;

-- C4. RIGHT JOIN: lista todas las categorías con sus productos, incluso las que no tienen productos.
-- RIGHT JOIN conserva todas las categorias aunque no tengan productos.
SELECT c.id AS id_categoria, c.nombre AS categoria, p.id AS id_producto, p.nombre AS producto
FROM producto AS p
RIGHT JOIN categoria AS c
    ON p.id_categoria = c.id
ORDER BY c.id, p.id;

-- C5. FULL OUTER JOIN (simulado con UNION): muestra productos y categorías, incluyendo productos sin categoría y categorías sin productos
-- La primera consulta conserva todos los productos; La segunda conserva todas las categorias.
-- UNION combina los resultados de ambas consultas y elimina duplicados
SELECT p.id AS id_producto, p.nombre AS producto, c.nombre AS categoria FROM producto AS p
LEFT JOIN categoria AS c
    ON p.id_categoria = c.id
UNION
SELECT
    p.id AS id_producto,
    p.nombre AS producto,
    c.nombre AS categoria
FROM producto AS p
RIGHT JOIN categoria AS c
    ON p.id_categoria = c.id;

-- C6. JOIN de 4 tablas: detalle de cada pedido con cliente, producto, cantidad, precio unitario y subtotal (cantidad x precio).
-- Se utilizan INNER JOIN porque cada detalle debe tener un pedido, un cliente y un producto relacionados.
SELECT pe.id AS pedido, pe.fecha, c.nombre AS cliente, p.nombre AS producto, dp.cantidad, dp.precio_unitario, (dp.cantidad * dp.precio_unitario) AS subtotal
FROM detalle_pedido AS dp
INNER JOIN pedido AS pe
    ON dp.idpedido = pe.id
INNER JOIN cliente AS c
    ON pe.id_cliente = c.id
INNER JOIN producto AS p
    ON dp.idproducto = p.id
ORDER BY pe.id, p.id;

-- SUBCONSULTAS
-- C7. En WHERE: productos cuyo precio es mayor que el precio promedio de todos los productos
-- La subconsulta calcula el promedio de precios y WHERE lo utiliza como condicion para filtrar los productos.
SELECT p.id, p.nombre, p.precio
FROM producto AS p
WHERE p.precio > (
    SELECT AVG(precio)
    FROM producto
);

-- C8. Con IN: clientes que han comprado al menos un producto de la categoría Celulares
-- IN compara el identificador del cliente con los resultados obtenidos mediante la subconsulta.
SELECT c.id, c.nombre
FROM cliente AS c
WHERE c.id IN (
    SELECT pe.id_cliente
    FROM pedido AS pe
    INNER JOIN detalle_pedido AS dp
        ON pe.id = dp.idpedido
    INNER JOIN producto AS p
        ON dp.idproducto = p.id
    INNER JOIN categoria AS cat
        ON p.id_categoria = cat.id
    WHERE cat.nombre = 'Celulares'
);

-- C9. En FROM (tabla derivada): valor promedio de un pedido (primero calcula el total de cada pedido).
-- La subconsulta en FROM calcula primero el total de cada pedido
-- La consulta externa obtiene el promedio de esos totales
SELECT
    ROUND(AVG(resumen.total_pedido), 2) AS promedio_pedido
FROM (
    SELECT
        pe.id,
        SUM(dp.cantidad * dp.precio_unitario) AS total_pedido
    FROM pedido AS pe
    INNER JOIN detalle_pedido AS dp
        ON pe.id = dp.idpedido
    GROUP BY pe.id
) AS resumen;

-- C10. En SELECT: nombre de cada cliente y su número de pedidos (0 si no tiene)
-- La subconsulta correlacionada se ejecuta tomando como referencia el identificador del cliente de la consulta externa.
SELECT c.id, c.nombre,
    (SELECT COUNT(*)
        FROM pedido AS pe
        WHERE pe.id_cliente = c.id) AS cantidad_pedidos
FROM cliente AS c
ORDER BY c.id;

-- C11. Correlacionada: productos más caros que el promedio de su propia categoría
-- La subconsulta correlacionada calcula un promedio diferente dependiendo de la categoria del producto externo.
SELECT p.id, p.nombre, p.precio, p.id_categoria
FROM producto AS p
WHERE p.precio > (
    SELECT AVG(p2.precio)
    FROM producto AS p2
    WHERE p2.id_categoria = p.id_categoria
);

-- C12. En HAVING: clientes cuyo total comprado supera el promedio de compra por cliente
-- La subconsulta calcula primero el total comprado por cada cliente y despues obtiene el promedio de esos totales.
-- Se incluyen todos los estados de pedido, incluso CANCELADO, para conservar el resultado esperado del enunciado.
SELECT c.id, c.nombre,
    SUM(dp.cantidad * dp.precio_unitario) AS total_comprado
FROM cliente AS c
INNER JOIN pedido AS pe
    ON c.id = pe.id_cliente
INNER JOIN detalle_pedido AS dp
    ON pe.id = dp.idpedido
GROUP BY c.id, c.nombre
HAVING SUM(dp.cantidad * dp.precio_unitario) > (
    SELECT AVG(resumen.total_cliente)
    FROM (
        SELECT pe2.id_cliente, SUM(dp2.cantidad * dp2.precio_unitario) AS total_cliente
        FROM pedido AS pe2
        INNER JOIN detalle_pedido AS dp2
            ON pe2.id = dp2.idpedido
        GROUP BY pe2.id_cliente
    ) AS resumen
);

-- C13. JOIN + subconsulta: qué clientes compraron el producto más barato del catálogo.
-- La subconsulta identifica el producto con el menor precio; Los JOIN relacionan ese producto con sus pedidos y clientes.
SELECT DISTINCT c.id, c.nombre
FROM cliente AS c
INNER JOIN pedido AS pe
    ON c.id = pe.id_cliente
INNER JOIN detalle_pedido AS dp
    ON pe.id = dp.idpedido
WHERE dp.idproducto = (
    SELECT id
    FROM producto
    ORDER BY precio ASC
    LIMIT 1
);

-- ÍNDICES
-- C14. Usa EXPLAIN en una búsqueda de clientes de Bucaramanga. Indica en un comentario qué índice aparece en la columna key.
-- Se utiliza EXPLAIN para conocer como MySQL ejecuta la consulta.
-- El indice creado en A4 para esta busqueda es idxclienteciudad.
-- En la columna key se observa si el optimizador decide utilizarlo.
-- Como la tabla tiene pocos registros, MySQL puede preferir un recorrido completo de la tabla y mostrar NULL en key.
EXPLAIN
SELECT *
FROM cliente
WHERE ciudad = 'Bucaramanga';

-- Comprobacion adicional: se fuerza el uso del indice idxclienteciudad para verificar que puede utilizarse en la busqueda por ciudad.
-- En este caso, en la columna key debe aparecer idxclienteciudad.
EXPLAIN
SELECT *
FROM cliente FORCE INDEX (idxclienteciudad)
WHERE ciudad = 'Bucaramanga';
-- C15. Usa EXPLAIN en una consulta de pedidos entre el 2026-06-01 y el 2026-07-31. ¿Se usa el índice compuesto? ¿Por qué?
-- Se utiliza la columna fecha, que corresponde a la primera columna del indice compuesto idxpedidofecha_estado.
-- EXPLAIN permite observar si el optimizador utiliza dicho indice.
EXPLAIN
SELECT id, id_cliente, fecha, estado FROM pedido WHERE fecha BETWEEN '2026-06-01' AND '2026-07-31';
-- Comprobacion adicional: forzar el uso del indice compuesto, dado que fecha es la primera columna del indice, puede utilizarse
-- para consultar pedidos dentro de un rango de fechas.
-- En la columna key debe aparecer idxpedidofecha_estado
EXPLAIN
SELECT id, id_cliente, fecha, estado
FROM pedido FORCE INDEX (idxpedidofecha_estado)
WHERE fecha BETWEEN '2026-06-01' AND '2026-07-31';

-- C16. Busca con MATCH ... AGAINST los productos cuya descripción contenga la palabra "portátil".
-- MATCH identifica la columna que se desea analizar y AGAINST establece el termino de busqueda.
-- Se utiliza NATURAL LANGUAGE MODE para realizar la busqueda mediante el modo de lenguaje natural.
SELECT id, nombre, descripcion FROM producto WHERE MATCH(descripcion)
AGAINST('portátil' IN NATURAL LANGUAGE MODE);

-- VISTAS 
-- C17.Crea vista_detalle_ventas que reúna pedido (id, fecha, estado), cliente (id, nombre, ciudad), producto, categoría ("Sin categoría" si es NULL), cantidad y subtotal.
-- Se utiliza INNER JOIN para las relaciones obligatorias y LEFT JOIN para conservar los productos sin categoria.
-- COALESCE reemplaza las categorias NULL por "Sin categoría"; El subtotal se calcula multiplicando cantidad por precio_unitario.
CREATE VIEW vista_detalle_ventas AS
SELECT pe.id AS id_pedido, pe.fecha, pe.estado, c.id AS id_cliente, c.nombre AS cliente, c.ciudad, p.nombre AS producto,
    COALESCE(cat.nombre, 'Sin categoría') AS categoria, dp.cantidad, dp.cantidad * dp.precio_unitario AS subtotal
FROM pedido AS pe
INNER JOIN cliente AS c
    ON pe.id_cliente = c.id
INNER JOIN detalle_pedido AS dp
    ON pe.id = dp.idpedido
INNER JOIN producto AS p
    ON dp.idproducto = p.id
LEFT JOIN categoria AS cat
    ON p.id_categoria = cat.id;

-- C18. Crea vista_clientes_publicos que muestre solo id, nombre y ciudad (sin datos de contacto). Explica qué ventaja de seguridad ofrece.
-- Muestra solamente el identificador, nombre y ciudad de los clientes, sin incluir datos de contacto. 
-- Esto permite ofrecer una consulta limitada de la informacion sin exponer directamente el correo ni el telefono.
CREATE VIEW vista_clientes_publicos AS
SELECT id, nombre, ciudad FROM cliente;

-- C19. Crea vista_ventas_por_categoria construida sobre la vista C17, con unidades y total vendido por categoría, sin contar pedidos cancelados.
-- Se construye a partir de vista_detalle_ventas para reutilizar la informacion de pedidos, productos y categorias.
-- Se excluyen los pedidos CANCELADOS para no contabilizarlos como ventas validas.
CREATE VIEW vista_ventas_por_categoria AS
SELECT categoria, SUM(cantidad) AS unidades, SUM(subtotal) AS total_vendido
FROM vista_detalle_ventas
WHERE estado <> 'CANCELADO'
GROUP BY categoria;

-- C20. Consulta las tres vistas. Luego, combinando vistaclientespublicos con vistadetalleventas, muestra el total vendido a cada cliente (0 si no tiene ventas válidas).
-- Cada consulta permite verificar la informacion que proporciona cada vista.
SELECT * FROM vista_detalle_ventas;
SELECT * FROM vista_clientes_publicos;
SELECT * FROM vista_ventas_por_categoria;

-- Se combinan vista_clientes_publicos y vista_detalle_ventas; se utiliza LEFT JOIN para conservar todos los clientes, incluso aquellos que no tengan ventas validas.
-- La condicion en el ON excluye los pedidos CANCELADOS sin eliminar a los clientes que solamente tengan pedidos cancelados.
-- COALESCE reemplaza los resultados NULL por cero y GROUP BY agrupa los subtotales correspondientes a cada cliente.
SELECT c.id, c.nombre AS cliente,
    COALESCE(SUM(v.subtotal), 0) AS total_vendido
FROM vista_clientes_publicos AS c
LEFT JOIN vista_detalle_ventas AS v
    ON c.id = v.id_cliente
    AND v.estado <> 'CANCELADO'
GROUP BY c.id, c.nombre
ORDER BY c.id;

-- C21. Modifica vistaclientespublicos con ALTER VIEW para incluir el teléfono ("No registra" si es NULL). Lista las vistas existentes y finalmente elimina esa vista y el índice idxclienteciudad.
-- Se agrega la columna telefono a la informacion presentada; COALESCE reemplaza los telefonos NULL por el texto "No registra"
-- ALTER VIEW permite modificar una vista que ya existe sin necesidad de eliminarla y crearla nuevamente.
ALTER VIEW vista_clientes_publicos AS
SELECT id, nombre, ciudad, COALESCE(telefono, 'No registra') AS telefono FROM cliente;

-- Para consultar las vistas existentes en la base de datos se utiliza SHOW FULL TABLES para diferenciarlas de las tablas normales.
SHOW FULL TABLES WHERE Table_type = 'VIEW';

-- Eliminar la vista vista_clientes_publicos (No se eliminan registros, únicamente se elimina la vista creada).
DROP VIEW vista_clientes_publicos;

-- Elimnar el índice idxclienteciudad de la tabla Cliente
DROP INDEX idxclienteciudad ON cliente;