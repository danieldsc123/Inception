<?php
$administrator = getenv('WP_ADMIN_USER');
$editor = getenv('WP_USER');
if (!preg_match('/^[a-zA-Z0-9_-]+$/D', $administrator)
    || stripos($administrator, 'admin') !== false
    || !preg_match('/^[a-zA-Z0-9_-]+$/D', $editor)
    || strcasecmp($administrator, $editor) === 0) {
    fwrite(STDERR, "Invalid WordPress usernames.\n");
    exit(1);
}

function bootstrap_password(string $name): string
{
    $password = rtrim(file_get_contents('/run/wordpress/' . $name), "\r\n");
    if ($password === '') {
        fwrite(STDERR, "A WordPress password secret is empty.\n");
        exit(1);
    }
    return $password;
}

define('WP_INSTALLING', true);
require '/var/www/html/wp-load.php';
require_once ABSPATH . 'wp-admin/includes/upgrade.php';
add_filter('pre_wp_mail', '__return_true');

if (!is_blog_installed()) {
    wp_install(
        'Inception',
        $administrator,
        $administrator . '@' . getenv('DOMAIN_NAME'),
        false,
        '',
        bootstrap_password('wp_admin_password')
    );
    update_option('home', WP_HOME);
    update_option('siteurl', WP_SITEURL);
}

$admin_user = get_user_by('login', $administrator);
if (!$admin_user || !in_array('administrator', $admin_user->roles, true)) {
    fwrite(STDERR, "The configured WordPress administrator is missing.\n");
    exit(1);
}

if (!username_exists($editor)) {
    $result = wp_insert_user([
        'user_login' => $editor,
        'user_email' => $editor . '@' . getenv('DOMAIN_NAME'),
        'user_pass' => bootstrap_password('wp_user_password'),
        'role' => 'editor',
    ]);
    if (is_wp_error($result)) {
        fwrite(STDERR, "WordPress could not create the editor.\n");
        exit(1);
    }
}
