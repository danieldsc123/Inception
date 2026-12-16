<?php
define('DB_NAME', getenv('DB_NAME'));
define('DB_USER', getenv('DB_USER'));
define('DB_PASSWORD', rtrim(file_get_contents('/run/wordpress/db_password'), "\r\n"));
define('DB_HOST', 'mariadb:3306');
define('DB_CHARSET', 'utf8mb4');
define('DB_COLLATE', '');

define('WP_HOME', 'https://' . getenv('DOMAIN_NAME'));
define('WP_SITEURL', WP_HOME);
define('FORCE_SSL_ADMIN', true);
require __DIR__ . '/.wp-keys.php';

$table_prefix = 'wp_';
if (!defined('ABSPATH')) {
    define('ABSPATH', __DIR__ . '/');
}
require ABSPATH . 'wp-settings.php';
