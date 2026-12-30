#!/bin/sh
set -eu

LAB_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
RUNTIME_DIR="/tmp/nginx-load-balancer"

printf '%s\n' "Preparing NGINX runtime directories..."

mkdir -p \
    "$RUNTIME_DIR/client-body" \
    "$RUNTIME_DIR/fastcgi" \
    "$RUNTIME_DIR/proxy" \
    "$RUNTIME_DIR/uwsgi" \
    "$RUNTIME_DIR/scgi"

printf '%s\n' "Validating NGINX configuration..."
nginx -t -p "$LAB_DIR/" -c "$LAB_DIR/nginx.conf"

printf '%s\n' "Starting NGINX..."
exec nginx -p "$LAB_DIR/" -c "$LAB_DIR/nginx.conf" -g 'daemon off;'
