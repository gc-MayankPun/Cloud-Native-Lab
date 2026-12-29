#!/bin/sh

set -e

LAB_DIR="$(cd -- "$(dirname -- "$0")" && pwd)"
RUNTIME_DIR="/tmp/nginx-reverse-proxy"

echo "Preparing NGINX runtime directories..."

mkdir -p "$RUNTIME_DIR"/client-body \
         "$RUNTIME_DIR"/fastcgi \
         "$RUNTIME_DIR"/proxy \
         "$RUNTIME_DIR"/uwsgi \
         "$RUNTIME_DIR"/scgi

echo "Validating NGINX configuration..."

nginx -t -p "$LAB_DIR/" -c "$LAB_DIR/nginx.conf"

echo "Starting NGINX..."

exec nginx -p "$LAB_DIR/" -c "$LAB_DIR/nginx.conf" -g 'daemon off;'