FROM debian:bookworm

RUN apt-get update \
    && apt-get install -y --no-install-recommends mariadb-server \
    && rm -rf /var/lib/apt/lists/* /var/lib/mysql/*

COPY conf/inception.cnf /etc/mysql/mariadb.conf.d/99-inception.cnf
COPY --chmod=755 tools/entrypoint.sh /usr/local/bin/entrypoint
COPY --chmod=755 tools/healthcheck.sh /usr/local/bin/db-healthcheck

ENTRYPOINT ["/usr/local/bin/entrypoint"]
CMD ["mariadbd", "--user=mysql"]
