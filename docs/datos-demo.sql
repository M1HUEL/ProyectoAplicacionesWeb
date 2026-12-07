-- =====================================================================
-- Librería Raudskinna — Datos de demostración
-- ---------------------------------------------------------------------
-- Este script es autosuficiente: crea el catálogo de demostración
-- (categorías, autores, editoriales, libros, formatos y existencias)
-- y agrega usuarios, direcciones, carritos, órdenes, detalles, pagos
-- y movimientos de inventario.
--
-- Requisito:
--   Tener seleccionada la base de datos libreria_raudskinna.
--
-- El catálogo se inserta de forma idempotente. Si la aplicación ya lo
-- generó con el perfil "demo", los registros existentes se reutilizan
-- sin duplicarse ni modificar precios o existencias.
--
-- El resto del script es idempotente: usa INSERT IGNORE y IDs altos
-- (9001 en adelante) para no chocar con los datos existentes. Se puede
-- ejecutar más de una vez sin duplicar los registros creados por esta guía.
-- La limpieza opcional del final elimina los datos creados por esta guía
-- (excepto el catálogo, que se reutiliza de forma segura).
--
-- Credenciales de los clientes creados:
--   cliente1@demo.com  / Cliente123! (USER)
--   cliente2@demo.com  / Cliente123! (USER)
--   cliente3@demo.com  / Cliente123! (USER)
--   cliente4@demo.com  / Cliente123! (USER)
--
-- El administrador NO se crea en este script. DataInitializer lo
-- registra al arrancar la aplicación como admin@raudskinna.com,
-- usando la variable de entorno RAUDSKINNA_ADMIN_PASSWORD.
-- =====================================================================

USE libreria_raudskinna;

SET NAMES utf8mb4;

START TRANSACTION;

-- ---------------------------------------------------------------------
-- 0. Catálogo de demostración
--    Se inserta de forma idempotente. Si el perfil "demo" ya creó estos
--    registros, se reutilizan sin duplicarlos ni modificar precios o
--    existencias. Así el script también funciona sin el perfil "demo".
-- ---------------------------------------------------------------------

DROP TEMPORARY TABLE IF EXISTS tmp_catalogo_demo;

CREATE TEMPORARY TABLE tmp_catalogo_demo (
    isbn VARCHAR(20) NOT NULL PRIMARY KEY,
    titulo VARCHAR(200) NOT NULL,
    categoria VARCHAR(100) NOT NULL,
    autor VARCHAR(150) NOT NULL,
    editorial VARCHAR(150) NOT NULL,
    direccion_editorial VARCHAR(255),
    formato VARCHAR(30) NOT NULL,
    precio DECIMAL(10,2) NOT NULL,
    cantidad INT NOT NULL,
    stock_minimo INT NOT NULL,
    sinopsis TEXT,
    portada_url VARCHAR(500)
);

INSERT INTO tmp_catalogo_demo
    (isbn, titulo, categoria, autor, editorial, direccion_editorial,
     formato, precio, cantidad, stock_minimo, sinopsis, portada_url)
