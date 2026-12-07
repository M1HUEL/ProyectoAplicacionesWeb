
# Librería Raudskinna — Panel administrativo

Este repositorio implementa el **panel administrativo** de Librería Raudskinna mediante una aplicación web desarrollada con Spring Boot, Spring MVC y Thymeleaf.

La aplicación integra la interfaz administrativa y su lógica de negocio en un mismo proyecto, siguiendo una arquitectura organizada en capas.

- **Interfaz de usuario:** utiliza Thymeleaf para generar páginas HTML del lado del servidor, junto con CSS y JavaScript para la presentación y las interacciones.
- **Lógica de negocio:** utiliza Spring MVC, controladores y servicios para procesar las operaciones administrativas.
- **Persistencia:** utiliza Spring Data JPA e Hibernate para acceder a una base de datos MySQL.
- **Seguridad:** utiliza Spring Security con autenticación mediante formulario, sesiones HTTP, control de acceso por rol `ADMIN`, contraseñas protegidas con BCrypt y protección CSRF.
- **Funcionalidades:** permite administrar libros, autores, editoriales, categorías, inventario, órdenes de compra y usuarios.

## Relación con los demás repositorios

Librería Raudskinna está organizada en tres proyectos:

| Repositorio | Responsabilidad | Puerto |
|---|---|---|
| `ProyectoAplicacionesWeb` | Panel administrativo con Spring MVC y Thymeleaf | `8081` |
| `ecommerce-libros-backend` | API REST de la tienda, con autenticación JWT | `8080` |
| `ecommerce-libros-frontend` | Storefront público desarrollado con HTML, CSS y JavaScript Vanilla | `5500` |

El panel administrativo y la API REST se ejecutan como aplicaciones independientes y utilizan la misma base de datos MySQL en el entorno de desarrollo.

El Storefront consume los servicios de `ecommerce-libros-backend` mediante peticiones HTTP realizadas con Fetch API.

**Acceso al panel administrativo:** `http://localhost:8081/admin/login`


## Requisitos previos para la instalación

Para ejecutar el panel administrativo se requiere:

- **Java Development Kit (JDK) 21**.
- **MySQL 8** o una versión compatible, con el servicio en ejecución.
- **Maven Wrapper**, incluido en el repositorio (`mvnw` y `mvnw.cmd`).
- Un navegador web moderno.

No es necesario instalar Maven globalmente, ya que el proyecto incluye Maven Wrapper.

## Configuración del entorno de desarrollo

### 1. Configurar la conexión a MySQL

La aplicación utiliza la base de datos `libreria_raudskinna`, mediante la siguiente configuración de `application.properties`:

```properties
spring.datasource.url=jdbc:mysql://localhost:3306/libreria_raudskinna?createDatabaseIfNotExist=true&useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC
spring.datasource.username=${DB_USERNAME}
spring.datasource.password=${DB_PASSWORD}
```

Es necesario definir las variables de entorno correspondientes al usuario y la contraseña de MySQL.

**En Linux (Bash):**

```bash
export DB_USERNAME="tu_usuario"
export DB_PASSWORD="tu_contrasena"
```

**En Windows (PowerShell):**

```powershell
$env:DB_USERNAME = "tu_usuario"
$env:DB_PASSWORD = "tu_contrasena"
```

Las variables deben estar disponibles en el entorno desde el cual se ejecuta Spring Boot.

La conexión está configurada para crear la base de datos automáticamente si no existe, siempre que el usuario de MySQL tenga los permisos necesarios.

Como alternativa, puede crearse manualmente:

```sql
CREATE DATABASE IF NOT EXISTS libreria_raudskinna;
```

Hibernate utiliza `spring.jpa.hibernate.ddl-auto=update` para crear o actualizar las tablas según las entidades JPA.

### 2. Configurar el almacenamiento de archivos (opcional)

El proyecto admite dos proveedores para el almacenamiento de portadas y archivos digitales:

- `local`: almacenamiento local, utilizado de manera predeterminada.
- `cloudinary`: almacenamiento mediante el servicio Cloudinary.

Para seleccionar el proveedor se utiliza la variable:

```bash
export ARCHIVOS_PROVEEDOR="local"
```

Si se utiliza Cloudinary, también deben configurarse las siguientes variables:

