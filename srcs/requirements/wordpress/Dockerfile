FROM debian:bookworm

ARG WORDPRESS_VERSION=7.1.5
ARG WORDPRESS_SHA256=053857d980eaee8702c617c685948becb9be2523ba0dcbc98e4dbb2300367c79

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl php8.2-cli \
       php8.2-fpm php8.2-mysql php8.2-curl php8.2-gd php8.2-mbstring php8.2-xml php8.2-zip \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /usr/src/wordpress \
    && curl -fsSL "https://wordpress.org/wordpress-${WORDPRESS_VERSION}.tar.gz" -o /tmp/wordpress.tar.gz \
    && echo "${WORDPRESS_SHA256}  /tmp/wordpress.tar.gz" | sha256sum -c - \
    && tar -xzf /tmp/wordpress.tar.gz --strip-components=1 -C /usr/src/wordpress \
    && rm /tmp/wordpress.tar.gz

COPY conf/www.conf /etc/php/8.2/fpm/pool.d/www.conf
COPY conf/wp-config.php /usr/local/share/inception/wp-config.php
COPY tools/bootstrap.php /usr/local/share/inception/bootstrap.php
COPY --chmod=755 tools/entrypoint.sh /usr/local/bin/entrypoint

ENTRYPOINT ["/usr/local/bin/entrypoint"]
STOPSIGNAL SIGQUIT
CMD ["php-fpm8.2", "-F"]