VALUES
    ('DEMO-RAUD-001', 'Rauðskinna - Edición especial del Tobarito', 'Ocultismo y Esoterismo', 'Gottskálk grimmi Nikulásson', 'Ediciones El Tobarito', 'Tobarito, Sonora, México', 'PASTA_DURA', 666.00, 13, 3, 'Edición ficticia de demostración inspirada en el legendario grimorio islandés atribuido a Gottskálk grimmi Nikulásson.', '/img/portadas/raudskinna.png'),
    ('DEMO-MALLEUS-001', 'Malleus Maleficarum', 'Demonología e Historia', 'Heinrich Kramer', 'Ediciones Raudskinna Demo', 'Editorial ficticia de demostración', 'PASTA_DURA', 589.00, 8, 2, 'Tratado histórico publicado en 1487, relacionado con los procesos de persecución de la brujería en Europa. Edición ficticia para demostración.', '/img/portadas/malleus-maleficarum.png'),
    ('DEMO-GALDRA-001', 'Galdrabók', 'Ocultismo y Esoterismo', 'Anónimo', 'Ediciones Raudskinna Demo', 'Editorial ficticia de demostración', 'PASTA_DURA', 479.00, 9, 2, 'Edición ficticia inspirada en el grimorio islandés de los siglos XVI y XVII, conocido por sus símbolos y fórmulas mágicas.', '/img/portadas/galdrabok.png'),
    ('DEMO-GIGAS-001', 'Codex Gigas', 'Manuscritos Medievales', 'Anónimo', 'Ediciones Raudskinna Demo', 'Editorial ficticia de demostración', 'PASTA_DURA', 899.00, 5, 1, 'Edición ficticia inspirada en el célebre manuscrito medieval conocido como la Biblia del Diablo.', '/img/portadas/codex-gigas.png'),
    ('DEMO-DRAGON-001', 'El Gran Grimorio (El Dragón Rojo)', 'Ocultismo y Esoterismo', 'Anónimo', 'Ediciones Raudskinna Demo', 'Editorial ficticia de demostración', 'PASTA_BLANDA', 399.00, 12, 3, 'Edición ficticia inspirada en una obra de la tradición ocultista europea, asociada con la magia ceremonial.', '/img/portadas/el-gran-grimorio.png'),
    ('DEMO-SALOMON-001', 'La llave menor de Salomón', 'Magia Ceremonial', 'Anónimo', 'Ediciones Raudskinna Demo', 'Editorial ficticia de demostración', 'PASTA_BLANDA', 429.00, 10, 2, 'Edición ficticia basada en la tradición de textos de magia ceremonial conocida como Lemegeton.', '/img/portadas/la-llave-menor-de-salomon.png'),
    ('DEMO-CIPRIANO-001', 'El libro de San Cipriano', 'Ocultismo y Esoterismo', 'Anónimo', 'Ediciones Raudskinna Demo', 'Editorial ficticia de demostración', 'PASTA_BLANDA', 349.00, 11, 3, 'Edición ficticia inspirada en las tradiciones populares de grimorios atribuidos a San Cipriano.', '/img/portadas/el-libro-de-san-cipriano.png'),
    ('DEMO-OERA-001', 'Oera Linda', 'Manuscritos y Textos Enigmáticos', 'Anónimo', 'Ediciones Raudskinna Demo', 'Editorial ficticia de demostración', 'PASTA_DURA', 549.00, 7, 2, 'Edición ficticia inspirada en el Oera Linda, texto presentado como una antigua crónica frisona y considerado una mistificación histórica del siglo XIX.', '/img/portadas/oera-linda.png'),
    ('DEMO-MONTANAS-001', 'En las montañas de la locura', 'Horror Cósmico', 'H. P. Lovecraft', 'Ediciones Raudskinna Demo', 'Editorial ficticia de demostración', 'PASTA_BLANDA', 389.00, 12, 3, 'Una expedición científica a la Antártida descubre vestigios de una civilización anterior a la humanidad y secretos que desafían la comprensión humana.', '/img/portadas/montanas-locura.png'),
    ('DEMO-COLOR-001', 'El color que cayó del cielo', 'Horror Cósmico', 'H. P. Lovecraft', 'Ediciones Raudskinna Demo', 'Editorial ficticia de demostración', 'PASTA_BLANDA', 299.00, 10, 2, 'Un meteorito cae cerca de una granja y provoca fenómenos inexplicables que transforman el entorno y amenazan a sus habitantes.', '/img/portadas/el-color-que-cayo-del-cielo.png'),
    ('DEMO-NYARLA-001', 'Nyarlathotep', 'Horror Cósmico', 'H. P. Lovecraft', 'Ediciones Raudskinna Demo', 'Editorial ficticia de demostración', 'PASTA_DURA', 279.00, 9, 2, 'Relato de horror cósmico sobre una enigmática figura que recorre el mundo anunciando sucesos extraordinarios y perturbadores.', '/img/portadas/nyarlathotep.png'),
    ('DEMO-ACECHA-001', 'El que acecha en la oscuridad', 'Horror Cósmico', 'H. P. Lovecraft', 'Ediciones Raudskinna Demo', 'Editorial ficticia de demostración', 'PASTA_BLANDA', 319.00, 8, 2, 'Un escritor investiga una iglesia abandonada en Providence y descubre un antiguo culto relacionado con una entidad que habita en la oscuridad.', '/img/portadas/el-que-acecha-en-la-oscuridad.png'),
    ('DEMO-TINDALOS-001', 'Los perros de Tíndalos', 'Horror Cósmico', 'Frank Belknap Long', 'Ediciones Raudskinna Demo', 'Editorial ficticia de demostración', 'PASTA_BLANDA', 329.00, 10, 2, 'Un investigador experimenta con la percepción del tiempo y descubre seres aterradores que acechan desde dimensiones ajenas a nuestra realidad.', '/img/portadas/los-perros-de-tindalos.png'),
    ('DEMO-NECRON-001', 'Necronomicón - Edición ficticia', 'Horror Cósmico', 'H. P. Lovecraft', 'Ediciones Raudskinna Demo', 'Editorial ficticia de demostración', 'PASTA_DURA', 666.00, 7, 2, 'Edición completamente ficticia inspirada en el Necronomicón, libro imaginario creado por H. P. Lovecraft dentro de su universo literario. No corresponde a un manuscrito histórico auténtico.', '/img/portadas/necronomicon.png'),
    ('DEMO-REMINA-001', 'Hellstar Remina', 'Manga y Horror', 'Junji Ito', 'Ediciones Raudskinna Demo', 'Editorial ficticia de demostración', 'PASTA_BLANDA', 399.00, 10, 3, 'Una estrella errante descubierta por un astrónomo amenaza con destruir la Tierra, mientras su hija Remina se convierte en objeto de una persecución aterradora.', '/img/portadas/hellstar-remina.png'),
    ('DEMO-PRINCIPITO-001', 'El principito', 'Literatura Infantil', 'Antoine de Saint-Exupéry', 'Ediciones Raudskinna Demo', 'Editorial ficticia de demostración', 'PASTA_BLANDA', 179.00, 15, 3, 'Un pequeño príncipe viaja entre planetas y reflexiona sobre la amistad, el amor y la naturaleza humana. Edición ficticia de demostración.', '/img/portadas/el-principito.png'),
    ('DEMO-ORGULLO-001', 'Orgullo y prejuicio', 'Romance Clásico', 'Jane Austen', 'Ediciones Raudskinna Demo', 'Editorial ficticia de demostración', 'PASTA_BLANDA', 249.00, 12, 3, 'Elizabeth Bennet y Fitzwilliam Darcy enfrentan sus diferencias personales y los prejuicios sociales de su época.', '/img/portadas/orgullo-y-prejuicio.png'),
    ('DEMO-PARAMO-001', 'Pedro Páramo', 'Literatura Mexicana', 'Juan Rulfo', 'Ediciones Raudskinna Demo', 'Editorial ficticia de demostración', 'PASTA_BLANDA', 229.00, 10, 2, 'Juan Preciado llega a Comala en busca de su padre y descubre un pueblo habitado por recuerdos, voces y presencias del pasado.', '/img/portadas/pedro-paramo.png'),
    ('DEMO-DUNE-001', 'Dune', 'Ciencia Ficción', 'Frank Herbert', 'Ediciones Raudskinna Demo', 'Editorial ficticia de demostración', 'PASTA_DURA', 499.00, 9, 2, 'Paul Atreides llega al planeta Arrakis, centro de conflictos políticos, religiosos y económicos relacionados con una sustancia extraordinaria.', '/img/portadas/dune.png'),
    ('DEMO-HOBBIT-001', 'El Hobbit', 'Fantasía', 'J. R. R. Tolkien', 'Ediciones Raudskinna Demo', 'Editorial ficticia de demostración', 'PASTA_DURA', 459.00, 11, 3, 'Bilbo Bolsón abandona la tranquilidad de su hogar para acompañar a un grupo de enanos en una aventura hacia la Montaña Solitaria.', '/img/portadas/el-hobbit.png'),
    ('DEMO-COSMOS-001', 'Cosmos', 'Divulgación Científica', 'Carl Sagan', 'Ediciones Raudskinna Demo', 'Editorial ficticia de demostración', 'PASTA_DURA', 449.00, 8, 2, 'Una exploración del universo, la historia de la ciencia y el lugar que ocupa la humanidad dentro del cosmos.', '/img/portadas/cosmos.png'),
    ('DEMO-CLEANCODE-001', 'Clean Code', 'Tecnología', 'Robert C. Martin', 'Ediciones Raudskinna Demo', 'Editorial ficticia de demostración', 'DIGITAL', 599.00, 0, 0, 'Obra sobre principios y prácticas para desarrollar código legible, mantenible y de mayor calidad. Presentación digital ficticia.', '/img/portadas/clean-code.png'),
    ('DEMO-CHOCOLATE-001', 'Como agua para chocolate', 'Literatura Contemporánea', 'Laura Esquivel', 'Ediciones Raudskinna Demo', 'Editorial ficticia de demostración', 'PASTA_BLANDA', 289.00, 10, 2, 'La historia de Tita combina amor, tradiciones familiares, cocina y elementos de realismo mágico en el México revolucionario.', '/img/portadas/como-agua-para-chocolate.png');