| Variable | Descripción |
|---|---|
| `CLOUDINARY_CLOUD_NAME` | Nombre de la nube de Cloudinary |
| `CLOUDINARY_API_KEY` | Clave de acceso a la API |
| `CLOUDINARY_API_SECRET` | Secreto de la API |
| `CLOUDINARY_SECURE_DISTRIBUTION` | Dominio de distribución personalizado (opcional) |

Las credenciales de servicios externos no deben almacenarse directamente en el código fuente ni publicarse en GitHub.

### 3. Consideraciones sobre la cuenta administrativa

El proyecto incluye `DataInitializer`, encargado de registrar una cuenta administrativa inicial cuando esta todavía no existe en la base de datos.

La cuenta se registra con el rol `ADMIN` y su contraseña se almacena utilizando BCrypt.

Si el usuario administrativo ya existe, el inicializador no modifica sus datos ni restablece su contraseña.

Las credenciales iniciales de demostración se describen en el apartado **Credenciales de prueba** de este README.


## Instrucciones para ejecutar la aplicación

El panel administrativo es una aplicación Spring Boot independiente que utiliza Spring MVC y Thymeleaf para generar sus vistas HTML.

### Ejecutar el panel administrativo

Desde la raíz del repositorio, con MySQL en ejecución y las variables de entorno configuradas:

**Linux (Bash):**

```bash
bash ./mvnw spring-boot:run
```

**Windows (PowerShell):**

```powershell
.\mvnw.cmd spring-boot:run
```

Cuando la aplicación termine de iniciar, acceder desde el navegador:

- **Inicio de sesión administrativo:** http://localhost:8081/admin/login
- **Panel principal:** http://localhost:8081/admin

El acceso a las funcionalidades administrativas requiere una cuenta con rol `ADMIN`.

### Relación con las otras aplicaciones

El sistema Librería Raudskinna se compone de tres aplicaciones independientes:

- **Panel administrativo (puerto 8081):** gestiona libros, categorías, autores, editoriales, inventario, órdenes y usuarios mediante Spring MVC y Thymeleaf.
- **Backend REST (puerto 8080):** proporciona los servicios HTTP que consume la tienda pública y utiliza autenticación JWT.
- **Storefront (puerto 5500):** interfaz pública desarrollada con HTML, CSS y JavaScript Vanilla; consume el backend REST mediante Fetch API.

El panel administrativo y el backend REST comparten la base de datos `libreria_raudskinna` en el entorno local.

Para ejecutar las otras aplicaciones, consultar sus respectivos repositorios:

