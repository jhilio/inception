#!/bin/sh

set -e

if [ "$1" = "mariadbd" ]; then
  shift
  if [ -z "$MARIADB_PORT" ]; then
    echo "[ERROR]: Missing MARIADB_PORT environment variable." >&2
    exit 1
  fi

  if [ ! -d /var/lib/mysql/.initialized ]; then
    REQUIRED_VARS="
MARIADB_USER
MARIADB_DATABASE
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
      /run/secrets/wp_password; do
      if [ ! -s "$SECRET" ]; then
        echo "[ERROR] Missing or empty Docker secret: $SECRET" >&2
        MISSING=1
      fi
    done

    if [ "$MISSING" -ne 0 ]; then
      exit 1
    fi
    MARIADB_ROOT_PASSWORD="$(cat /run/secrets/wp_admin_password)"
    MARIADB_PASSWORD="$(cat /run/secrets/wp_password)"

    echo "Initializing MariaDB..."
    chown -R mysql:mysql /var/lib/mysql
    mariadb-install-db \
      --user=mysql \
      --datadir=/var/lib/mysql

    # start basic data in database value if needed
    mariadbd --user=mysql --datadir=/var/lib/mysql --bootstrap <<EOF
FLUSH PRIVILEGES;
ALTER USER 'root'@'localhost' IDENTIFIED BY '${MARIADB_ROOT_PASSWORD}';
CREATE DATABASE IF NOT EXISTS ${MARIADB_DATABASE};
CREATE USER IF NOT EXISTS '${MARIADB_USER}'@'%' IDENTIFIED BY '${MARIADB_PASSWORD}';
GRANT ALL PRIVILEGES ON ${MARIADB_DATABASE}.* TO '${MARIADB_USER}'@'%';
FLUSH PRIVILEGES;
EOF
    touch /var/lib/mysql/.initialized
    echo "MariaDB initialization ended successfully"
  fi
  echo "Starting MariaDB..."
  set -- mariadbd --user=mysql --skip-networking=0 --bind-address=0.0.0.0 --port="$MARIADB_PORT" "$@"
fi

exec "$@"
