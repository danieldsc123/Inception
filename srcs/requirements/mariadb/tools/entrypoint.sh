#!/bin/sh
set -eu

validate_identifier() {
    case "$1" in
        ''|*[!a-zA-Z0-9_]*) echo "Invalid database identifier" >&2; exit 1 ;;
    esac
}

read_password() {
    password=$(cat "$1")
    case "$password" in
        ''|*[!a-fA-F0-9]*) echo "Database secrets must contain hexadecimal characters" >&2; exit 1 ;;
    esac
    printf '%s' "$password"
}

validate_identifier "$DB_NAME"
validate_identifier "$DB_USER"
[ "$DB_USER" != root ]

install -d -o mysql -g mysql -m 0755 /run/mysqld
chown mysql:mysql /var/lib/mysql

marker=/var/lib/mysql/.inception-initialized
if [ ! -e "$marker" ]; then
    db_password=$(read_password /run/secrets/db_password)
    root_password=$(read_password /run/secrets/db_root_password)
    if [ ! -d /var/lib/mysql/mysql ]; then
        mariadb-install-db --user=mysql --auth-root-authentication-method=socket --skip-test-db
    fi

    socket=/run/mysqld/bootstrap.sock
    mariadbd --user=mysql --skip-networking --socket="$socket" --pid-file=/run/mysqld/bootstrap.pid &
    bootstrap_pid=$!
    stop_bootstrap() {
        kill "$bootstrap_pid" 2>/dev/null || :
        wait "$bootstrap_pid" || :
    }
    trap stop_bootstrap EXIT
    trap 'exit 143' TERM
    trap 'exit 130' INT
    for attempt in $(seq 1 60); do
        if mariadb --socket="$socket" --user=root --execute='SELECT 1' >/dev/null 2>&1; then
            break
        fi
        if [ "$attempt" -eq 60 ] || ! kill -0 "$bootstrap_pid" 2>/dev/null; then
            echo "MariaDB bootstrap did not become ready" >&2
            exit 1
        fi
        sleep 1
    done

    if ! mariadb --socket="$socket" --user=root 2>/dev/null <<SQL
CREATE DATABASE IF NOT EXISTS \`$DB_NAME\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS '$DB_USER'@'%' IDENTIFIED BY '$db_password';
ALTER USER '$DB_USER'@'%' IDENTIFIED BY '$db_password';
GRANT ALL PRIVILEGES ON \`$DB_NAME\`.* TO '$DB_USER'@'%';
ALTER USER 'root'@'localhost' IDENTIFIED VIA unix_socket OR mysql_native_password USING PASSWORD('$root_password');
SQL
    then
        echo "MariaDB could not configure the application database and users" >&2
        exit 1
    fi
    kill "$bootstrap_pid"
    wait "$bootstrap_pid"
    trap - EXIT INT TERM
    touch "$marker"
fi

exec "$@"
