# Biblioteca App

Aplicacion full stack para gestionar usuarios, libros y prestamos de una
biblioteca. Incluye backend con Spring Boot y Lombok, frontend en
HTML/CSS/JavaScript, PostgreSQL, Liquibase, Swagger y GitHub Actions.

## Links principales

Cuando el proyecto esta corriendo localmente:

| Servicio | Link |
| --- | --- |
| Pagina web | `http://localhost:3000` |
| Backend API | `http://localhost:8080/api` |
| Swagger UI | `http://localhost:8080/swagger-ui/index.html` |
| OpenAPI JSON | `http://localhost:8080/v3/api-docs` |
| PostgreSQL | `localhost:25433` |

## Documentos utiles

| Documento | Para que sirve |
| --- | --- |
| `PUERTOS.md` | Explica todos los puertos del proyecto. |
| `CONEXIONES.md` | Explica donde se conectan frontend, backend y base de datos. |
| `database/README.md` | Explica la estructura de Liquibase y base de datos. |

## Estructura del proyecto

```text
biblioteca-app/
  .github/
    workflows/
      ci.yml
  backend/
    pom.xml
    Dockerfile
    src/main/java/com/biblioteca/
    src/main/resources/
      application.yml
  frontend/
    Dockerfile
    nginx.conf
    package.json
    scripts/
    src/
  database/
    changelog-master.yaml
    01_ddl/
    02_dml/
    03_dcl/
    04_tcl/
    05_rollbacks/
    docker/
    docs/
    scripts/
    liquibase.properties
    liquibase.properties.example
  docker-compose.yml
  .env
  README.md
  PUERTOS.md
  CONEXIONES.md
```

## Como se conectan las partes

```text
Frontend http://localhost:3000
        |
        | fetch HTTP
        v
Backend Spring Boot http://localhost:8080/api
        |
        | Spring Data JPA / JDBC
        v
PostgreSQL localhost:25433
        ^
        |
Liquibase crea tablas, indices y datos iniciales
```

Archivos clave de conexion:

| Conexion | Archivo |
| --- | --- |
| Frontend hacia backend | `frontend/src/services/api.js` |
| Backend hacia PostgreSQL | `backend/src/main/resources/application.yml` |
| Docker conecta servicios | `docker-compose.yml` |
| Variables de puertos y credenciales | `.env` |
| Liquibase hacia PostgreSQL | `database/liquibase.properties` |
| CORS frontend/backend | `backend/src/main/java/com/biblioteca/config/WebConfig.java` |

El frontend llama por defecto a:

```text
http://localhost:8080/api
```

El backend en local usa por defecto:

```text
jdbc:postgresql://localhost:25433/biblioteca
```

Dentro de Docker Compose usa:

```text
jdbc:postgresql://postgres:5432/biblioteca
```

## Puertos

| Servicio | Puerto en tu maquina | Puerto interno |
| --- | --- | --- |
| Frontend | `3000` | `80` |
| Backend | `8080` | `8080` |
| PostgreSQL | `25433` | `5432` |
| Liquibase | No expone puerto | No expone puerto |

Los valores salen del archivo `.env`:

```text
POSTGRES_HOST_PORT=25433
BACKEND_PORT=8080
FRONTEND_PORT=3000
```

## Base de datos y Liquibase

La estructura de base de datos sigue el orden recomendado por carpetas:

```text
database/
  changelog-master.yaml
  01_ddl/
    changelog.yaml
    00_extensions/
    01_schemas/
    02_types/
    03_tables/
      changelog.yaml
      001_create_usuarios.sql
      002_create_libros.sql
      003_create_prestamos.sql
    04_views/
    05_materialized_views/
    06_functions/
    07_procedures/
    08_triggers/
    09_indexes/
      changelog.yaml
      001_create_indexes.sql
  02_dml/
    changelog.yaml
    00_inserts/
      changelog.yaml
      001_insert_usuarios.sql
      002_insert_libros.sql
      003_insert_prestamos.sql
    01_updates/
    02_deletes/
    03_upserts/
    04_patches/
  03_dcl/
  04_tcl/
  05_rollbacks/
```

El orden de ejecucion es:

```text
changelog-master.yaml
  -> 01_ddl/changelog.yaml
      -> 03_tables/changelog.yaml
      -> 09_indexes/changelog.yaml
  -> 02_dml/changelog.yaml
      -> 00_inserts/changelog.yaml
  -> 03_dcl/changelog.yaml
  -> 04_tcl/changelog.yaml
```

Cada carpeta importante tiene su propio `changelog.yaml`. Los changelogs usan
`changeSet`, `logicalFilePath`, `labels`, `comment`, `sqlFile` y `rollback`.

La carpeta `database/` es la unica fuente oficial de migraciones. El backend no
guarda una copia de los changelogs y no ejecuta Liquibase al arrancar:

```yaml
spring:
  liquibase:
    enabled: false
```

## Backend Spring Boot

El backend expone una API REST para:

- `usuarios`
- `libros`
- `prestamos`

Dependencias principales del backend:

| Dependencia | Uso |
| --- | --- |
| Spring Web | Expone los endpoints REST. |
| Spring Data JPA | Conecta entidades y repositorios con PostgreSQL. |
| Spring Validation | Valida los datos de entrada. |
| PostgreSQL Driver | Permite conectarse a PostgreSQL. |
| Springdoc OpenAPI | Genera Swagger UI y OpenAPI JSON. |
| Lombok | Reduce codigo repetitivo como getters, setters y constructores. |

Capas principales:

