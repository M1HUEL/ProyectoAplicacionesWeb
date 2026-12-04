# Librería Raudskinna — Panel administrativo

Este repositorio **no es únicamente un backend**. Es una aplicación full stack que integra, en un mismo proyecto, el backend y el frontend del **panel administrativo** de la Librería Raudskinna.

- El **backend** está construido con Spring Boot, Spring Security, JWT, Spring Data JPA e Hibernate sobre MySQL.
- El **frontend del panel** se renderiza del lado del servidor con Thymeleaf, usando CSS y JavaScript propios servidos por la misma aplicación.
- La **API REST** bajo `/api/**` queda disponible para el storefront público, que vive en el repositorio separado `ecommerce-libros-frontend`.
- El **panel administrativo** bajo `/admin/**` está protegido con autenticación y permite gestionar libros, autores, editoriales, categorías, inventario, órdenes y usuarios.

En resumen: este proyecto contiene el panel administrativo completo (backend + frontend), además de la API que consume la tienda.

## Requisitos previos para la instalación

- JDK 21.
- MySQL 8 o compatible, con el servicio en ejecución.
- Maven Wrapper incluido en el repositorio (`mvnw` / `mvnw.cmd`).

## Pasos para configurar el entorno de desarrollo

1. Crear la base de datos:

   ```sql
   CREATE DATABASE IF NOT EXISTS libreria_raudskinna;
   ```

2. Definir las variables de entorno antes de iniciar:

   | Variable | Descripción |
   |---|---|
   | `DB_USERNAME` | Usuario de MySQL |
   | `DB_PASSWORD` | Contraseña de MySQL |
   | `JWT_SECRET` | Clave Base64 para firmar los JWT (mínimo 32 bytes) |
   | `RAUDSKINNA_ADMIN_PASSWORD` | Contraseña inicial del administrador |
   | `ARCHIVOS_PROVEEDOR` | Opcional; por defecto `local` |

   En PowerShell: `$env:DB_USERNAME = "valor"`. En Bash: `export DB_USERNAME=valor`.

3. Hibernate crea y actualiza las tablas automáticamente (`spring.jpa.hibernate.ddl-auto=update`).

## Instrucciones para ejecutar la aplicación

La misma aplicación sirve el backend, la API y el frontend del panel administrativo. Desde la raíz de este repositorio:

```powershell
.\mvnw.cmd spring-boot:run
```

```bash
bash ./mvnw spring-boot:run
```

URLs de la aplicación:

- Panel administrativo (frontend + backend): `http://localhost:8080/admin/login`
- API REST: `http://localhost:8080/api/**`

El storefront es un proyecto aparte: `ecommerce-libros-frontend`, servido con Live Server en `http://localhost:5500`. Ese frontend consume la API REST de esta aplicación.

Pruebas automatizadas:

```powershell
.\mvnw.cmd test
```

```bash
bash ./mvnw test
```

## Credenciales de prueba (cuando sean necesarias)

- **Administrador:** `admin@raudskinna.com`; contraseña igual al valor de `RAUDSKINNA_ADMIN_PASSWORD`.
- **Clientes:** registrar desde `http://localhost:5500/pages/registro.html` o con `POST /api/auth/registro`. Iniciar sesión con `POST /api/auth/login` y enviar el JWT como `Authorization: Bearer <token>`.

## Tecnologías utilizadas

Java 21, Spring Boot 4, Spring Security con JWT, Spring Data JPA, Hibernate, MySQL, Thymeleaf, Maven Wrapper y JUnit 5.

## Estructura general del proyecto

```text
.
├── pom.xml, mvnw, mvnw.cmd
├── Postman/                         colección y entorno de la API
└── src/
    ├── main/
    │   ├── java/com/itson/ProyectoAplicacionesWeb/
    │   │   ├── config/              seguridad e inicializadores
    │   │   ├── controller/          vistas del panel, /admin/** y API /api/**
    │   │   ├── dto/                 contratos de entrada y salida
    │   │   ├── exception/           manejo de errores
    │   │   ├── model/               entidades JPA
    │   │   ├── repository/          persistencia
    │   │   ├── service/             reglas de negocio
    │   │   └── storage/             almacenamiento local y Cloudinary
    │   └── resources/
    │       ├── templates/           vistas Thymeleaf del panel administrativo
    │       ├── static/              estilos, scripts e imágenes del panel
    │       └── application.properties
    └── test/java/...                pruebas automatizadas
```
