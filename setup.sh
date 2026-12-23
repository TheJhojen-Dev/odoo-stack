#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# 1. Crear Swap de 2GB si no existe (protege la RAM en Killercoda)
if [ ! -f /swapfile ]; then
    echo "Configurando Swap de 2GB..."
    fallocate -l 2G /swapfile && chmod 600 /swapfile && mkswap /swapfile && swapon /swapfile
fi

# 2. Preparar carpeta de addons y clonar repositorios independientes
ADDONS_DIR="addons"
mkdir -p "$ADDONS_DIR"

while true; do
    read -r -p "URL del repo del addon (vacio para terminar): " REPO_URL
    [ -z "$REPO_URL" ] && break

    DEST="$ADDONS_DIR/$(basename "$REPO_URL" .git)"
    if [ -d "$DEST" ]; then
        echo "La carpeta $DEST ya existe, saltando clonado..."
    else
        echo "Clonando $REPO_URL en $DEST ..."
        git clone "$REPO_URL" "$DEST" || echo "Error al clonar $REPO_URL, continuando..." >&2
    fi

    read -r -p "¿Bajar otro addon? (s/n): " OTRO
    [[ "$OTRO" =~ ^[sS]$ ]] || break
done

# 3. Normalizar permisos (UID 100 = odoo, GID 101 = odoo)
chown -R 100:101 "$ADDONS_DIR"
chmod -R u+rwX,go+rX "$ADDONS_DIR"
chmod 644 nginx/default.conf docker-compose.yml 2>/dev/null || true

# 4. Detectar comando Docker Compose
if docker compose version >/dev/null 2>&1; then
    DOCKER_CMD="docker compose"
else
    DOCKER_CMD="docker-compose"
fi

# 5. Levantar solo la base de datos y esperar a que acepte conexiones reales
echo "Levantando PostgreSQL..."
$DOCKER_CMD up -d db

echo "Esperando a que PostgreSQL este listo..."
until $DOCKER_CMD exec -T db pg_isready -U odoo >/dev/null 2>&1; do
    sleep 2
done

# 6. Inicializar la base de datos con 'base' (el entrypoint traduce ENV a flags)
echo "Inicializando base de datos Odoo..."
$DOCKER_CMD run --rm web -d odoo -i base --stop-after-init

# 7. Levantar todo el stack
$DOCKER_CMD up -d

echo "Listo. Stack levantado y addons listos en $ADDONS_DIR/"
