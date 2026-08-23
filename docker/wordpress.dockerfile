FROM wordpress:php8.3-apache

RUN a2enmod ssl socache_shmcb \
 && apt-get update \
 && apt-get install -y --no-install-recommends htop \
 && pecl install xdebug \
 && docker-php-ext-enable xdebug \
 && rm -rf /var/lib/apt/lists/*
