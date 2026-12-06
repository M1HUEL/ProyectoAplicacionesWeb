# Datos de demostración completos

Esta guía explica cómo cargar un conjunto de datos de prueba coherente y completo en la base de datos `libreria_raudskinna` de Librería Raudskinna.

El proyecto ya incluye un generador de catálogo: `CatalogoDemoService`, activado con el perfil `demo`. Ese generador crea libros, categorías, autores, editoriales, formatos y existencias, pero **no crea usuarios, direcciones, carritos, órdenes, pagos ni movimientos de inventario**. Por eso esta guía reutiliza el generador para el catálogo y usa un script SQL para completar la parte comercial.

## Qué datos se cargan

| Grupo | Cantidad | Origen |
|---|---:|---|
| Libros de demostración | 23 | Perfil `demo` (`CatalogoDemoService`) |
| Categorías, autores y editoriales | Según el catálogo demo | Perfil `demo` |
| Formatos y existencias | Según el catálogo demo | Perfil `demo` |
| Usuarios | 5 (1 administrador demo y 4 clientes) | `docs/datos-demo.sql` |
| Direcciones de envío | 5 | `docs/datos-demo.sql` |
| Carritos de compra | 4, con 7 artículos | `docs/datos-demo.sql` |
| Órdenes de compra | 8, en distintos estados | `docs/datos-demo.sql` |
| Detalles de orden | 13 | `docs/datos-demo.sql` |
| Pagos | 8 | `docs/datos-demo.sql` |
| Movimientos de inventario | 8 (carga inicial) | `docs/datos-demo.sql` |

Las órdenes incluyen casos físicos, mixtos y exclusivamente digitales. Las órdenes solo digitales no tienen dirección de envío, tal como permite el modelo.

## Requisitos

- JDK 21.
- MySQL 8 o compatible en ejecución.
- Base de datos `libreria_raudskinna` creada.
- Variables de entorno `DB_USERNAME` y `DB_PASSWORD`.
- Variable `RAUDSKINNA_ADMIN_PASSWORD` si todavía no existe la cuenta `admin@raudskinna.com`.

Hibernate crea y actualiza las tablas automáticamente (`spring.jpa.hibernate.ddl-auto=update`).

## Paso 1: cargar el catálogo con el perfil `demo`

El perfil `demo` es idempotente:

- Reutiliza los registros existentes.
- No duplica libros ni formatos.
- No modifica precios ya registrados.
- No restablece inventarios después de las ventas.

En PowerShell, desde la raíz del proyecto:

```powershell
$env:DB_USERNAME = "tu_usuario"
$env:DB_PASSWORD = "tu_contrasena"
$env:RAUDSKINNA_ADMIN_PASSWORD = "UnaContrasenaSegura"
$env:SPRING_PROFILES_ACTIVE = "demo"

.\mvnw.cmd spring-boot:run
```

Espera el mensaje `Catálogo de demostración verificado.` y detén la aplicación con `Ctrl+C`. Después desactiva el perfil para no ejecutar el inicializador en cada arranque:

```powershell
Remove-Item Env:SPRING_PROFILES_ACTIVE
```

También puedes usar la propiedad de Maven:

```powershell
.\mvnw.cmd spring-boot:run "-Dspring-boot.run.profiles=demo"
```

> El panel administrativo y la API REST comparten la misma base de datos. Basta con ejecutar el perfil `demo` desde cualquiera de los dos proyectos para que el catálogo quede disponible en ambos.

## Paso 2: ejecutar el script SQL

El script está en [`docs/datos-demo.sql`](datos-demo.sql). Debe ejecutarse **después** del paso 1, porque las órdenes y los carritos referencian los formatos del catálogo demo.

### Opción A: MySQL Workbench

1. Abre una conexión a `libreria_raudskinna`.
2. Abre `docs/datos-demo.sql`.
3. Ejecuta todo el script.

### Opción B: cliente `mysql`

Abre una sesión:

```powershell
& "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe" --default-character-set=utf8mb4 -u $env:DB_USERNAME -p libreria_raudskinna
```

Dentro de la sesión, ejecuta:

```sql
source C:/ruta/al/proyecto/docs/datos-demo.sql
```

La ruta debe apuntar a la ubicación real del archivo.

### Idempotencia

El script usa `INSERT IGNORE` e IDs altos (desde `9001`) para no chocar con los datos existentes. Se puede ejecutar más de una vez sin duplicar los registros que crea. No modifica el catálogo ni reinicia el inventario. Los registros nuevos que cree la aplicación continuarán desde el último ID insertado + 1; eso es normal y no afecta a la limpieza, que usa los IDs exactos de la guía.

## Credenciales de los usuarios creados

| Rol | Correo | Contraseña | Dónde usarlo |
|---|---|---|---|
| ADMIN | `admin.demo@raudskinna.com` | `Admin123!` | Panel administrativo y API |
| USER | `cliente1@demo.com` | `Cliente123!` | Storefront y API |
| USER | `cliente2@demo.com` | `Cliente123!` | Storefront y API |
| USER | `cliente3@demo.com` | `Cliente123!` | Storefront y API |
| USER | `cliente4@demo.com` | `Cliente123!` | Storefront y API |

