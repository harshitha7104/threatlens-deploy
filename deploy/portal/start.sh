#!/bin/sh
set -e
mkdir -p /var/log/threatlens /tmp/collector-state
touch /var/log/threatlens/threatlens.json.log

# Portal app on an internal port; nginx in front of it on Render's $PORT.
uvicorn app:app --host 127.0.0.1 --port 8081 --proxy-headers &

envsubst '${PORT}' < /etc/nginx/threatlens.conf.template > /etc/nginx/nginx.conf

# Collector tails nginx's JSON access log and ships it to the backend.
# Restart it if it ever exits so ingestion keeps going.
(while true; do python /collector/collector.py || true; sleep 3; done) &

exec nginx -g 'daemon off;'
