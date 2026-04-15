FROM wordpress:6.6.1-php8.3-apache

RUN a2enmod ssl && a2enmod socache_shmcb \
    && pecl install "xdebug" \
    && docker-php-ext-enable xdebug

## Apache configuration
ADD ./config/apache/000-default.conf /etc/apache2/sites-available/000-default.conf
ADD ./config/apache/000-default.ssl.conf /etc/apache2/sites-enabled/000-default.ssl.conf

## SSL certificates for local development
ADD ./config/apache/certs/local-dev.crt /etc/ssl/certs/local-dev.crt
ADD ./config/apache/certs/local-dev.key /etc/ssl/private/local-dev.key
