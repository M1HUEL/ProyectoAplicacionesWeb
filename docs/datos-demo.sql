-- =====================================================================
-- Librería Raudskinna — Datos de demostración
-- ---------------------------------------------------------------------
-- Este script complementa el catálogo que genera el perfil "demo"
-- (CatalogoDemoService) y agrega usuarios, direcciones, carritos,
-- órdenes, detalles, pagos y movimientos de inventario.
--
-- Requisito:
--   1. Haber ejecutado la aplicación con el perfil "demo" al menos
--      una vez para que existan los libros y formatos de demostración.
--   2. Tener seleccionada la base de datos libreria_raudskinna.
--
-- El script es idempotente: usa INSERT IGNORE y IDs altos (9001 en
-- adelante) para no chocar con los datos existentes. Se puede ejecutar
-- más de una vez sin duplicar los registros creados por esta guía.
-- La limpieza del final usa los IDs exactos de cada tabla.
--
-- Credenciales de los usuarios creados:
--   admin.demo@raudskinna.com  / Admin123!   (ADMIN)
--   cliente1@demo.com          / Cliente123! (USER)
--   cliente2@demo.com          / Cliente123! (USER)
--   cliente3@demo.com          / Cliente123! (USER)
--   cliente4@demo.com          / Cliente123! (USER)
-- =====================================================================

USE libreria_raudskinna;

SET NAMES utf8mb4;

START TRANSACTION;

-- ---------------------------------------------------------------------
-- 0. Verificación del catálogo de demostración
-- ---------------------------------------------------------------------
SET @libros_demo = (
    SELECT COUNT(*)
    FROM libros
    WHERE isbn IN (
        'DEMO-DUNE-001',
        'DEMO-HOBBIT-001',
        'DEMO-COLOR-001',
        'DEMO-PRINCIPITO-001',
        'DEMO-CLEANCODE-001',
        'DEMO-COSMOS-001',
        'DEMO-CHOCOLATE-001',
        'DEMO-NYARLA-001'
    )
);

SELECT IF(
    @libros_demo = 8,
    'Catálogo demo encontrado. Continuando con la carga.',
    CONCAT(
        'ADVERTENCIA: se encontraron ', @libros_demo,
        ' de 8 libros demo. Ejecuta la aplicación con el perfil demo ',
        'antes de este script.'
    )
) AS verificacion_catalogo;

-- ---------------------------------------------------------------------
-- 1. Usuarios
--    Todos los clientes usan la contraseña Cliente123!
--    El administrador demo usa la contraseña Admin123!
-- ---------------------------------------------------------------------
INSERT IGNORE INTO usuarios
    (id, nombre, correo, telefono, contrasena, rol)
VALUES
    (9001, 'Administradora Demo', 'admin.demo@raudskinna.com', '6441000001',
     '$2a$10$U31lFFGzut/1.XnL5yp8HOAu0mA6nmKb1a5nNuefGGy5yWpciV9RO', 'ADMIN'),
    (9002, 'María Fernanda López', 'cliente1@demo.com', '6441112233',
     '$2a$10$IQEoRpCTPRHe3xEMZVdpR.c.yHybyenSAQMheuHmuozDEKFfmB7eW', 'USER'),
    (9003, 'Carlos Alberto Ramírez', 'cliente2@demo.com', '6442223344',
     '$2a$10$IQEoRpCTPRHe3xEMZVdpR.c.yHybyenSAQMheuHmuozDEKFfmB7eW', 'USER'),
    (9004, 'Ana Sofía Torres', 'cliente3@demo.com', '6443334455',
     '$2a$10$IQEoRpCTPRHe3xEMZVdpR.c.yHybyenSAQMheuHmuozDEKFfmB7eW', 'USER'),
    (9005, 'Luis Enrique Mendoza', 'cliente4@demo.com', '6444445566',
     '$2a$10$IQEoRpCTPRHe3xEMZVdpR.c.yHybyenSAQMheuHmuozDEKFfmB7eW', 'USER');

