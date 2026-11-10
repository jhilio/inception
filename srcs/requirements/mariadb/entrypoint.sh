#!/bin/sh

set -e

if [ "$1" = "mariadbd" ]; then
  shift
  if [ -z "$MARIADB_PORT" ]; then
    echo "[ERROR]: Missing MARIADB_PORT environment variable." >&2
    exit 1
  fi

  if [ ! -f /var/lib/mysql/.initialized ]; then
    REQUIRED_VARS="
MARIADB_DATABASE_NAME
MARIADB_PORT
MARIADB_ADMIN_USER
MARIADB_USER
DB_WP_USER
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
      /run/secrets/db_admin_password \
      /run/secrets/db_user_password \
      /run/secrets/db_wp_password; do
      if [ ! -s "$SECRET" ]; then
        echo "[ERROR] Missing or empty Docker secret: $SECRET" >&2
        MISSING=1
      fi
    done

    if [ "$MISSING" -ne 0 ]; then
      exit 1
    fi
    ADMIN_PASSWORD="$(cat /run/secrets/db_admin_password)"
    USER_PASSWORD="$(cat /run/secrets/db_user_password)"
    DB_WP_PASSWORD="$(cat /run/secrets/db_wp_password)"

    echo "Initializing MariaDB..."
    chown -R mysql:mysql /var/lib/mysql
    mariadb-install-db \
      --user=mysql \
      --datadir=/var/lib/mysql

    # start basic data in database value if needed
    mariadbd --user=mysql --datadir=/var/lib/mysql --bootstrap <<EOF
FLUSH PRIVILEGES;

ALTER USER 'root'@'localhost'
IDENTIFIED BY '${ADMIN_PASSWORD}';

CREATE DATABASE IF NOT EXISTS \`${MARIADB_DATABASE_NAME}\`;

CREATE USER '${MARIADB_USER}'@'%'
IDENTIFIED BY '${USER_PASSWORD}';

GRANT ALL PRIVILEGES ON \`${MARIADB_DATABASE_NAME}\`.* 
TO '${MARIADB_USER}'@'%';

CREATE USER '${DB_WP_USER}'@'%'
IDENTIFIED BY '${DB_WP_PASSWORD}';

GRANT ALL PRIVILEGES ON \`${MARIADB_DATABASE_NAME}\`.* 
TO '${DB_WP_USER}'@'%';


FLUSH PRIVILEGES;
EOF
    touch /var/lib/mysql/.initialized
    echo "MariaDB initialization ended successfully"
  fi
  echo "Starting MariaDB..."
  set -- mariadbd --user=mysql --skip-networking=0 --bind-address=0.0.0.0 --port="$MARIADB_PORT" "$@"
fi

exec "$@"
