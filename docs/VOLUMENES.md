# Justificación técnica: volúmenes Docker (IE3)

## Contexto

En el stack de Innovatech Chile, la información crítica reside en **MySQL** (ventas y despachos). Si el contenedor de la base de datos se elimina sin persistencia, se pierden los datos de negocio.

## Decisión: **named volume** para MySQL

En `docker-compose.yml` usamos:

```yaml
volumes:
  mysql_data:
    name: innovatech-mysql-data
```

Montado en el servicio `mysql` como:

```yaml
volumes:
  - mysql_data:/var/lib/mysql
```

## Comparación: bind mount vs named volume

| Criterio | Bind mount (`./data:/var/lib/mysql`) | Named volume (`mysql_data:/var/lib/mysql`) |
|----------|--------------------------------------|--------------------------------------------|
| Ubicación | Ruta fija en el host del desarrollador | Gestionada por Docker en su área de almacenamiento |
| Portabilidad | Depende del SO y permisos locales (Windows/Linux/Mac) | Igual comportamiento en cualquier máquina con Docker |
| Seguridad | Expone archivos del host; riesgo de permisos incorrectos | Aislado del filesystem del usuario |
| Backup / restore | Manual sobre carpeta del proyecto | `docker volume inspect`, plugins y políticas estándar |
| Uso típico | Scripts SQL locales, dumps de desarrollo | **Datos de producción y persistencia de BD** |

## Por qué no bind mount para la BD

1. **Equipos heterogéneos:** En una dupla con Windows y Linux, un bind mount puede fallar por rutas o permisos distintos.
2. **Principio de mínimo acoplamiento:** Los datos de MySQL no deben mezclarse con el código fuente del repositorio.
3. **Ciclo de vida del contenedor:** Un `docker compose down` sin `-v` conserva el named volume; al recrear el servicio `mysql`, los datos siguen disponibles.

## Bind mount usado de forma acotada

Sí usamos bind mount **solo de lectura** para scripts de inicialización:

```yaml
- ./docker/mysql/init:/docker-entrypoint-initdb.d:ro
```

Esto es correcto porque:

- No almacena datos transaccionales, solo scripts versionados en Git.
- Se ejecuta una vez al crear el volumen vacío.
- Facilita semillas de datos de prueba sin tocar el volumen de datos.

## Argumento para la defensa oral

> Elegimos un **named volume** para `/var/lib/mysql` porque garantiza persistencia desacoplada del host, portabilidad entre entornos y alineación con buenas prácticas DevOps (infraestructura inmutable, datos en capa de almacenamiento gestionada). El bind mount lo reservamos para configuración inicial versionada, no para el estado mutable de la base de datos.

## Comandos útiles

```bash
# Ver el volumen
docker volume inspect innovatech-mysql-data

# Levantar el stack
docker compose up --build -d

# Detener sin borrar datos
docker compose down

# Detener y eliminar volúmenes (¡borra la BD!)
docker compose down -v
```