-- Resolución de IDs por correo. Funciona aunque el correo ya existiera
-- con otro ID, porque el INSERT IGNORE se habría omitido.
SET @u_maria  = (SELECT id FROM usuarios WHERE correo = 'cliente1@demo.com' LIMIT 1);
SET @u_carlos = (SELECT id FROM usuarios WHERE correo = 'cliente2@demo.com' LIMIT 1);
SET @u_ana    = (SELECT id FROM usuarios WHERE correo = 'cliente3@demo.com' LIMIT 1);
SET @u_luis   = (SELECT id FROM usuarios WHERE correo = 'cliente4@demo.com' LIMIT 1);

-- ---------------------------------------------------------------------
-- 2. Direcciones de envío
-- ---------------------------------------------------------------------
INSERT IGNORE INTO direcciones
    (id, usuario_id, nombre_destinatario, calle, numero_exterior,
     numero_interior, colonia, codigo_postal, ciudad, estado, pais,
     referencias)
VALUES
    (9001, @u_maria, 'María Fernanda López', 'Av. Obregón', '123', 'A',
     'Centro', '83000', 'Hermosillo', 'Sonora', 'México',
     'Portón blanco frente a la plaza'),
    (9002, @u_maria, 'María Fernanda López', 'Blvd. Solidaridad', '456', NULL,
     'Puerta Real', '83140', 'Hermosillo', 'Sonora', 'México',
     'Casa con fachada azul'),
    (9003, @u_carlos, 'Carlos Alberto Ramírez', 'Calle Reforma', '789', '2B',
     'Centro', '83000', 'Hermosillo', 'Sonora', 'México',
     'Timbre azul'),
    (9004, @u_ana, 'Ana Sofía Torres', 'Av. Universidad', '101', NULL,
     'Villa de Seris', '83240', 'Hermosillo', 'Sonora', 'México',
     'Frente a la biblioteca'),
    (9005, @u_luis, 'Luis Enrique Mendoza', 'Paseo del Sol', '202', 'C',
     'Las Quintas', '83260', 'Hermosillo', 'Sonora', 'México',
     'Dejar en recepción');

-- ---------------------------------------------------------------------
-- 3. Carritos de compra
-- ---------------------------------------------------------------------
INSERT IGNORE INTO carritos_compra (id, usuario_id) VALUES
    (9001, @u_maria),
    (9002, @u_carlos),
    (9003, @u_ana),
    (9004, @u_luis);

SET @cart_maria  = (SELECT id FROM carritos_compra WHERE usuario_id = @u_maria LIMIT 1);
SET @cart_carlos = (SELECT id FROM carritos_compra WHERE usuario_id = @u_carlos LIMIT 1);
SET @cart_ana    = (SELECT id FROM carritos_compra WHERE usuario_id = @u_ana LIMIT 1);
SET @cart_luis   = (SELECT id FROM carritos_compra WHERE usuario_id = @u_luis LIMIT 1);

-- ---------------------------------------------------------------------
-- 4. Formatos de los libros usados en carritos y órdenes
-- ---------------------------------------------------------------------
SET @fmt_dune = (
    SELECT f.id
    FROM formatos_libro f
    INNER JOIN libros l ON l.id = f.libro_id
    WHERE l.isbn = 'DEMO-DUNE-001' AND f.formato = 'PASTA_DURA'
    LIMIT 1
);

SET @fmt_hobbit = (
    SELECT f.id
    FROM formatos_libro f
    INNER JOIN libros l ON l.id = f.libro_id
    WHERE l.isbn = 'DEMO-HOBBIT-001' AND f.formato = 'PASTA_DURA'
    LIMIT 1
);

SET @fmt_color = (
    SELECT f.id
    FROM formatos_libro f
    INNER JOIN libros l ON l.id = f.libro_id
    WHERE l.isbn = 'DEMO-COLOR-001' AND f.formato = 'PASTA_BLANDA'
    LIMIT 1
);

