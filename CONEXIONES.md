# Conexiones del Proyecto

Este documento explica en que parte del proyecto se configuran las conexiones
entre frontend, backend, base de datos y Liquibase.

## Resumen

```text
Frontend
  -> llama al Backend por URL HTTP

Backend
  -> se conecta a PostgreSQL por JDBC

Liquibase
  -> crea tablas y datos iniciales en PostgreSQL

Docker Compose
  -> levanta y conecta todos los servicios
```

## Frontend hacia Backend

Archivo:

```text
frontend/src/services/api.js
```

Aqui esta la URL base que usa la pagina web para llamar al backend:

```js
export const API_BASE = window.BIBLIOTECA_API_URL || storedApiUrl || 'http://localhost:8080/api';
```

Eso significa que cuando el usuario guarda, busca, actualiza o borra datos, el
frontend hace peticiones a:

```text
http://localhost:8080/api
```

Ejemplos:

```text
GET    http://localhost:8080/api/usuarios
POST   http://localhost:8080/api/libros
PUT    http://localhost:8080/api/prestamos/1
DELETE http://localhost:8080/api/usuarios/1
```

## Backend hacia Base de Datos

Archivo:

```text
backend/src/main/resources/application.yml
```

Aqui Spring Boot define la conexion a PostgreSQL:

```yaml
spring:
  datasource:
    url: ${SPRING_DATASOURCE_URL:jdbc:postgresql://localhost:25433/biblioteca}
    username: ${SPRING_DATASOURCE_USERNAME:biblioteca_user}
    password: ${SPRING_DATASOURCE_PASSWORD:biblioteca_pass}
```

En local, si no pasas variables de entorno, usa:

```text
jdbc:postgresql://localhost:25433/biblioteca
```

Eso conecta el backend con PostgreSQL desde tu maquina.

## Conexion dentro de Docker Compose

Archivo:

```text
docker-compose.yml
```

En Docker Compose, el backend no usa `localhost` para conectarse a PostgreSQL.
Usa el nombre del servicio:

```yaml
SPRING_DATASOURCE_URL: jdbc:postgresql://postgres:${POSTGRES_PORT}/${POSTGRES_DB}
```

`postgres` es el nombre del servicio definido en el mismo `docker-compose.yml`:

```yaml
services:
  postgres:
```

Por eso dentro de Docker la conexion queda asi:

```text
jdbc:postgresql://postgres:5432/biblioteca
```

## Variables de Entorno

Archivo:

```text
.env
```

Aqui estan los valores que usa Docker Compose:

```text
POSTGRES_DB=biblioteca
POSTGRES_USER=biblioteca_user
POSTGRES_PASSWORD=biblioteca_pass
POSTGRES_PORT=5432
POSTGRES_HOST_PORT=25433

BACKEND_PORT=8080
FRONTEND_PORT=3000
```

Docker Compose toma esos valores para crear la base de datos, exponer los
puertos y pasar las credenciales al backend.

## Liquibase hacia PostgreSQL

Archivo:

```text
database/liquibase.properties
```

Este archivo lo usa el servicio `liquibase` de Docker Compose:

```properties
changeLogFile=changelog-master.yaml
url=jdbc:postgresql://postgres:5432/biblioteca
username=biblioteca_user
password=biblioteca_pass
driver=org.postgresql.Driver
```

Liquibase usa esa conexion para crear las tablas, indices y datos iniciales en
PostgreSQL.

## Changelog de Liquibase

Archivo principal:

```text
database/changelog-master.yaml
```

Ese archivo llama a los demas changelogs:

```text
01_ddl/changelog.yaml
02_dml/changelog.yaml
03_dcl/changelog.yaml
04_tcl/changelog.yaml
```

La carpeta `database/` es la unica fuente oficial de migraciones. El backend no
guarda una copia empaquetada de los changelogs y tiene Liquibase desactivado en
`application.yml`.

## CORS entre Frontend y Backend

Archivo:

```text
backend/src/main/java/com/biblioteca/config/WebConfig.java
```

Aqui el backend permite que el frontend del navegador pueda hacer peticiones:

```java
allowedOrigins("http://localhost:3000", "http://127.0.0.1:3000")
```

Sin esta configuracion, el navegador podria bloquear las peticiones del frontend
al backend por seguridad.

## Mapa Final

```text
frontend/src/services/api.js
  Frontend -> Backend

backend/src/main/resources/application.yml
  Backend -> PostgreSQL

docker-compose.yml
  Docker conecta postgres, liquibase, backend y frontend

.env
  Variables de puertos, usuario, password y nombre de base

database/liquibase.properties
  Liquibase -> PostgreSQL

database/changelog-master.yaml
  Orden de scripts de base de datos

backend/src/main/java/com/biblioteca/config/WebConfig.java
  Permiso CORS para que el frontend llame al backend
```
