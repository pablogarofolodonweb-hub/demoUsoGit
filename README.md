# Hola Mundo (Laravel)

Proyecto base **Laravel 11** preparado para despliegue automático vía Composer + script de deploy o GitHub Actions.

## Requisitos

- PHP **8.2+** con extensiones: `mbstring`, `intl`, `dom`, `fileinfo`, `pdo`, `bcmath`, `zip`, `openssl`
- [Composer](https://getcomposer.org/) 2.x
- Servidor web (Apache con `mod_rewrite` o Nginx) **o** `php artisan serve` para desarrollo

## Puesta en marcha local

```bash
git clone <url-del-repo> holaMundo
cd holaMundo

composer install
cp .env.example .env
php artisan key:generate

# (opcional, si usás SQLite)
touch database/database.sqlite
php artisan migrate

php artisan serve
```

Ahora abrí `http://localhost:8000` y deberías ver **¡Hola Mundo desde Laravel!**.

## Rutas de ejemplo

| Método | URL | Descripción |
|--------|-----|-------------|
| GET | `/` | Vista de bienvenida |
| GET | `/saludo/{nombre}` | Saludo personalizado |
| GET | `/api/hola` | Respuesta JSON |
| GET | `/up` | Health check (incluido por Laravel) |

## Despliegue automático

### Opción A — Push manual a un servidor

Una vez que el código esté en el servidor (vía `git clone` o `rsync`), ejecutá:

```bash
./deploy.sh
```

El script (idempotente) hace:

1. Activa modo mantenimiento.
2. `git fetch` + `git reset --hard origin/$BRANCH`.
3. `composer install --no-dev --optimize-autoloader`.
4. Copia `.env.example` a `.env` si no existe y genera `APP_KEY`.
5. Ajusta permisos de `storage/` y `bootstrap/cache/`.
6. Corre `php artisan migrate --force`.
7. Reconstruye cachés de config, routes, views y events.
8. `php artisan storage:link`.
9. Sale de modo mantenimiento.

Variables y flags útiles:

```bash
BRANCH=develop ./deploy.sh         # desplegar otra rama
./deploy.sh --skip-migrate         # sin tocar la BD
./deploy.sh --fresh                # migrate:fresh (BORRA DATOS)
PHP_BIN=/usr/bin/php8.3 ./deploy.sh
```

### Opción B — GitHub Actions (CI/CD)

El workflow `.github/workflows/deploy.yml` ya está configurado para:

1. Correr la suite de tests en **PHP 8.2 y 8.3**.
2. Si pasa y el push fue a `main`, conectarse al servidor por SSH y ejecutar `./deploy.sh`.

Necesitás definir estos **secrets** en el repositorio (Settings → Secrets and variables → Actions):

| Secret | Ejemplo |
|--------|---------|
| `DEPLOY_HOST` | `mi-servidor.com` |
| `DEPLOY_USER` | `deploy` |
| `DEPLOY_SSH_KEY` | clave privada SSH (contenido completo) |
| `DEPLOY_PORT` | `22` (opcional) |
| `DEPLOY_PATH` | `/var/www/holaMundo` |

En el servidor, dejá el repo clonado en `DEPLOY_PATH` y al usuario `DEPLOY_USER` con permisos sobre ese directorio.

## Tests

```bash
php artisan test
```

## Estructura

```
holaMundo/
├── app/                  Código de la aplicación
├── bootstrap/            Bootstrap de Laravel
├── config/               Configuración
├── database/             Migraciones / seeders
├── public/               Front controller (DocumentRoot del webserver)
├── resources/views/      Vistas Blade
├── routes/web.php        Rutas HTTP
├── storage/              Logs, cachés, archivos generados
├── tests/                Tests con PHPUnit
├── composer.json         Dependencias
├── deploy.sh             Script de despliegue
└── .github/workflows/    CI/CD
```
