#!/bin/sh

set -e

# Check required environment variables.
REQUIRED_VARS="
FTP_USER
FTP_PORT
FTP_PASSIVE_MIN_PORT
FTP_PASSIVE_MAX_PORT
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
  /run/secrets/ftp_password; do
  if [ ! -s "$SECRET" ]; then
    echo "[ERROR] Missing or empty Docker secret: $SECRET" >&2
    MISSING=1
  fi
done

if [ "$MISSING" -ne 0 ]; then
  exit 1
fi

FTP_PASSWORD=$(cat /run/secrets/ftp_password)
PASSWD_FILE=/etc/pure-ftpd/passwd/pureftpd.passwd
PDB_FILE=/etc/pure-ftpd/passwd/pureftpd.pdb

mkdir -p /etc/pure-ftpd/passwd
if [ ! -f "$PDB_FILE" ]; then
  echo "Creating FTP user $FTP_USER"
  printf '%s\n%s\n' "$FTP_PASSWORD" "$FTP_PASSWORD" |
    pure-pw useradd "$FTP_USER" -f "$PASSWD_FILE" -u nobody -g nobody -d /var/www/html
  pure-pw mkdb "$PDB_FILE" -f "$PASSWD_FILE"
fi

set -- /usr/sbin/pure-ftpd \
  -l "puredb:$PDB_FILE" \
  -S "$FTP_PORT" \
  -p "$FTP_PASSIVE_MIN_PORT:$FTP_PASSIVE_MAX_PORT" \
  -A -E -R -C 10

exec "$@"
