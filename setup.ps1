# Jalankan dari folder hasil unzip.
$ErrorActionPreference = 'Stop'
$runtime = Join-Path $PWD 'absensi-sekolah'
if (Test-Path $runtime) { Write-Host "Folder absensi-sekolah sudah ada." } else { composer create-project laravel/laravel:^13.0 $runtime }
Set-Location $runtime
composer require barryvdh/laravel-dompdf chillerlan/php-qrcode
Set-Location ..
$items = @('app','bootstrap/app.php','database/migrations','database/seeders','resources/views','routes/web.php','public/css','public/js','public/images','.env.example','README.md','MIGRATION_GUIDE.md','KODULAR_GUIDE.md','PANDUAN_LENGKAP.md','composer.json')
foreach($item in $items){$src=Join-Path $PWD $item;$dst=Join-Path $runtime $item;$parent=Split-Path $dst -Parent;New-Item -ItemType Directory -Force $parent | Out-Null;Copy-Item $src $dst -Recurse -Force}
Set-Location $runtime
if (!(Test-Path database/database.sqlite)) { New-Item database/database.sqlite -ItemType File | Out-Null }
Copy-Item .env.example .env -Force
php artisan key:generate
php artisan storage:link
php artisan migrate:fresh --seed
php artisan optimize:clear
Write-Host "SELESAI. Jalankan: php artisan serve"
