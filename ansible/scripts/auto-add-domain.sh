#!/bin/bash
set -euo pipefail

if (( EUID != 0 )); then
  echo "Run as root" >&2
  exit 1
fi

DOMAIN_NAME="${1:?Provide a domain name}"
SERVICE_PORT="${2:?Provide a service port}"
CONFIG="/etc/nginx/conf.d/${DOMAIN_NAME}.conf"

# Preserve Certbot's TLS configuration on subsequent deployments.
if [[ ! -s "$CONFIG" ]]; then
  cat > "$CONFIG" <<EOF
server {
  listen 80;
  listen [::]:80;
  server_name ${DOMAIN_NAME};
  location / {
      proxy_pass http://localhost:${SERVICE_PORT};
      proxy_set_header Host \$http_host;
      proxy_set_header X-Real-IP \$remote_addr;
      proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
      proxy_set_header X-Forwarded-Proto \$scheme;
  }
}
EOF
fi

nginx -t
nginx -s reload
certbot --nginx -d "$DOMAIN_NAME" --agree-tos -m khdiamond05@gmail.com \
  --non-interactive --keep-until-expiring

echo "HTTPS configured for $DOMAIN_NAME"
