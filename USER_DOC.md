# User guide

The stack provides a WordPress website over HTTPS. NGINX accepts browser requests, PHP-FPM runs WordPress, and MariaDB stores site content and users.

## Start and stop

From the project root on the VM, run the following commands. Use the default `make` commands if your account already has Docker access.

```sh
make DOCKER='sudo docker'
make ps DOCKER='sudo docker'
make stop DOCKER='sudo docker'
```

`make ps` shows service status. `make stop` stops the containers and preserves their data. Use `make DOCKER='sudo docker'` to start them again.

## Open the site

Map `danda-si.42.fr` on the machine that runs your browser. For a browser inside the VM, add `127.0.0.1 danda-si.42.fr` to the VM's hosts file. If the browser runs on the VirtualBox host and can reach the VM directly, map the domain to the VM's reachable IP address. For a NAT-only VM, configure VirtualBox to forward TCP 443 from the host loopback address to guest TCP 443, then map the domain to `127.0.0.1` on the host. The browser reads the hosts file on its own machine, even when VS Code uses Remote SSH.

- Website at <https://danda-si.42.fr/>
- Dashboard at <https://danda-si.42.fr/wp-admin/>

NGINX generates a self-signed certificate for the domain. To trust it in the browser, export the public certificate and import it into the browser or operating system trust store. A newly created NGINX container generates a new certificate.

```sh
sudo docker compose -f srcs/docker-compose.yml --env-file srcs/.env \
  cp nginx:/etc/nginx/tls/site.crt /tmp/danda-si.42.fr.crt
```

## Credentials and status

The default administrator is `danda-si` and the default editor is `editor42`. Their initial passwords are in `secrets/wp_admin_password.txt` and `secrets/wp_user_password.txt`. View these files privately. To change an existing WordPress password, use the user's profile in the dashboard and store the updated password securely. The bootstrap files supply credentials for the initial installation.

Check `make ps DOCKER='sudo docker'` for service health, open the website, and sign in to the dashboard. For startup or connection errors, run `make logs DOCKER='sudo docker'`.