| Carpeta | Funcion |
| --- | --- |
| `controller/` | Recibe peticiones HTTP. |
| `service/` | Contiene reglas de negocio. |
| `repository/` | Consulta y guarda en la base con Spring Data JPA. |
| `entity/` | Representa tablas de PostgreSQL. |
| `dto/` | Define datos de entrada y salida de la API. |
| `mapper/` | Convierte entre entidades y DTOs. |
| `exception/` | Maneja errores de forma ordenada. |
| `config/` | Configura CORS y Swagger/OpenAPI. |

Swagger esta disponible en:

```text
http://localhost:8080/swagger-ui/index.html
```

## Frontend

El frontend es una aplicacion web simple sin framework pesado.

Archivos clave:

| Archivo | Funcion |
| --- | --- |
| `frontend/src/index.html` | HTML principal. |
| `frontend/src/index.js` | Punto de entrada. |
| `frontend/src/App.js` | Define las pestañas Usuarios, Libros y Prestamos. |
| `frontend/src/pages/CrudPage.js` | Arma formulario, busqueda, tabla y acciones. |
| `frontend/src/services/api.js` | Conecta el frontend con el backend. |
| `frontend/src/styles.css` | Estilos visuales. |

La pagina permite guardar, buscar, actualizar y borrar datos.

## Operaciones CRUD

| Recurso | Accion | Metodo | Ruta |
| --- | --- | --- | --- |
| Usuarios | Buscar todos | GET | `/api/usuarios` |
| Usuarios | Buscar por id | GET | `/api/usuarios/{id}` |
| Usuarios | Guardar | POST | `/api/usuarios` |
| Usuarios | Actualizar | PUT | `/api/usuarios/{id}` |
| Usuarios | Borrar | DELETE | `/api/usuarios/{id}` |
| Libros | Buscar todos | GET | `/api/libros` |
| Libros | Buscar por id | GET | `/api/libros/{id}` |
| Libros | Guardar | POST | `/api/libros` |
| Libros | Actualizar | PUT | `/api/libros/{id}` |
| Libros | Borrar | DELETE | `/api/libros/{id}` |
| Prestamos | Buscar todos | GET | `/api/prestamos` |
| Prestamos | Buscar por id | GET | `/api/prestamos/{id}` |
| Prestamos | Guardar | POST | `/api/prestamos` |
| Prestamos | Actualizar | PUT | `/api/prestamos/{id}` |
| Prestamos | Borrar | DELETE | `/api/prestamos/{id}` |

## Ejecutar con Docker Compose

Desde la raiz del proyecto:

```bash
docker compose up --build
```

Esto levanta:

1. PostgreSQL.
2. Liquibase.
3. Backend Spring Boot.
4. Frontend.

Despues abre:

```text
http://localhost:3000
```

Para borrar la base y empezar desde cero:

```bash
docker compose down -v
docker compose up --build
```

## Ejecutar todo con una sola linea

Tambien puedes levantar todo con este atajo. Por dentro usa el mismo
`docker-compose.yml`, por eso Docker Desktop muestra los servicios agrupados
igual que cuando ejecutas `docker compose up` manualmente:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\start-all.ps1
```

El script usa los mismos nombres principales del proyecto:

```text
biblioteca_postgres
biblioteca_backend
biblioteca_frontend
```

Si algun puerto esta ocupado y quieres que el script lo libere automaticamente:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\start-all.ps1 -FreePorts
```

Cuando termine, abre:

```text
http://localhost:3000
```

Para apagar los contenedores creados por ese script:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\stop-all.ps1
```

## Ejecutar local sin Docker Compose

Necesitas PostgreSQL corriendo con:

```text
database: biblioteca
user: biblioteca_user
password: biblioteca_pass
port: 25433
```

Ejecuta primero las migraciones desde la carpeta `database/`:

```powershell
docker run --rm `
  -v "${PWD}\database:/liquibase/changelog" `
  -w /liquibase/changelog `
  liquibase/liquibase:4.29 `
  --url=jdbc:postgresql://host.docker.internal:25433/biblioteca `
  --username=biblioteca_user `
  --password=biblioteca_pass `
  --changelog-file=changelog-master.yaml `
  update
```

Backend:

```powershell
cd backend
$env:SPRING_DATASOURCE_URL="jdbc:postgresql://localhost:25433/biblioteca"
$env:SPRING_DATASOURCE_USERNAME="biblioteca_user"
$env:SPRING_DATASOURCE_PASSWORD="biblioteca_pass"
mvn spring-boot:run
```

Frontend:

```powershell
cd frontend
npm ci
npm start
```

## GitHub Actions

El workflow esta en:

```text
.github/workflows/ci.yml
```

Se ejecuta en `push`, `pull_request` y manualmente con `workflow_dispatch`.
No usa `docker-compose`; el job levanta PostgreSQL como servicio, ejecuta
Liquibase desde `database/changelog-master.yaml`, compila el backend, valida el
frontend, arranca la API, prueba Swagger, prueba CRUD real y verifica que el
frontend responda.

## Ejemplos JSON

Crear usuario:

```json
{
  "nombre": "Maria Perez",
  "correo": "maria.perez@biblioteca.com",
  "telefono": "3105557788"
}
```

Crear libro:

```json
{
  "titulo": "Arquitectura limpia",
  "autor": "Robert C. Martin",
  "isbn": "978-0134494166",
  "categoria": "Programacion",
  "disponible": true
}
```

Crear prestamo:

```json
{
  "usuarioId": 1,
  "libroId": 2,
  "fechaPrestamo": "2026-04-24",
  "fechaDevolucion": null,
  "estado": "PRESTADO"
}
```

## Notas

- `database/databasechangelog.csv` no hace parte del proyecto y esta ignorado.
- Los logs locales se unificaron en `local-services.log`, pero no son necesarios
  para ejecutar la aplicacion.
- La tabla real `DATABASECHANGELOG` dentro de PostgreSQL la maneja Liquibase y
  no se debe borrar normalmente.
