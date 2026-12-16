#!/bin/sh
set -eu

cd /var/www/html
if [ ! -f wp-includes/version.php ]; then
    cp -a /usr/src/wordpress/. .
    chown -R www-data:www-data .
fi
install -o root -g www-data -m 0640 /usr/local/share/inception/wp-config.php wp-config.php
install -d -o root -g www-data -m 0750 /run/wordpress
install -o root -g www-data -m 0640 /run/secrets/db_password /run/wordpress/db_password

if [ ! -f .wp-keys.php ]; then
    keys=$(mktemp .wp-keys.XXXXXX)
    php -r '
        echo "<?php\n";
        foreach (["AUTH", "SECURE_AUTH", "LOGGED_IN", "NONCE"] as $name) {
            foreach (["KEY", "SALT"] as $type) {
                printf("define(%s, %s);\n", var_export($name . "_" . $type, true),
                    var_export(bin2hex(random_bytes(32)), true));
            }
        }
    ' > "$keys"
    chown root:www-data "$keys"
    chmod 0640 "$keys"
    mv "$keys" .wp-keys.php
fi

if [ ! -f .inception-initialized ]; then
    cleanup() {
        rm -f /run/wordpress/wp_admin_password /run/wordpress/wp_user_password
    }
    trap cleanup EXIT
    trap 'exit 143' TERM
    trap 'exit 130' INT
    for secret in wp_admin_password wp_user_password; do
        install -o root -g www-data -m 0640 "/run/secrets/$secret" "/run/wordpress/$secret"
    done
    runuser -u www-data -- php /usr/local/share/inception/bootstrap.php
    cleanup
    trap - EXIT INT TERM
    touch .inception-initialized
fi

exec "$@"
