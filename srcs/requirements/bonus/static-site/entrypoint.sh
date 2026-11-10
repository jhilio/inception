#!/bin/sh

set -e

required_vars="STATIC_SITE_PORT"

for var in $required_vars; do
  if [ -z "$(printenv "$var")" ]; then
    echo "Error: $var is not set or empty" >&2
    exit 1
  fi
done

replace_placeholder() {
  echo "$1" | envsubst '${STATIC_SITE_PORT}'
}

text=$(cat /etc/nginx/templates/nginx.conf.template)
text=$(replace_placeholder "$text")

echo "$text" >/etc/nginx/http.d/nginx.conf
exec "$@"
