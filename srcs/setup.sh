#!/bin/sh
set -eu
umask 077

[ -e srcs/.env ] || cp srcs/.env.example srcs/.env
data_dir=${DATA_DIR:-$(sed -n 's/^DATA_DIR=//p' srcs/.env)}
case "$data_dir" in
    /*) ;;
    *) echo "DATA_DIR must be an absolute path" >&2; exit 1 ;;
esac

(umask 022; mkdir -p "$data_dir/mariadb" "$data_dir/wordpress")
mkdir -p secrets
for name in db_password db_root_password wp_admin_password wp_user_password; do
    target=secrets/$name.txt
    if [ ! -e "$target" ]; then
        temporary=$(mktemp secrets/.password.XXXXXX)
        trap 'rm -f "$temporary"' EXIT
        openssl rand -hex 32 > "$temporary"
        if ! ln "$temporary" "$target" && [ ! -s "$target" ]; then
            exit 1
        fi
        rm -f "$temporary"
        trap - EXIT
    fi
    if [ ! -s "$target" ]; then
        echo "Empty secret file: $target" >&2
        exit 1
    fi
    chmod 600 "$target"
done
