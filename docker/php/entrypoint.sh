#!/bin/sh
set -e
cd /var/www/html

# Lần chạy đầu: cài CodeIgniter 4 (composer install cũng tự chép file cấu hình mặc định)
if [ ! -f vendor/autoload.php ] || [ ! -f vendor/codeigniter4/framework/system/Boot.php ]; then
    echo ">> Đang cài CodeIgniter 4 bằng Composer (chỉ lần đầu)..."
    composer install --no-interaction --prefer-dist --no-progress
    # An interrupted Composer install can leave installed-package metadata
    # behind even though files from the framework package are missing.
    if [ ! -f vendor/codeigniter4/framework/system/Boot.php ]; then
        composer reinstall codeigniter4/framework --no-interaction --prefer-dist
    fi
fi
if [ ! -f vendor/autoload.php ] || [ ! -f vendor/codeigniter4/framework/system/Boot.php ]; then
    echo "ERROR: CodeIgniter 4 is incomplete. See Composer logs above." >&2
    exit 1
fi

# Bảo đảm đủ file cấu hình + thư mục ghi
php bin/setup.php || true
mkdir -p writable/cache writable/logs writable/session writable/uploads writable/debugbar public/uploads/products
chown -R www-data:www-data writable public/uploads || true

php spark migrate --all

exec docker-php-entrypoint "$@"