La cuenta `admin@raudskinna.com` no se crea en este script. La crea `DataInitializer` al arrancar la aplicación, usando el valor de `RAUDSKINNA_ADMIN_PASSWORD`.

Las contraseñas están almacenadas como hashes BCrypt. Son credenciales exclusivamente de demostración; no deben reutilizarse en un entorno real.

## Detalle de las órdenes

| Orden | Cliente | Estado | Total | Contenido | Dirección | Pago |
|---:|---|---|---:|---|---|---|
| 9001 | María | `PENDIENTE` | 499.00 | Dune (física) | Sí | Transferencia / pendiente |
| 9002 | María | `PROCESANDO` | 798.00 | Dune + El color que cayó del cielo | Sí | Tarjeta / aprobado |
| 9003 | Carlos | `ENVIADO` | 758.00 | El Hobbit + El color que cayó del cielo | Sí | Tarjeta / aprobado |
| 9004 | Carlos | `ENTREGADO` | 1048.00 | Clean Code (digital) + Cosmos | Sí | Tarjeta / aprobado |
| 9005 | Ana | `ENTREGADO` | 537.00 | El principito (3 unidades) | Sí | Efectivo / aprobado |
| 9006 | Ana | `CANCELADO` | 888.00 | Clean Code (digital) + Como agua para chocolate | Sí | Tarjeta / rechazado |
| 9007 | Luis | `LISTO_PARA_DESCARGAR` | 599.00 | Clean Code (digital) | No | Transferencia / aprobado |
| 9008 | Luis | `PENDIENTE` | 738.00 | El Hobbit + Nyarlathotep | Sí | Efectivo / pendiente |

La orden `9004` es mixta y está entregada: contiene un formato digital y uno físico, por lo que permite probar la descarga digital junto con el historial de envío. La orden `9006` también es mixta, pero está cancelada: sirve para comprobar que una orden cancelada ya no permite descargar su formato digital. La orden `9007` es exclusivamente digital y está lista para descargar, por lo que no tiene dirección de envío.

## Verificación

El script termina con un resumen por tabla. Para comprobar que los totales de las órdenes coinciden con sus detalles y pagos:

```sql
SELECT
    o.id,
    u.correo,
    o.estado,
    o.total,
    COALESCE(SUM(d.cantidad * d.precio_unitario), 0) AS total_detalle,
    p.metodo,
    p.estado AS estado_pago
FROM ordenes_compra o
INNER JOIN usuarios u ON u.id = o.usuario_id
LEFT JOIN detalles_orden d ON d.orden_compra_id = o.id
LEFT JOIN pagos p ON p.orden_compra_id = o.id
WHERE o.id IN (9001, 9002, 9003, 9004, 9005, 9006, 9007, 9008)
GROUP BY o.id, u.correo, o.estado, o.total, p.metodo, p.estado
ORDER BY o.id;
```

`total` y `total_detalle` deben coincidir en todas las filas.

Para revisar los formatos digitales disponibles:

```sql
SELECT l.titulo, f.formato, f.precio
FROM formatos_libro f
INNER JOIN libros l ON l.id = f.libro_id
WHERE f.formato = 'DIGITAL'
ORDER BY l.titulo;
```

## Solución de problemas

| Síntoma | Causa probable | Solución |
|---|---|---|
| La verificación muestra `0 de 8 libros demo` | No se ejecutó el perfil `demo` o se está usando otra base de datos. | Ejecutar el paso 1 sobre `libreria_raudskinna`. |
| Falla el `INSERT` de `detalles_orden` con `formato_libro_id` nulo | El catálogo demo no existe o cambió un ISBN/formato. | Revisar `SELECT isbn FROM libros WHERE isbn LIKE 'DEMO-%';` y ejecutar el perfil `demo`. |
| La aplicación no arranca y pide la contraseña del administrador | No existe `admin@raudskinna.com` y falta la variable. | Definir `RAUDSKINNA_ADMIN_PASSWORD`. |
| Los IDs `9001`–`9013` ya están ocupados | La base de datos tiene datos propios en ese rango. | Usar una base limpia o cambiar los IDs en el script. |
| El perfil `demo` falla con `La categoría de demostración está inactiva` | Una categoría demo fue desactivada desde el panel. | Reactivarla desde el panel o ejecutar el script sobre una base que ya tenga el catálogo. |
| Los acentos se ven mal | La conexión no usa `utf8mb4`. | Usar `--default-character-set=utf8mb4` o ejecutar desde MySQL Workbench. |

## Limpieza

Al final de `docs/datos-demo.sql` hay un bloque comentado con los `DELETE` necesarios para eliminar únicamente los datos creados por esta guía. El orden respeta las claves foráneas. Descoméntalo solo si quieres volver a empezar.

## Archivos relacionados

- [`docs/datos-demo.sql`](datos-demo.sql): script de carga.
- `src/main/java/com/itson/ProyectoAplicacionesWeb/service/CatalogoDemoService.java`: generador del catálogo demo.
- `src/main/java/com/itson/ProyectoAplicacionesWeb/config/CatalogoDemoInitializer.java`: activación del generador con el perfil `demo`.
