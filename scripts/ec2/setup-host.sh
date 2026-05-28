#!/usr/bin/env bash
# Preparación inicial de una instancia EC2 (Amazon Linux 2023 / Ubuntu).
# Ejecutar una sola vez como root o con sudo en cada servidor.
set -euo pipefail

APP_ROOT="/opt/innovatech"
REPO_URL="${REPO_URL:-https://github.com/KhanIvall/DevOps-Despacho_ISY1101.git}"
DEPLOY_BRANCH="${DEPLOY_BRANCH:-deploy}"

echo ">>> Instalando Docker y AWS CLI"
if command -v apt-get >/dev/null 2>&1; then
  sudo apt-get update -y
  sudo apt-get install -y docker.io docker-compose-plugin git awscli
  sudo usermod -aG docker "${USER}"
elif command -v dnf >/dev/null 2>&1; then
  sudo dnf update -y
  sudo dnf install -y docker git awscli
  sudo systemctl enable --now docker
  sudo usermod -aG docker "${USER}"
  # Plugin compose en AL2023
  sudo mkdir -p /usr/local/lib/docker/cli-plugins
  sudo curl -SL "https://github.com/docker/compose/releases/latest/download/docker-compose-linux-$(uname -m)" \
    -o /usr/local/lib/docker/cli-plugins/docker-compose
  sudo chmod +x /usr/local/lib/docker/cli-plugins/docker-compose
fi

echo ">>> Clonando repositorio en ${APP_ROOT}"
sudo mkdir -p "${APP_ROOT}"
if [ ! -d "${APP_ROOT}/.git" ]; then
  sudo git clone --branch "${DEPLOY_BRANCH}" "${REPO_URL}" "${APP_ROOT}"
else
  cd "${APP_ROOT}"
  sudo git fetch origin "${DEPLOY_BRANCH}"
  sudo git checkout "${DEPLOY_BRANCH}"
  sudo git pull origin "${DEPLOY_BRANCH}"
fi

sudo chmod +x "${APP_ROOT}/scripts/"*.sh

echo ">>> Host listo. Configure Security Groups y secrets en GitHub Actions."
