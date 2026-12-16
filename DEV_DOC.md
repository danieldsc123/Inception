# Developer guide

## Set up the VM

Install Docker Engine and the Compose v2 plugin, Make and OpenSSL. For Debian 13 using Debian's repositories, the package names are `docker.io` and `docker-compose`. Verify access with `sudo docker version` and verify the plugin with `docker compose version`.

Run the commands from the repository root. `make setup` copies `srcs/.env.example` to `srcs/.env` if needed, creates the two data directories and generates missing credentials with OpenSSL. Review the non-secret settings before the first start. Use 32-byte hexadecimal values for the database password files if you supply your own.

| Secret file under `secrets/` | Purpose |
| --- | --- |
| `db_password.txt` | MariaDB application account, mounted in MariaDB and WordPress |
| `db_root_password.txt` | MariaDB root password for local access |
| `wp_admin_password.txt` | Initial WordPress administrator password |
| `wp_user_password.txt` | Initial WordPress editor password |

Keep the files private. Existing secrets are preserved by setup. An initialized database stores its credentials internally. For database password rotation, change the database account and coordinate the on-disk secret and container recreation. For WordPress account rotation, change the password through WordPress.

## Build and manage

```sh
make config
make build DOCKER='sudo docker'
make DOCKER='sudo docker'
make ps DOCKER='sudo docker'
make logs DOCKER='sudo docker'
make stop DOCKER='sudo docker'
make down DOCKER='sudo docker'
```

Each service has an independent build context. The source secret files and the local environment file are outside those contexts. Compose mounts the secrets at runtime. MariaDB bootstraps its system tables and grants database access over a temporary Unix socket before starting its network listener. WordPress then initializes the site and its two users before starting PHP-FPM. NGINX starts after PHP-FPM is ready and shares the website volume in read-only mode. Its health check requests the front page over HTTPS using the configured hostname.

## Persistence

Compose creates `inception_mariadb_data` and `inception_wordpress_data`. The local driver binds them to `/home/danda-si/data/mariadb` and `/home/danda-si/data/wordpress`. Docker reports these service mounts as type `volume`. MariaDB stores the tables and users in its volume. WordPress stores the application files, uploads and generated authentication keys in its volume. Back up both host directories together with the local configuration and secrets.

```sh
sudo docker volume inspect inception_mariadb_data inception_wordpress_data
sudo docker inspect inception-mariadb-1 inception-wordpress-1 inception-nginx-1 \
  --format '{{.Name}} {{range .Mounts}}{{.Type}}:{{.Name}}:{{.Destination}}:rw={{.RW}} {{end}}'
sudo docker network inspect inception_inception
sudo docker port inception-nginx-1
```

`make down` removes containers and the project network while preserving the named volumes and host data. To verify persistence, create a draft post and upload a file, run `make down DOCKER='sudo docker'`, start again and verify both through the dashboard.

## Runtime checks

Run these commands inside the VM after startup. The `--resolve` flag directs the VM test to its loopback interface. The `-k` option is for testing the self-signed certificate on that local connection.

```sh
curl -fk --resolve danda-si.42.fr:443:127.0.0.1 https://danda-si.42.fr/ -o /dev/null
openssl s_client -connect 127.0.0.1:443 -servername danda-si.42.fr -tls1_2 </dev/null
openssl s_client -connect 127.0.0.1:443 -servername danda-si.42.fr -tls1_3 </dev/null
openssl s_client -connect 127.0.0.1:443 -servername danda-si.42.fr -tls1_1 -cipher 'DEFAULT:@SECLEVEL=0' </dev/null
sudo docker inspect --format '{{.Name}} {{.HostConfig.RestartPolicy.Name}}' \
  inception-mariadb-1 inception-wordpress-1 inception-nginx-1
sudo docker compose -f srcs/docker-compose.yml --env-file srcs/.env top
```

Expect successful TLS 1.2 and 1.3 handshakes and a failed TLS 1.1 handshake. Check both accounts in the dashboard and verify that only NGINX has a published port. During a controlled restart test, stop a service's PID 1 from inside its container and inspect its Docker restart count. Verify that the site recovers afterward.
