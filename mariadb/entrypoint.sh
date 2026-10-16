#!/bin/sh

set -e

if [ "$1" = "mariadbd" ]; then
  shift
  if [ -f "$MARIADB_PORT" ]; then
    echo "[ERROR]: Missing MARIADB_PORT environment variable." >&2
    exit 1
  fi

  if [ ! -d /var/lib/mysql/.initialized ]; then
    MARIADB_ROOT_PASSWORD="root"
    MARIADB_DATABASE="wordpress"
    MARIADB_USER="wp"
    MARIADB_PASSWORD="wp"
    if [ -z "$MARIADB_DATABASE" ] || [ -z "$MARIADB_ROOT_PASSWORD" ] || [ -z "$MARIADB_USER" ] || [ -z "$MARIADB_PASSWORD" ]; then
      echo "[ERROR]: Missing database environment." >&2
      exit 1
    fi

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
