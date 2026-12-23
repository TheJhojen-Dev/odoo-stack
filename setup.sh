#!/usr/bin/env bash
set -euo pipefail

# Anclar ejecución al directorio donde vive este script
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# 1. Crear Swap de 2GB si no existe (protege los 1.9GB de RAM en Killercoda)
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
    echo "Clonando $REPO_URL en $DEST ..."
    if ! git clone "$REPO_URL" "$DEST"; then
        echo "Error al clonar $REPO_URL, continuando..." >&2
    fi

    read -r -p "¿Bajar otro addon? (s/n): " OTRO
    [[ "$OTRO" =~ ^[sS]$ ]] || break
done

# 3. Normalizar permisos para que los contenedores (UID 101) lean todo sin error 500
chown -R 101:101 "$ADDONS_DIR"
chmod -R a+rX "$ADDONS_DIR"
chmod 755 "$ADDONS_DIR"
chmod 644 odoo.conf nginx/default.conf docker-compose.yml 2>/dev/null || true

# 4. Inicializar la base de datos la primera vez (instala el modulo base)
if docker compose version >/dev/null 2>&1; then
    DOCKER_CMD="docker compose"
else
    DOCKER_CMD="docker-compose"
fi

echo "Esperando a que la base de datos este lista..."
sleep 10

echo "Inicializando Odoo con el modulo base (primera vez)..."
$DOCKER_CMD run --rm web odoo -d odoo -i base --stop-after-init || true

# 5. Levantar stack
$DOCKER_CMD up -d

echo "Listo. Stack levantado y addons listos en $ADDONS_DIR/"
