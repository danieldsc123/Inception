FROM debian:bookworm

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl nginx openssl \
    && rm -rf /var/lib/apt/lists/* \
    && rm /etc/nginx/sites-enabled/default

COPY conf/site.conf.template /etc/nginx/inception.conf.template
COPY --chmod=755 tools/entrypoint.sh /usr/local/bin/entrypoint

ENTRYPOINT ["/usr/local/bin/entrypoint"]
STOPSIGNAL SIGQUIT
CMD ["nginx", "-g", "daemon off;"]
