#!/bin/sh
set -eu

case "$DOMAIN_NAME" in
    ''|*[!a-zA-Z0-9.-]*) echo "Invalid DOMAIN_NAME" >&2; exit 1 ;;
esac
sed "s/__DOMAIN_NAME__/$DOMAIN_NAME/g" /etc/nginx/inception.conf.template > /etc/nginx/conf.d/inception.conf
install -d -m 0700 /etc/nginx/tls
if [ ! -s /etc/nginx/tls/site.crt ] || [ ! -s /etc/nginx/tls/site.key ]; then
    umask 077
    openssl req -x509 -nodes -newkey rsa:2048 -sha256 -days 365 \
        -subj "/CN=$DOMAIN_NAME" -addext "subjectAltName=DNS:$DOMAIN_NAME" \
        -keyout /etc/nginx/tls/site.key -out /etc/nginx/tls/site.crt
fi

exec "$@"