SET @fmt_principito = (
    SELECT f.id
    FROM formatos_libro f
    INNER JOIN libros l ON l.id = f.libro_id
    WHERE l.isbn = 'DEMO-PRINCIPITO-001' AND f.formato = 'PASTA_BLANDA'
    LIMIT 1
);

SET @fmt_cleancode = (
    SELECT f.id
    FROM formatos_libro f
    INNER JOIN libros l ON l.id = f.libro_id
    WHERE l.isbn = 'DEMO-CLEANCODE-001' AND f.formato = 'DIGITAL'
    LIMIT 1
);

SET @fmt_cosmos = (
    SELECT f.id
    FROM formatos_libro f
    INNER JOIN libros l ON l.id = f.libro_id
    WHERE l.isbn = 'DEMO-COSMOS-001' AND f.formato = 'PASTA_DURA'
    LIMIT 1
);

SET @fmt_chocolate = (
    SELECT f.id
    FROM formatos_libro f
    INNER JOIN libros l ON l.id = f.libro_id
    WHERE l.isbn = 'DEMO-CHOCOLATE-001' AND f.formato = 'PASTA_BLANDA'
    LIMIT 1
);

SET @fmt_nyarla = (
    SELECT f.id
    FROM formatos_libro f
    INNER JOIN libros l ON l.id = f.libro_id
    WHERE l.isbn = 'DEMO-NYARLA-001' AND f.formato = 'PASTA_DURA'
    LIMIT 1
);

-- ---------------------------------------------------------------------
-- 5. Artículos en los carritos
-- ---------------------------------------------------------------------
INSERT IGNORE INTO items_carrito
    (id, carrito_id, formato_libro_id, cantidad)
VALUES
    (9001, @cart_maria, @fmt_dune, 1),
    (9002, @cart_maria, @fmt_hobbit, 2),
    (9003, @cart_carlos, @fmt_cleancode, 1),
    (9004, @cart_carlos, @fmt_cosmos, 1),
    (9005, @cart_ana, @fmt_principito, 3),
    (9006, @cart_ana, @fmt_chocolate, 1),
    (9007, @cart_luis, @fmt_dune, 1);

-- ---------------------------------------------------------------------
-- 6. Órdenes de compra
--    Se incluyen órdenes físicas, mixtas y exclusivamente digitales.
--    Las órdenes exclusivamente digitales no tienen dirección de envío.
-- ---------------------------------------------------------------------
INSERT IGNORE INTO ordenes_compra
    (id, usuario_id, fecha, estado, total,
     envio_nombre_destinatario, envio_calle, envio_numero_exterior,
     envio_numero_interior, envio_colonia, envio_codigo_postal,
     envio_ciudad, envio_estado, envio_pais, envio_referencias)
