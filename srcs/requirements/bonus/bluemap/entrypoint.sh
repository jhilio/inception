#!/bin/sh

# set -e

required_vars="BLUEMAP_PORT"

for var in $required_vars; do
  if [ -z "$(printenv "$var")" ]; then
    echo "Error: $var is not set or empty" >&2
    exit 1
  fi
done
java -jar /bluemap/bluemap_cli.jar -c /bluemap/config

sed -i "s/^accept-download: false$/accept-download: true/" /bluemap/config/core.conf
sed -i "s/^port: 8100$/port: ${BLUEMAP_PORT}/" /bluemap/config/webserver.conf
exec "$@"
