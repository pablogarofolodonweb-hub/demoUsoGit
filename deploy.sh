#!/usr/bin/env bash
#
# deploy.sh — script de despliegue automático para holaMundo (Laravel)
#
# Uso típico (en el servidor destino, dentro del directorio del proyecto):
#   ./deploy.sh                # despliegue estándar
#   ./deploy.sh --fresh        # vuelve a correr migraciones desde cero (DESTRUYE datos)
#   ./deploy.sh --skip-migrate # no toca la BD
#
# Variables de entorno opcionales:
#   BRANCH        rama a desplegar (default: main)
#   PHP_BIN       binario de PHP (default: php)
#   COMPOSER_BIN  binario de Composer (default: composer)

set -euo pipefail

BRANCH="${BRANCH:-main}"
PHP_BIN="${PHP_BIN:-php}"
COMPOSER_BIN="${COMPOSER_BIN:-composer}"
SKIP_MIGRATE=0
FRESH_MIGRATE=0

for arg in "$@"; do
    case "$arg" in
        --skip-migrate) SKIP_MIGRATE=1 ;;
        --fresh)        FRESH_MIGRATE=1 ;;
        *)              echo "Argumento desconocido: $arg" >&2; exit 1 ;;
    esac
done

log() { printf '\033[1;34m[deploy]\033[0m %s\n' "$*"; }
err() { printf '\033[1;31m[deploy:error]\033[0m %s\n' "$*" >&2; }

cd "$(dirname "$0")"

log "Iniciando despliegue (rama: ${BRANCH})"

# 1. Modo mantenimiento (no falla si aún no hay vendor/)
if [ -f artisan ] && [ -d vendor ]; then
    log "Activando modo mantenimiento"
    "$PHP_BIN" artisan down --render="errors::503" || true
fi

# trap para asegurar que volvamos a levantar el sitio si algo falla
restore_up() {
    if [ -d vendor ]; then
        "$PHP_BIN" artisan up || true
    fi
}
trap restore_up EXIT

# 2. Sincronizar código
if [ -d .git ]; then
    log "Actualizando código desde git (${BRANCH})"
    git fetch --all --prune
    git checkout "$BRANCH"
    git reset --hard "origin/${BRANCH}"
else
    log "No es un repo git — se asume que el código ya fue sincronizado por otro medio"
fi

# 3. Dependencias
log "Instalando dependencias de Composer (sin dev, optimizado)"
"$COMPOSER_BIN" install \
    --no-dev \
    --no-interaction \
    --prefer-dist \
    --optimize-autoloader

# 4. Configuración (.env)
if [ ! -f .env ]; then
    log "No existe .env — copiando desde .env.example"
    cp .env.example .env
fi

# Generar APP_KEY si está vacío
if ! grep -qE '^APP_KEY=.+' .env; then
    log "Generando APP_KEY"
    "$PHP_BIN" artisan key:generate --force
fi

# 5. Permisos sobre directorios escribibles
log "Asegurando permisos de storage/ y bootstrap/cache"
chmod -R ug+rwx storage bootstrap/cache || true

# 6. Migraciones
if [ "$SKIP_MIGRATE" -eq 1 ]; then
    log "Omitiendo migraciones (--skip-migrate)"
elif [ "$FRESH_MIGRATE" -eq 1 ]; then
    log "Ejecutando migrate:fresh (DESTRUYE datos existentes)"
    "$PHP_BIN" artisan migrate:fresh --force
else
    log "Ejecutando migraciones pendientes"
    "$PHP_BIN" artisan migrate --force
fi

# 7. Cachés de framework
log "Reconstruyendo cachés (config, route, view, event)"
"$PHP_BIN" artisan config:cache
"$PHP_BIN" artisan route:cache
"$PHP_BIN" artisan view:cache
"$PHP_BIN" artisan event:cache || true

# 8. Storage simbólico (idempotente)
"$PHP_BIN" artisan storage:link || true

# 9. Salir de mantenimiento (lo hace también el trap, pero lo hacemos explícito)
log "Saliendo de modo mantenimiento"
"$PHP_BIN" artisan up

# 10. Health check
if "$PHP_BIN" artisan --version >/dev/null 2>&1; then
    log "Despliegue completado correctamente."
else
    err "Algo no quedó bien — revisar logs en storage/logs/"
    exit 1
fi

trap - EXIT