- [Backend REST](https://github.com/M1HUEL/ecommerce-libros-backend)
- [Storefront](https://github.com/M1HUEL/ecommerce-libros-frontend)

**Nota:** para utilizar solamente el panel administrativo no es necesario iniciar el Storefront ni el backend REST. Sin embargo, para demostrar el sistema completo deben ejecutarse los componentes correspondientes.

### Ejecutar las pruebas automatizadas

Desde la raíz de este repositorio:

**Linux (Bash):**

```bash
bash ./mvnw test
```

**Windows (PowerShell):**

```powershell
.\mvnw.cmd test
```

Las pruebas permiten verificar el comportamiento de los componentes implementados, incluyendo servicios, controladores y persistencia según el tipo de prueba.


## Credenciales de prueba

El proyecto incluye una cuenta administrativa inicial para facilitar las pruebas y la demostración del sistema.

| Campo | Valor |
|---|---|
| Correo electrónico | `admin@raudskinna.com` |
| Contraseña inicial | `admin123` |
| Rol | `ADMIN` |
| URL de acceso | `http://localhost:8081/admin/login` |

### Inicialización del administrador

La clase `DataInitializer` comprueba, durante el arranque de Spring Boot, si existe un usuario con el correo `admin@raudskinna.com`.

- Si no existe, crea la cuenta con rol `ADMIN`.
- La contraseña inicial se codifica mediante BCrypt antes de almacenarse en MySQL.
- Si la cuenta ya existe, no crea otra ni modifica su contraseña.
- Reiniciar la aplicación no restablece las credenciales de una cuenta existente.

**Importante:** `admin123` es una contraseña inicial destinada exclusivamente a demostración en un entorno local. No debe utilizarse en producción.

Si la cuenta ya existía y su contraseña fue modificada, se deberá utilizar la contraseña vigente en la base de datos.

### Autenticación del panel

El panel utiliza Spring Security con autenticación mediante formulario y sesiones HTTP.

El acceso a las rutas administrativas está restringido a usuarios con rol `ADMIN`.

La autenticación JWT utilizada por el Storefront pertenece al backend REST independiente y se documenta en su propio repositorio.


## Tecnologías utilizadas

| Tecnología | Uso en el proyecto |
|---|---|
| Java 21 | Lenguaje de programación principal |
| Spring Boot 4 | Configuración y ejecución de la aplicación |
| Spring MVC | Procesamiento de solicitudes HTTP y controladores |
| Thymeleaf | Generación de vistas HTML del lado del servidor |
| Spring Security | Autenticación, autorización, sesiones HTTP y protección CSRF |
| Spring Data JPA | Acceso a datos mediante repositorios |
| Hibernate | Mapeo objeto-relacional (ORM) |
| MySQL 8 | Persistencia de datos |
| Lombok | Reducción de código repetitivo en las clases Java |
| HTML, CSS y JavaScript | Presentación e interacciones de la interfaz administrativa |
| Cloudinary SDK | Almacenamiento externo opcional de archivos |
| Maven Wrapper | Compilación, ejecución y gestión de dependencias |
| JUnit 5 y herramientas de prueba de Spring | Pruebas automatizadas |

## Estructura general del proyecto

```text
ProyectoAplicacionesWeb/
├── .mvn/                       # Configuración de Maven Wrapper
├── docs/
│   ├── DATOS-DEMO.md           # Guía de datos de demostración
│   └── datos-demo.sql          # Script SQL complementario
├── Postman/                    # Colecciones y entorno de pruebas HTTP
├── src/
│   ├── main/
│   │   ├── java/com/itson/ProyectoAplicacionesWeb/
│   │   │   ├── config/         # Seguridad y configuración de Spring
│   │   │   ├── controller/     # Controladores HTTP y vistas administrativas
│   │   │   ├── dto/            # Objetos de transferencia de datos
│   │   │   ├── exception/      # Manejo de excepciones
│   │   │   ├── model/          # Entidades JPA y relaciones
│   │   │   ├── repository/     # Acceso a datos
│   │   │   ├── service/        # Reglas y validaciones de negocio
│   │   │   ├── storage/        # Gestión de almacenamiento de archivos
│   │   │   └── Application.java
│   │   └── resources/
│   │       ├── descargas/      # Recursos de descarga
│   │       ├── static/         # CSS, JavaScript e imágenes
│   │       ├── templates/      # Plantillas HTML de Thymeleaf
│   │       └── application.properties
│   └── test/                   # Pruebas automatizadas
├── PROYECTO.md                 # Documentación técnica complementaria
├── README.md                   # Instalación, configuración y ejecución
├── mvnw                        # Maven Wrapper para Linux
├── mvnw.cmd                    # Maven Wrapper para Windows
└── pom.xml                     # Dependencias y configuración de Maven
```

## Arquitectura del panel administrativo

El proyecto organiza sus responsabilidades mediante las siguientes capas:

- **Controller:** recibe las solicitudes HTTP, interactúa con los servicios y prepara los datos que requieren las vistas.
- **Service:** implementa las reglas de negocio, validaciones y operaciones transaccionales.
- **Repository:** proporciona acceso a MySQL mediante Spring Data JPA.
- **Model:** contiene las entidades JPA y sus relaciones, manteniendo las reglas de negocio fuera de ellas.
- **View:** utiliza plantillas Thymeleaf para presentar la información al administrador.

Los formularios administrativos utilizan el patrón POST/Redirect/GET para procesar operaciones y evitar reenvíos accidentales al actualizar el navegador.

## Documentación complementaria

El repositorio incluye los siguientes recursos adicionales:

- [Documentación técnica del proyecto](PROYECTO.md): arquitectura, modelo de datos, seguridad, funcionalidades y pruebas.
- [Guía de datos de demostración](docs/DATOS-DEMO.md): instrucciones para preparar un catálogo y operaciones comerciales de prueba.
- [Script SQL de demostración](docs/datos-demo.sql): registros de ejemplo para la base de datos.
- [Colecciones Postman](Postman/): recursos de pruebas HTTP conservados en el repositorio.

**Nota:** parte de la documentación complementaria corresponde a etapas anteriores del desarrollo y puede describir la API REST antes de su separación en otro repositorio. La descripción actual de los componentes y sus responsabilidades se encuentra en este README.

Antes de ejecutar scripts de demostración sobre una base de datos existente, realizar un respaldo o utilizar una base de datos de pruebas.