VALUES
    (9001, @u_maria, '2026-01-10 10:15:00', 'PENDIENTE', 499.00,
     'María Fernanda López', 'Av. Obregón', '123', 'A', 'Centro',
     '83000', 'Hermosillo', 'Sonora', 'México',
     'Portón blanco frente a la plaza'),
    (9002, @u_maria, '2026-01-15 16:40:00', 'PROCESANDO', 798.00,
     'María Fernanda López', 'Blvd. Solidaridad', '456', NULL, 'Puerta Real',
     '83140', 'Hermosillo', 'Sonora', 'México',
     'Casa con fachada azul'),
    (9003, @u_carlos, '2026-01-20 09:05:00', 'ENVIADO', 758.00,
     'Carlos Alberto Ramírez', 'Calle Reforma', '789', '2B', 'Centro',
     '83000', 'Hermosillo', 'Sonora', 'México',
     'Timbre azul'),
    (9004, @u_carlos, '2026-01-25 18:30:00', 'ENTREGADO', 1048.00,
     'Carlos Alberto Ramírez', 'Calle Reforma', '789', '2B', 'Centro',
     '83000', 'Hermosillo', 'Sonora', 'México',
     'Timbre azul'),
    (9005, @u_ana, '2026-02-02 12:00:00', 'ENTREGADO', 537.00,
     'Ana Sofía Torres', 'Av. Universidad', '101', NULL, 'Villa de Seris',
     '83240', 'Hermosillo', 'Sonora', 'México',
     'Frente a la biblioteca'),
    (9006, @u_ana, '2026-02-08 20:10:00', 'CANCELADO', 888.00,
     'Ana Sofía Torres', 'Av. Universidad', '101', NULL, 'Villa de Seris',
     '83240', 'Hermosillo', 'Sonora', 'México',
     'Frente a la biblioteca'),
    (9007, @u_luis, '2026-02-12 08:45:00', 'LISTO_PARA_DESCARGAR', 599.00,
     NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
    (9008, @u_luis, '2026-02-15 14:20:00', 'PENDIENTE', 738.00,
     'Luis Enrique Mendoza', 'Paseo del Sol', '202', 'C', 'Las Quintas',
     '83260', 'Hermosillo', 'Sonora', 'México',
     'Dejar en recepción');

-- ---------------------------------------------------------------------
-- 7. Detalles de las órdenes
-- ---------------------------------------------------------------------
INSERT IGNORE INTO detalles_orden
    (id, orden_compra_id, formato_libro_id, cantidad, precio_unitario)
VALUES
    (9001, 9001, @fmt_dune, 1, 499.00),
    (9002, 9002, @fmt_dune, 1, 499.00),
    (9003, 9002, @fmt_color, 1, 299.00),
    (9004, 9003, @fmt_hobbit, 1, 459.00),
    (9005, 9003, @fmt_color, 1, 299.00),
    (9006, 9004, @fmt_cleancode, 1, 599.00),
    (9007, 9004, @fmt_cosmos, 1, 449.00),
    (9008, 9005, @fmt_principito, 3, 179.00),
    (9009, 9006, @fmt_cleancode, 1, 599.00),
    (9010, 9006, @fmt_chocolate, 1, 289.00),
    (9011, 9007, @fmt_cleancode, 1, 599.00),
    (9012, 9008, @fmt_hobbit, 1, 459.00),
    (9013, 9008, @fmt_nyarla, 1, 279.00);

-- ---------------------------------------------------------------------
-- 8. Pagos de las órdenes
--    Las órdenes pendientes conservan el pago pendiente.
--    La orden cancelada tiene un pago rechazado.
-- ---------------------------------------------------------------------
INSERT IGNORE INTO pagos
    (id, orden_compra_id, monto, metodo, estado, fecha_registro)
VALUES
    (9001, 9001, 499.00, 'TRANSFERENCIA', 'PENDIENTE', '2026-01-10 10:16:00'),
    (9002, 9002, 798.00, 'TARJETA', 'APROBADO', '2026-01-15 16:41:00'),
    (9003, 9003, 758.00, 'TARJETA', 'APROBADO', '2026-01-20 09:06:00'),
    (9004, 9004, 1048.00, 'TARJETA', 'APROBADO', '2026-01-25 18:31:00'),
    (9005, 9005, 537.00, 'EFECTIVO', 'APROBADO', '2026-02-02 12:01:00'),
    (9006, 9006, 888.00, 'TARJETA', 'RECHAZADO', '2026-02-08 20:11:00'),
    (9007, 9007, 599.00, 'TRANSFERENCIA', 'APROBADO', '2026-02-12 08:46:00'),
    (9008, 9008, 738.00, 'EFECTIVO', 'PENDIENTE', '2026-02-15 14:21:00');

-- ---------------------------------------------------------------------
-- 9. Movimientos de inventario (carga inicial)
--    Se toma la cantidad actual de items_stock para que el movimiento
--    sea coherente con el inventario existente. Los formatos digitales
--    no tienen inventario físico y, por lo tanto, no generan movimiento.
-- ---------------------------------------------------------------------
INSERT IGNORE INTO movimientos_inventario
    (id, item_stock_id, fecha, motivo, diferencia,
     cantidad_anterior, cantidad_nueva, nota, responsable)
SELECT
    9001, s.id, '2026-01-05 09:00:00', 'REPOSICION',
    s.cantidad, 0, s.cantidad,
    'Carga inicial de inventario demo', 'Administradora Demo'
FROM items_stock s
INNER JOIN formatos_libro f ON f.id = s.formato_libro_id
INNER JOIN libros l ON l.id = f.libro_id
WHERE l.isbn = 'DEMO-DUNE-001' AND f.formato = 'PASTA_DURA';

INSERT IGNORE INTO movimientos_inventario
    (id, item_stock_id, fecha, motivo, diferencia,
     cantidad_anterior, cantidad_nueva, nota, responsable)
SELECT
    9002, s.id, '2026-01-05 09:05:00', 'REPOSICION',
    s.cantidad, 0, s.cantidad,
    'Carga inicial de inventario demo', 'Administradora Demo'
FROM items_stock s
INNER JOIN formatos_libro f ON f.id = s.formato_libro_id
INNER JOIN libros l ON l.id = f.libro_id
WHERE l.isbn = 'DEMO-HOBBIT-001' AND f.formato = 'PASTA_DURA';

INSERT IGNORE INTO movimientos_inventario
    (id, item_stock_id, fecha, motivo, diferencia,
     cantidad_anterior, cantidad_nueva, nota, responsable)
SELECT
    9003, s.id, '2026-01-05 09:10:00', 'REPOSICION',
    s.cantidad, 0, s.cantidad,
    'Carga inicial de inventario demo', 'Administradora Demo'
FROM items_stock s
INNER JOIN formatos_libro f ON f.id = s.formato_libro_id
INNER JOIN libros l ON l.id = f.libro_id
WHERE l.isbn = 'DEMO-COLOR-001' AND f.formato = 'PASTA_BLANDA';

INSERT IGNORE INTO movimientos_inventario
    (id, item_stock_id, fecha, motivo, diferencia,
     cantidad_anterior, cantidad_nueva, nota, responsable)
SELECT
    9004, s.id, '2026-01-05 09:15:00', 'REPOSICION',
    s.cantidad, 0, s.cantidad,
    'Carga inicial de inventario demo', 'Administradora Demo'
FROM items_stock s
INNER JOIN formatos_libro f ON f.id = s.formato_libro_id
INNER JOIN libros l ON l.id = f.libro_id
WHERE l.isbn = 'DEMO-PRINCIPITO-001' AND f.formato = 'PASTA_BLANDA';

INSERT IGNORE INTO movimientos_inventario
    (id, item_stock_id, fecha, motivo, diferencia,
     cantidad_anterior, cantidad_nueva, nota, responsable)
SELECT
    9005, s.id, '2026-01-05 09:20:00', 'REPOSICION',
    s.cantidad, 0, s.cantidad,
    'Carga inicial de inventario demo', 'Administradora Demo'
FROM items_stock s
INNER JOIN formatos_libro f ON f.id = s.formato_libro_id
INNER JOIN libros l ON l.id = f.libro_id
WHERE l.isbn = 'DEMO-COSMOS-001' AND f.formato = 'PASTA_DURA';

INSERT IGNORE INTO movimientos_inventario
    (id, item_stock_id, fecha, motivo, diferencia,
     cantidad_anterior, cantidad_nueva, nota, responsable)
SELECT
    9006, s.id, '2026-01-05 09:25:00', 'REPOSICION',
    s.cantidad, 0, s.cantidad,
    'Carga inicial de inventario demo', 'Administradora Demo'
FROM items_stock s
INNER JOIN formatos_libro f ON f.id = s.formato_libro_id
INNER JOIN libros l ON l.id = f.libro_id
WHERE l.isbn = 'DEMO-CHOCOLATE-001' AND f.formato = 'PASTA_BLANDA';

INSERT IGNORE INTO movimientos_inventario
    (id, item_stock_id, fecha, motivo, diferencia,
     cantidad_anterior, cantidad_nueva, nota, responsable)
SELECT
    9007, s.id, '2026-01-05 09:30:00', 'REPOSICION',
    s.cantidad, 0, s.cantidad,
    'Carga inicial de inventario demo', 'Administradora Demo'
FROM items_stock s
INNER JOIN formatos_libro f ON f.id = s.formato_libro_id
INNER JOIN libros l ON l.id = f.libro_id
WHERE l.isbn = 'DEMO-NYARLA-001' AND f.formato = 'PASTA_DURA';

INSERT IGNORE INTO movimientos_inventario
    (id, item_stock_id, fecha, motivo, diferencia,
     cantidad_anterior, cantidad_nueva, nota, responsable)
SELECT
    9008, s.id, '2026-01-05 09:35:00', 'REPOSICION',
    s.cantidad, 0, s.cantidad,
    'Carga inicial de inventario demo', 'Administradora Demo'
FROM items_stock s
INNER JOIN formatos_libro f ON f.id = s.formato_libro_id
INNER JOIN libros l ON l.id = f.libro_id
WHERE l.isbn = 'DEMO-RAUD-001' AND f.formato = 'PASTA_DURA';

COMMIT;

-- ---------------------------------------------------------------------
-- 10. Resumen de la carga
-- ---------------------------------------------------------------------
SELECT 'usuarios' AS tabla, COUNT(*) AS filas
FROM usuarios WHERE id IN (9001, 9002, 9003, 9004, 9005)
UNION ALL
SELECT 'direcciones', COUNT(*)
FROM direcciones WHERE id IN (9001, 9002, 9003, 9004, 9005)
UNION ALL
SELECT 'carritos_compra', COUNT(*)
FROM carritos_compra WHERE id IN (9001, 9002, 9003, 9004)
UNION ALL
SELECT 'items_carrito', COUNT(*)
FROM items_carrito WHERE id IN (9001, 9002, 9003, 9004, 9005, 9006, 9007)
UNION ALL
SELECT 'ordenes_compra', COUNT(*)
FROM ordenes_compra WHERE id IN (9001, 9002, 9003, 9004, 9005, 9006, 9007, 9008)
UNION ALL
SELECT 'detalles_orden', COUNT(*)
FROM detalles_orden WHERE id IN (9001, 9002, 9003, 9004, 9005, 9006, 9007, 9008, 9009, 9010, 9011, 9012, 9013)
UNION ALL
SELECT 'pagos', COUNT(*)
FROM pagos WHERE id IN (9001, 9002, 9003, 9004, 9005, 9006, 9007, 9008)
UNION ALL
SELECT 'movimientos_inventario', COUNT(*)
FROM movimientos_inventario WHERE id IN (9001, 9002, 9003, 9004, 9005, 9006, 9007, 9008);

-- ---------------------------------------------------------------------
-- 11. Limpieza opcional
--     Descomenta este bloque si deseas eliminar los datos de esta guía.
--     El orden respeta las claves foráneas.
-- ---------------------------------------------------------------------
-- DELETE FROM movimientos_inventario WHERE id IN (9001, 9002, 9003, 9004, 9005, 9006, 9007, 9008);
-- DELETE FROM pagos WHERE id IN (9001, 9002, 9003, 9004, 9005, 9006, 9007, 9008);
-- DELETE FROM detalles_orden WHERE id IN (9001, 9002, 9003, 9004, 9005, 9006, 9007, 9008, 9009, 9010, 9011, 9012, 9013);
-- DELETE FROM ordenes_compra WHERE id IN (9001, 9002, 9003, 9004, 9005, 9006, 9007, 9008);
-- DELETE FROM items_carrito WHERE id IN (9001, 9002, 9003, 9004, 9005, 9006, 9007);
-- DELETE FROM carritos_compra WHERE id IN (9001, 9002, 9003, 9004);
-- DELETE FROM direcciones WHERE id IN (9001, 9002, 9003, 9004, 9005);
-- DELETE FROM usuarios WHERE id IN (9001, 9002, 9003, 9004, 9005);
