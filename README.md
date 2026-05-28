# DevOps Despacho ISY1101 — Innovatech Chile

Sistema de gestión de despachos: frontend React (Vite) y microservicios Spring Boot (ventas + despachos) sobre MySQL.

## Estructura del monorepo

| Carpeta | Servicio | Puerto |
|---------|----------|--------|
| `front_despacho/` | SPA React + Nginx | **8080** |
| `back-Despachos_SpringBoot/Springboot-API-REST-DESPACHO/` | API despachos | **8081** |
| `back-Ventas_SpringBoot/Springboot-API-REST/` | API ventas | **8080** |

## Paso 1 — Contenedorización (IE1)

Cada servicio incluye un **Dockerfile multi-stage** con usuario **no root** y limpieza de capas intermedias.

### Decisiones técnicas

| Aspecto | Implementación |
|---------|----------------|
| Multi-stage | Build (Node/Maven) separado del runtime (Nginx/JRE) para reducir tamaño de imagen |
| Seguridad | Frontend: usuario `nginx` (imagen `nginxinc/nginx-unprivileged`). Backends: usuario `appuser` (UID 1001) |
| Puertos | Frontend `8080`, Ventas `8080`, Despachos `8081` |
| Variables | Backends: `DB_*`, `SERVER_PORT`. Frontend (build): `VITE_API_DESPACHOS_URL`, `VITE_API_VENTAS_URL` |

### Construir imágenes por separado

Desde la raíz del proyecto:

```bash
# Frontend
docker build -t innovatech/frontend-despacho:latest \
  --build-arg VITE_API_DESPACHOS_URL=http://localhost:8081 \
  --build-arg VITE_API_VENTAS_URL=http://localhost:8080 \
  ./front_despacho

# API Ventas
docker build -t innovatech/backend-ventas:latest \
  ./back-Ventas_SpringBoot/Springboot-API-REST

# API Despachos
docker build -t innovatech/backend-despachos:latest \
  ./back-Despachos_SpringBoot/Springboot-API-REST-DESPACHO
```

### Ejecutar un contenedor de backend (requiere MySQL accesible)

```bash
docker run --rm -p 8081:8081 \
  -e DB_ENDPOINT=host.docker.internal \
  -e DB_PORT=3306 \
  -e DB_NAME=despacho_db \
  -e DB_USERNAME=root \
  -e DB_PASSWORD=tu_password \
  innovatech/backend-despachos:latest
```

### Ejecutar frontend

```bash
docker run --rm -p 3000:8080 innovatech/frontend-despacho:latest
```

Abrir: `http://localhost:3000`

### Variables de entorno

Copiar `.env.example` a `.env` y ajustar valores. **No subir `.env` al repositorio.**

| Variable | Uso |
|----------|-----|
| `DB_ENDPOINT`, `DB_PORT`, `DB_NAME`, `DB_USERNAME`, `DB_PASSWORD` | Conexión MySQL (backends) |
| `VITE_API_DESPACHOS_URL` | URL base API despachos (build del frontend) |
| `VITE_API_VENTAS_URL` | URL base API ventas (build del frontend) |

> **Nota:** Las variables `VITE_*` se inyectan en **tiempo de compilación**. Si cambias las URLs de las APIs, debes reconstruir la imagen del frontend.

## Próximos pasos (EP2)

- **Paso 2:** `docker-compose.yml` con MySQL, redes, volúmenes y `depends_on`
- **Paso 3:** Pipeline GitHub Actions (rama `deploy`)
- **Paso 4:** Despliegue en AWS EC2 (frontend público, backend privado)

## Repositorio

[DevOps-Despacho_ISY1101](https://github.com/KhanIvall/DevOps-Despacho_ISY1101.git)
