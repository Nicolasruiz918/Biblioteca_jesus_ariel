# Puertos del Proyecto

Este archivo resume los puertos que usa la aplicacion Biblioteca App.

## Puertos principales

| Servicio | Puerto en tu maquina | Puerto dentro del contenedor | URL |
| --- | --- | --- | --- |
| Frontend | `3000` | `80` | `http://localhost:3000` |
| Backend Spring Boot | `8080` | `8080` | `http://localhost:8080` |
| API REST | `8080` | `8080` | `http://localhost:8080/api` |
| Swagger UI | `8080` | `8080` | `http://localhost:8080/swagger-ui/index.html` |
| OpenAPI JSON | `8080` | `8080` | `http://localhost:8080/v3/api-docs` |
| PostgreSQL | `25433` | `5432` | `localhost:25433` |
| Liquibase | No expone puerto | No expone puerto | Se ejecuta como servicio externo |

## De donde salen

Los puertos se definen en el archivo `.env`:

```text
POSTGRES_HOST_PORT=25433
BACKEND_PORT=8080
FRONTEND_PORT=3000
```

Y Docker Compose los usa en `docker-compose.yml`:

```text
postgres: 25433 -> 5432
backend:  8080  -> 8080
frontend: 3000  -> 80
```

## Como se conectan

El navegador abre el frontend en:

```text
http://localhost:3000
```

El frontend llama al backend en:

```text
http://localhost:8080/api
```

El backend se conecta a PostgreSQL.

En local usa:

```text
jdbc:postgresql://localhost:25433/biblioteca
```

Dentro de Docker usa:

```text
jdbc:postgresql://postgres:5432/biblioteca
```

La diferencia es que dentro de Docker el backend no llama a `localhost`, sino al
servicio llamado `postgres`.
