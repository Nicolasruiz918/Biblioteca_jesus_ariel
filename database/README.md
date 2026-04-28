# Base de datos

Esta carpeta contiene la estructura versionada de PostgreSQL con Liquibase.
El archivo principal es `changelog-master.yaml`.

```text
database/
  01_ddl/
    changelog.yaml
    00_extensions/
      changelog.yaml
    01_schemas/
      changelog.yaml
    02_types/
      changelog.yaml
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
    changelog.yaml
    00_roles/
    01_grants/
    02_policies/
  04_tcl/
    changelog.yaml
    00_transaction_blocks/
    01_manual_recoveries/
  05_rollbacks/
    01_ddl/
    02_dml/
    03_dcl/
    04_tcl/
  docker/
    liquibase/
  docs/
  scripts/
  changelog-master.yaml
  docker-compose.yml
  liquibase.properties
  liquibase.properties.example
```

## Para que sirve cada carpeta

| Carpeta | Uso |
| --- | --- |
| `01_ddl` | Estructura de la base: tablas, indices, vistas, funciones y triggers. |
| `02_dml` | Datos: inserts iniciales, updates, deletes, upserts y parches. |
| `03_dcl` | Seguridad: roles, grants y politicas. |
| `04_tcl` | Transacciones manuales o recuperaciones controladas. |
| `05_rollbacks` | Scripts manuales para reversar cambios cuando aplique. |
| `docker/liquibase` | Configuracion auxiliar de Liquibase para Docker. |
| `docs` | Documentacion tecnica de base de datos. |
| `scripts` | Utilidades manuales que no son migraciones. |

## Orden de ejecucion

Liquibase lee los changelogs por niveles:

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

En la practica, hoy ejecuta los archivos en este orden:

1. Tablas.
2. Indices.
3. Datos iniciales.

Cada changelog de carpeta usa `sqlFile`, `labels`, `comment` y `rollback`, como
en la estructura recomendada.

El servicio `liquibase` de Docker Compose monta esta carpeta en
`/liquibase/changelog` y ejecuta `liquibase.properties`.

## Nota importante

Los archivos SQL conservan `logicalFilePath` para que Liquibase reconozca los
changesets anteriores aunque se haya reorganizado la estructura de carpetas.
