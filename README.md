*This project has been created as part of the 42 curriculum by danda-si.*

# Inception

## Description

Inception is a small WordPress infrastructure built for the 42 curriculum. Three custom Docker images run in a Debian virtual machine. NGINX serves HTTPS and forwards PHP requests to WordPress with PHP-FPM. WordPress stores its database in MariaDB.

## Instructions

Use a virtual machine with Docker Engine, Docker Compose v2, GNU Make and OpenSSL. Open a shell in the project root. Run `make` if your account can access Docker. On the current VM, use the following command.

```sh
make DOCKER='sudo docker'
```

The Makefile prepares the configuration and secrets, builds the images with Compose, starts the services and waits for their startup checks. The default domain is `danda-si.42.fr`. Configure local name resolution as described in [USER_DOC.md](USER_DOC.md). That guide also covers access, checks and shutdown. See [DEV_DOC.md](DEV_DOC.md) for setup and development details.

## Project description

Compose builds each service using its own Dockerfile and the Debian 12 Bookworm base. MariaDB, PHP and NGINX come from the Debian package repositories. The WordPress source archive comes from WordPress.org. MariaDB and PHP-FPM listen on the private Docker network, and NGINX publishes TCP 443 for TLS 1.2 and 1.3. Each main process runs in the foreground as PID 1 so it receives Docker stop signals directly. The restart policy recovers failed containers and honors intentional stops.

| Comparison | First option | Second option |
| --- | --- | --- |
| Virtual machines and Docker | A VM runs a guest kernel on virtual hardware. | Docker containers share the VM's Linux kernel and isolate processes, filesystems and networking. |
| Secrets and environment variables | Compose mounts secrets as files for selected services. The source files remain on the VM and need filesystem protection. | Environment variables carry settings such as the domain and database name. Container inspection can expose their values. |
| Docker network and host network | A Docker bridge provides service discovery by name and isolates container ports. | Host networking shares the host network namespace with the container. |
| Docker volumes and bind mounts | A named volume is an engine-managed object with a name and a driver. Here the local driver maps each volume to a directory under `/home/danda-si/data`. | A direct bind mount attaches a host path directly in the service configuration. Docker reports it as type `bind`. |

## Resources

- [Docker Engine installation on Debian](https://docs.docker.com/engine/install/debian/)
- [Docker Compose services reference](https://docs.docker.com/reference/compose-file/services/)
- [Docker Compose volumes reference](https://docs.docker.com/reference/compose-file/volumes/)
- [Docker Compose secrets guide](https://docs.docker.com/compose/how-tos/use-secrets/)
- [NGINX HTTPS configuration guide](https://nginx.org/en/docs/http/configuring_https_servers.html)
- [PHP-FPM configuration reference](https://www.php.net/manual/en/install.fpm.configuration.php)
- [MariaDB initialization reference](https://mariadb.com/docs/server/clients-and-utilities/deployment-tools/mariadb-install-db)
- [WordPress release archive](https://wordpress.org/download/releases/)

Codex assisted with the environment audit, Compose architecture, Dockerfiles, service configuration, initialization scripts, Makefile, documentation and static configuration checks. The runtime checks in [DEV_DOC.md](DEV_DOC.md) support hands-on verification and peer review before evaluation.
