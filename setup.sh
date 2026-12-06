#!/usr/bin/env bash
set -e
ROOT="$(cd "$(dirname "$0")" && pwd)"
RUNTIME="$ROOT/absensi-sekolah"
if [ ! -d "$RUNTIME" ]; then composer create-project laravel/laravel:^13.0 "$RUNTIME"; fi
cd "$RUNTIME"
composer require barryvdh/laravel-dompdf chillerlan/php-qrcode
cd "$ROOT"
cp -rf app "$RUNTIME/"
mkdir -p "$RUNTIME/bootstrap" "$RUNTIME/routes" "$RUNTIME/resources" "$RUNTIME/public"
cp bootstrap/app.php "$RUNTIME/bootstrap/app.php"
cp -rf database/migrations database/seeders "$RUNTIME/database/"
cp -rf resources/views "$RUNTIME/resources/"
cp routes/web.php "$RUNTIME/routes/web.php"
cp -rf public/css public/js public/images "$RUNTIME/public/"
cp .env.example "$RUNTIME/.env"
cd "$RUNTIME"
touch database/database.sqlite
php artisan key:generate
php artisan storage:link
php artisan migrate:fresh --seed
php artisan optimize:clear
echo "SELESAI. Jalankan: php artisan serve"
