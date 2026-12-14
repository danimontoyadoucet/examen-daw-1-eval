#!/bin/bash

# Script de instalación de Docker Engine, Docker Buildx y Docker Compose en Ubuntu
# Referencia: https://docs.docker.com/engine/install/ubuntu/
#
# Uso: sudo ./install_docker.sh

set -euxo pipefail

# Comprobamos que el script se ejecuta como root
if [ "$(id -u)" -ne 0 ]; then
  echo "Este script se debe ejecutar con sudo: sudo $0"
  exit 1
fi

# Evitamos que apt muestre diálogos interactivos durante la instalación
export DEBIAN_FRONTEND=noninteractive

# Desinstalamos los paquetes no oficiales que pueden entrar en conflicto
for pkg in docker.io docker-doc docker-compose docker-compose-v2 podman-docker containerd runc; do
  apt-get remove -y "$pkg" || true
done

# Actualizamos los repositorios
apt-get update

# Instalamos los paquetes necesarios para descargar la clave GPG de Docker
apt-get install -y ca-certificates curl

# Añadimos la clave GPG oficial de Docker
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
chmod a+r /etc/apt/keyrings/docker.asc

# Añadimos el repositorio oficial de Docker
UBUNTU_CODENAME=$(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")

cat > /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: ${UBUNTU_CODENAME}
Components: stable
Signed-By: /etc/apt/keyrings/docker.asc
EOF

# Eliminamos el archivo del repositorio que creaban versiones anteriores de este script
rm -f /etc/apt/sources.list.d/docker.list

# Actualizamos la lista de paquetes
apt-get update

# Instalamos Docker Engine, Docker Buildx y Docker Compose
apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# Habilitamos e iniciamos el servicio de Docker
systemctl enable --now docker

# Añadimos el usuario que ha ejecutado sudo al grupo docker
if [ -n "${SUDO_USER:-}" ]; then
  usermod -aG docker "$SUDO_USER"
fi

# Comprobamos que la instalación funciona
docker run --rm hello-world
docker compose version
docker buildx version

set +x
echo
echo "Docker se ha instalado correctamente."
if [ -n "${SUDO_USER:-}" ]; then
  echo "El usuario '$SUDO_USER' se ha añadido al grupo docker."
  echo "Cierre la sesión y vuelva a iniciarla para poder usar docker sin sudo o ejecute el comando: newgrp docker"
  echo "Aviso: pertenecer al grupo docker equivale a tener permisos de root."
fi