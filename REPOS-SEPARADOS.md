# Repositorios Separados

Se dejaron tres carpetas hermanas listas para subir a GitHub como repositorios independientes:

```text
C:\Users\nruiz\Downloads\biblioteca-backend-repo
C:\Users\nruiz\Downloads\biblioteca-frontend-repo
C:\Users\nruiz\Downloads\biblioteca-database-repo
```

## Orden recomendado

1. Primero corre `biblioteca-database-repo`.
2. Despues corre `biblioteca-backend-repo`.
3. Por ultimo corre `biblioteca-frontend-repo`.

## Comandos

Terminal 1:

```powershell
cd C:\Users\nruiz\Downloads\biblioteca-database-repo
docker compose up --build
```

Terminal 2:

```powershell
cd C:\Users\nruiz\Downloads\biblioteca-backend-repo
docker compose up --build
```

Terminal 3:

```powershell
cd C:\Users\nruiz\Downloads\biblioteca-frontend-repo
docker compose up --build
```

## Como se conectan

La base se crea con Liquibase desde `biblioteca-database-repo`.

La base queda publicada en:

```text
localhost:25433
```

El backend, cuando corre con Docker desde su repo separado, usa:

```text
jdbc:postgresql://host.docker.internal:25433/biblioteca
```

Si corres el backend sin Docker con `mvn spring-boot:run`, usa:

```text
jdbc:postgresql://localhost:25433/biblioteca
```

El frontend consume el backend en:

```text
http://localhost:8080/api
```

## Links finales

```text
Base de datos: localhost:25433
Swagger:       http://localhost:8080/swagger-ui/index.html
Pagina web:    http://localhost:3000
```

Importante: si todavia esta corriendo el proyecto completo `biblioteca-app` con
su `docker-compose.yml`, va a ocupar los mismos puertos `25433`, `8080` y
`3000`. Para probar los tres repos separados, primero detiene el compose del
proyecto completo.
