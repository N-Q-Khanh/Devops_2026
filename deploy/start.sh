#!/bin/sh
# Render injects PORT (usually 10000). Only nginx may use it;
# the two Node services get fixed internal ports.
NGINX_PORT="${PORT:-10000}"
export NGINX_PORT

envsubst '${NGINX_PORT}' < /etc/nginx/nginx.conf.template > /etc/nginx/nginx.conf

PORT=5000 node /app/auth/src/app.js &
P1=$!
PORT=4000 node /app/backend/src/app.js &
P2=$!
nginx -g 'daemon off;' &
P3=$!

trap 'kill $P1 $P2 $P3 2>/dev/null; exit 0' TERM INT

# If any process dies, exit so Render restarts the whole container
while kill -0 $P1 2>/dev/null && kill -0 $P2 2>/dev/null && kill -0 $P3 2>/dev/null; do
  sleep 2
done
echo "A process exited, shutting down"
kill $P1 $P2 $P3 2>/dev/null
exit 1
