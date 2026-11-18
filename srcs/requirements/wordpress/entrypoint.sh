#!/bin/sh
set -eu

# Check required environment variables.
REQUIRED_VARS="
DATABASE_NAME
DATABASE_HOST
WORDPRESS_PORT
WORDPRESS_SITE_URL
SERVER_NAME
WP_ADMIN_USER
WP_USER
DB_WP_USER
REDIS_PORT
"

MISSING=0

for VAR in $REQUIRED_VARS; do
  eval 'VALUE=${'"$VAR"'-}'

  if [ -z "$VALUE" ]; then
    echo "[ERROR] Missing required environment variable: $VAR" >&2
    MISSING=1
  fi
done

# Check required Docker secrets.
for SECRET in \
  /run/secrets/wp_admin_password \
  /run/secrets/wp_user_password \
  /run/secrets/db_wp_password; do
  if [ ! -s "$SECRET" ]; then
    echo "[ERROR] Missing or empty Docker secret: $SECRET" >&2
    MISSING=1
  fi
done

if [ "$MISSING" -ne 0 ]; then
  exit 1
fi

if [ "${1:-}" = "php-fpm83" ]; then
  WP_DIR="/var/www/html"

  DB_HOST="${DATABASE_HOST%:*}"
  DB_PORT="${DATABASE_HOST##*:}"

  WP_ADMIN_PASSWORD="$(cat /run/secrets/wp_admin_password)"
  WP_USER_PASSWORD="$(cat /run/secrets/wp_user_password)"
  DB_WP_PASSWORD="$(cat /run/secrets/db_wp_password)"

  echo "[INFO] Configuring PHP-FPM on port $WORDPRESS_PORT..."

  cat >/etc/php83/php-fpm.d/www.conf <<EOF
[www]
user = nobody
group = nobody
listen = 0.0.0.0:${WORDPRESS_PORT}
pm = dynamic
pm.max_children = 10
pm.start_servers = 2
pm.min_spare_servers = 1
pm.max_spare_servers = 4
clear_env = no
EOF

  cd "$WP_DIR"

  if [ ! -f wp-load.php ]; then
    echo "[INFO] Downloading WordPress..."
    wp core download --allow-root
  fi

  echo "[INFO] Waiting for MariaDB at $DB_HOST:$DB_PORT..."

  until mariadb-admin ping \
    -h "$DB_HOST" \
    -P "$DB_PORT" \
    -u "$DB_WP_USER" \
    --password="$DB_WP_PASSWORD" \
    --silent 2>/dev/null; do
    echo "[INFO] MariaDB is not ready; retrying in 2 seconds..."
    sleep 2
  done

  echo "[INFO] MariaDB is ready."

  if [ ! -f wp-config.php ]; then
    echo "[INFO] Creating wp-config.php..."

    wp config create \
      --dbname="$DATABASE_NAME" \
      --dbuser="$DB_WP_USER" \
      --dbpass="$DB_WP_PASSWORD" \
      --dbhost="$DATABASE_HOST" \
      --allow-root
  else
    echo "[INFO] Updating database configuration..."
    wp config set DB_NAME "$DATABASE_NAME" \
      --type=constant --allow-root
    wp config set DB_USER "$DB_WP_USER" \
      --type=constant --allow-root
    wp config set DB_PASSWORD "$DB_WP_PASSWORD" \
      --type=constant --allow-root
    wp config set DB_HOST "$DATABASE_HOST" \
      --type=constant --allow-root

  fi
  if ! wp core is-installed --allow-root; then
    echo "[INFO] Installing WordPress..."

    wp core install \
      --url="$WORDPRESS_SITE_URL" \
      --title="Inception" \
      --admin_user="$WP_ADMIN_USER" \
      --admin_password="$WP_ADMIN_PASSWORD" \
      --admin_email="admin@$SERVER_NAME" \
      --allow-root

    wp user create \
      "$WP_USER" \
      "$WP_USER@$SERVER_NAME" \
      --role=author \
      --user_pass="$WP_USER_PASSWORD" \
      --allow-root
  else
    echo "[INFO] WordPress is already installed."
  fi
  # Install and configure Redis Object Cache.

  if ! wp plugin is-installed redis-cache --allow-root; then
    echo "[INFO] Installing Redis Object Cache plugin..."
    wp plugin install redis-cache --allow-root
    echo "[INFO] Configuring Redis Object Cache..."
    wp config set WP_REDIS_HOST "redis" \
      --type=constant --allow-root
    wp config set WP_REDIS_PORT "$REDIS_PORT" \
      --raw --type=constant --allow-root
    wp config set WP_CACHE true \
      --raw --type=constant --allow-root
    wp plugin activate redis-cache --allow-root
  fi

  wp redis enable --allow-root
  #
  chown -R nobody:nobody "$WP_DIR"

  echo "[INFO] WordPress initialization complete."
fi

exec "$@"