INSERT IGNORE INTO categorias (nombre, activo)
SELECT DISTINCT categoria, 1
FROM tmp_catalogo_demo;

INSERT INTO autores (nombre)
SELECT DISTINCT t.autor
FROM tmp_catalogo_demo t
WHERE NOT EXISTS (
    SELECT 1 FROM autores a WHERE a.nombre = t.autor
);

INSERT INTO editoriales (nombre, direccion)
SELECT DISTINCT t.editorial, t.direccion_editorial
FROM tmp_catalogo_demo t
WHERE NOT EXISTS (
    SELECT 1 FROM editoriales e WHERE e.nombre = t.editorial
);

INSERT IGNORE INTO libros
    (titulo, isbn, sinopsis, portada_url, numero_paginas,
     fecha_publicacion, activo, categoria_id, editorial_id)
SELECT t.titulo, t.isbn, t.sinopsis, t.portada_url, NULL,
       NULL, 1, c.id, e.id
FROM tmp_catalogo_demo t
INNER JOIN categorias c ON c.nombre = t.categoria
INNER JOIN editoriales e ON e.nombre = t.editorial
WHERE NOT EXISTS (
    SELECT 1 FROM libros l WHERE l.isbn = t.isbn
);

INSERT IGNORE INTO libros_autores (libro_id, autor_id)
SELECT l.id, a.id
FROM tmp_catalogo_demo t
INNER JOIN libros l ON l.isbn = t.isbn
INNER JOIN autores a ON a.nombre = t.autor;

