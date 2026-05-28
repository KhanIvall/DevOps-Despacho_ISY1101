#!/usr/bin/env bash
# Ejecutar en EC2 pública (frontend). Invocado por GitHub Actions vía SSH.
set -euo pipefail

DEPLOY_DIR="${DEPLOY_DIR:-/opt/innovatech/deploy/frontend}"

: "${ECR_REGISTRY:?ECR_REGISTRY requerido}"
: "${IMAGE_TAG:?IMAGE_TAG requerido}"
: "${AWS_REGION:?AWS_REGION requerido}"
: "${AWS_ACCESS_KEY_ID:?AWS_ACCESS_KEY_ID requerido}"
: "${AWS_SECRET_ACCESS_KEY:?AWS_SECRET_ACCESS_KEY requerido}"

export ECR_REGISTRY IMAGE_TAG FRONTEND_HOST_PORT="${FRONTEND_HOST_PORT:-80}"

echo ">>> Login ECR (${ECR_REGISTRY})"
aws ecr get-login-password --region "${AWS_REGION}" \
  | docker login --username AWS --password-stdin "${ECR_REGISTRY%%/*}"

echo ">>> Desplegando frontend tag=${IMAGE_TAG}"
cd "${DEPLOY_DIR}"
docker compose pull
docker compose up -d --remove-orphans
docker image prune -f

echo ">>> Frontend desplegado correctamente"
