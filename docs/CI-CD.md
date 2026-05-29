# Pipeline CI/CD — Paso 3 (IE4)

## Flujo automatizado

```mermaid
flowchart LR
  Push[push rama deploy] --> Build[Build Docker]
  Build --> ECR[Push Amazon ECR]
  ECR --> FE[Deploy EC2 Frontend]
  ECR --> BE[Deploy EC2 Backend]
```

| Fase | Job GitHub Actions | Descripción |
|------|-------------------|-------------|
| **Build** | `build-push-*` | Construye imagen con `docker/build-push-action` |
| **Push** | (mismo job) | Publica en ECR con tag `github.sha` y `latest` |
| **Deploy** | `deploy-frontend` / `deploy-backend` | SSH a EC2, `docker compose pull && up -d` |

**Trigger:** solo `push` a la rama `deploy` (archivo `.github/workflows/deploy.yml`).

## Ramas recomendadas

| Rama | Uso |
|------|-----|
| `dev` | Desarrollo e integración |
| `deploy` | Dispara CI/CD hacia AWS |

```bash
git checkout dev
git pull origin dev
git checkout -b deploy   # primera vez
git merge dev
git push -u origin deploy
```

## Requisitos previos en AWS

### 1. Repositorios ECR

Crear un repositorio por imagen (misma región que EC2):

```bash
aws ecr create-repository --repository-name frontend-despacho
aws ecr create-repository --repository-name backend-ventas
aws ecr create-repository --repository-name backend-despachos
```

Anotar el **registry**:

`123456789012.dkr.ecr.us-east-1.amazonaws.com`

### 2. Usuario IAM para GitHub Actions

Políticas mínimas sugeridas:

- `AmazonEC2ContainerRegistryPowerUser` (push/pull ECR)
- Permiso de lectura si se usa OIDC (opcional en versión avanzada)

Crear Access Key y guardarla como secrets (nunca en el código).

### 3. Instancias EC2

| Instancia | Rol | Script setup |
|-----------|-----|--------------|
| Pública | Frontend (puerto 80 → 8080) | `scripts/ec2/setup-host.sh` |
| Privada | Backends 8080 / 8081 | `scripts/ec2/setup-host.sh` |

En cada servidor, después del setup:

```bash
# Frontend
ls /opt/innovatech/deploy/frontend/docker-compose.yml

# Backend
ls /opt/innovatech/deploy/backend/docker-compose.yml
```

La instancia EC2 debe tener **IAM Role** con `AmazonEC2ContainerRegistryReadOnly` **o** las credenciales se pasan por SSH (como en este pipeline vía secrets).

## GitHub Secrets (Settings → Secrets and variables → Actions)

| Secret | Ejemplo / descripción |
|--------|------------------------|
| `AWS_ACCESS_KEY_ID` | AKIA... |
| `AWS_SECRET_ACCESS_KEY` | ******** |
| `AWS_REGION` | `us-east-1` |
| `ECR_REGISTRY` | `123456789012.dkr.ecr.us-east-1.amazonaws.com` |
| `EC2_FRONTEND_HOST` | IP pública o DNS del frontend |
| `EC2_BACKEND_HOST` | IP privada (bastion/VPN) o IP accesible por SSH |
| `EC2_SSH_USER` | `ubuntu` o `ec2-user` |
| `EC2_SSH_PRIVATE_KEY` | Contenido completo del archivo `.pem` |
| `VITE_API_DESPACHOS_URL` | `http://<IP-BACKEND>:8081` (URL que ve el navegador) |
| `VITE_API_VENTAS_URL` | `http://<IP-BACKEND>:8080` |
| `DB_ENDPOINT` | Endpoint RDS o IP MySQL privada |
| `DB_PORT` | `3306` |
| `DB_NAME` | `despacho_db` |
| `DB_USERNAME` | usuario BD |
| `DB_PASSWORD` | contraseña BD |

Opcional: `EC2_SSH_PORT` si SSH no usa 22 (editar workflow si aplica).

## Alternativa: Docker Hub

Si el equipo usa Docker Hub en lugar de ECR:

1. Crear secrets `DOCKERHUB_USERNAME` y `DOCKERHUB_TOKEN`.
2. Reemplazar pasos `amazon-ecr-login` por `docker/login-action` con Docker Hub.
3. Ajustar tags a `docker.io/<usuario>/frontend-despacho:sha`.

La pauta acepta **ECR o Docker Hub**; este repositorio implementa **ECR** por alineación con EC2/RDS (Paso 4).

## Verificar el pipeline

1. Configurar todos los secrets.
2. Ejecutar `setup-host.sh` en ambas EC2.
3. Hacer push a `deploy`:

```bash
git push origin deploy
```

4. En GitHub → **Actions** → workflow **CI/CD Deploy** → revisar jobs verdes.
5. Abrir en navegador la IP pública del frontend.

## Argumento para defensa (IE4)

> El pipeline garantiza **trazabilidad** (cada despliegue ligado a un commit SHA), **repetibilidad** (misma imagen en ECR para todos los entornos) y **entrega continua** (push a `deploy` sin pasos manuales). Los secrets evitan exponer credenciales en el repositorio, alineado con DevSecOps para Innovatech Chile.