INSERT IGNORE INTO formatos_libro (libro_id, formato, precio)
SELECT l.id, t.formato, t.precio
FROM tmp_catalogo_demo t
INNER JOIN libros l ON l.isbn = t.isbn;

INSERT IGNORE INTO items_stock
    (formato_libro_id, cantidad, stock_minimo)
SELECT f.id, t.cantidad, t.stock_minimo
FROM tmp_catalogo_demo t
INNER JOIN libros l ON l.isbn = t.isbn
INNER JOIN formatos_libro f
        ON f.libro_id = l.id AND f.formato = t.formato
WHERE t.formato <> 'DIGITAL';

DROP TEMPORARY TABLE tmp_catalogo_demo;

-- ---------------------------------------------------------------------
-- 0.1 Verificación del catálogo de demostración
-- ---------------------------------------------------------------------
SET @libros_demo = (
    SELECT COUNT(*)
    FROM libros
    WHERE isbn LIKE 'DEMO-%'
);

SELECT IF(
    @libros_demo >= 23,
    CONCAT('Catálogo demo listo: ', @libros_demo, ' libros.'),
    CONCAT(
        'ADVERTENCIA: se encontraron ', @libros_demo,
        ' libros demo. Revisa los INSERT anteriores.'
    )
) AS verificacion_catalogo;

-- ---------------------------------------------------------------------
-- 1. Usuarios clientes
--    Todos usan la contraseña Cliente123!
--    El administrador lo crea DataInitializer al arrancar.
-- ---------------------------------------------------------------------
INSERT IGNORE INTO usuarios
    (id, nombre, correo, telefono, contrasena, rol)
VALUES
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
    'Carga inicial de inventario demo', 'Administrador'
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
    'Carga inicial de inventario demo', 'Administrador'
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
    'Carga inicial de inventario demo', 'Administrador'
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
    'Carga inicial de inventario demo', 'Administrador'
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
    'Carga inicial de inventario demo', 'Administrador'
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
    'Carga inicial de inventario demo', 'Administrador'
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
    'Carga inicial de inventario demo', 'Administrador'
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
    'Carga inicial de inventario demo', 'Administrador'
FROM items_stock s
INNER JOIN formatos_libro f ON f.id = s.formato_libro_id
INNER JOIN libros l ON l.id = f.libro_id
WHERE l.isbn = 'DEMO-RAUD-001' AND f.formato = 'PASTA_DURA';

COMMIT;

-- ---------------------------------------------------------------------
-- 10. Resumen de la carga
-- ---------------------------------------------------------------------
SELECT 'libros demo' AS tabla, COUNT(*) AS filas
FROM libros WHERE isbn LIKE 'DEMO-%'
UNION ALL
SELECT 'formatos demo', COUNT(*)
FROM formatos_libro f
INNER JOIN libros l ON l.id = f.libro_id
WHERE l.isbn LIKE 'DEMO-%'
UNION ALL
SELECT 'items_stock demo', COUNT(*)
FROM items_stock s
INNER JOIN formatos_libro f ON f.id = s.formato_libro_id
INNER JOIN libros l ON l.id = f.libro_id
WHERE l.isbn LIKE 'DEMO-%'
UNION ALL
SELECT 'categorias demo', COUNT(DISTINCT c.id)
FROM categorias c
INNER JOIN libros l ON l.categoria_id = c.id
WHERE l.isbn LIKE 'DEMO-%'
UNION ALL
SELECT 'autores demo', COUNT(DISTINCT a.id)
FROM autores a
INNER JOIN libros_autores la ON la.autor_id = a.id
INNER JOIN libros l ON l.id = la.libro_id
WHERE l.isbn LIKE 'DEMO-%'
UNION ALL
SELECT 'editoriales demo', COUNT(DISTINCT e.id)
FROM editoriales e
INNER JOIN libros l ON l.editorial_id = e.id
WHERE l.isbn LIKE 'DEMO-%'
UNION ALL
SELECT 'usuarios' AS tabla, COUNT(*) AS filas
FROM usuarios WHERE id IN (9002, 9003, 9004, 9005)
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
-- DELETE FROM usuarios WHERE id IN (9002, 9003, 9004, 9005);
