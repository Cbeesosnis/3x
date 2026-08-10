#!/bin/bash

echo "🔄 Generating Nginx config with PORT=${PORT}..."
envsubst '${PORT}' < /etc/nginx/nginx.conf.template > /etc/nginx/sites-enabled/default

echo "🚀 Starting Nginx in background..."
nginx -g "daemon off;" &
NGINX_PID=$!

echo "🚀 Starting 3x-ui panel without systemd..."
# اجرای مستقیم x-ui بدون systemctl
/usr/local/x-ui/x-ui start

echo "⏳ Waiting for x-ui database to be created..."
sleep 10

echo "🐍 Running init_inbounds.py to create default inbounds..."
python3 /init_inbounds.py

echo "✅ All services are up! Waiting for processes..."
wait $NGINX_PID
