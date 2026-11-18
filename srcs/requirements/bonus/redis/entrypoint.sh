#!/bin/sh
set -eu

# Check required environment variables.
REQUIRED_VARS="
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

if [ "$MISSING" -ne 0 ]; then
  exit 1
fi

if [ "${1:-}" = "redis-server" ]; then
  echo "[INFO] Configuring Redis on port $REDIS_PORT..."

  mkdir -p /etc/redis
  cat >/etc/redis/redis.conf <<EOF
bind 0.0.0.0
port ${REDIS_PORT}
protected-mode no
daemonize no

# Persistence
appendonly yes
appendfsync everysec

# Memory management
maxmemory 256mb
maxmemory-policy allkeys-lru

# Logging
loglevel notice
EOF

  echo "[INFO] Redis configuration complete."
fi

exec "$@"
