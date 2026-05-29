#!/usr/bin/env bash
# Ejecutar en EC2 privada (backends). Invocado por GitHub Actions vía SSH.
set -euo pipefail

DEPLOY_DIR="${DEPLOY_DIR:-/opt/innovatech/deploy/backend}"

: "${ECR_REGISTRY:?ECR_REGISTRY requerido}"
: "${IMAGE_TAG:?IMAGE_TAG requerido}"
: "${AWS_REGION:?AWS_REGION requerido}"
: "${AWS_ACCESS_KEY_ID:?AWS_ACCESS_KEY_ID requerido}"
: "${AWS_SECRET_ACCESS_KEY:?AWS_SECRET_ACCESS_KEY requerido}"
: "${DB_ENDPOINT:?DB_ENDPOINT requerido}"
: "${DB_NAME:?DB_NAME requerido}"
: "${DB_USERNAME:?DB_USERNAME requerido}"
: "${DB_PASSWORD:?DB_PASSWORD requerido}"

export ECR_REGISTRY IMAGE_TAG
export DB_PORT="${DB_PORT:-3306}"
export VENTAS_HOST_PORT="${VENTAS_HOST_PORT:-8080}"
export DESPACHOS_HOST_PORT="${DESPACHOS_HOST_PORT:-8081}"

echo ">>> Login ECR (${ECR_REGISTRY})"
aws ecr get-login-password --region "${AWS_REGION}" \
  | docker login --username AWS --password-stdin "${ECR_REGISTRY%%/*}"

echo ">>> Desplegando backends tag=${IMAGE_TAG}"
cd "${DEPLOY_DIR}"
docker compose pull
docker compose up -d --remove-orphans
docker image prune -f

echo ">>> Backends desplegados correctamente"
