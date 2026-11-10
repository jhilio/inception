#!/bin/sh

set -e

required_vars="ADMINER_PORT"

for var in $required_vars; do
  if [ -z "$(printenv "$var")" ]; then
    echo "Error: $var is not set or empty" >&2
    exit 1
  fi
done

exec "$@"
