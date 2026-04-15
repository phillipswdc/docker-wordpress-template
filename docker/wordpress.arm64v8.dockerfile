FROM arm64v8/wordpress:6.6.1-php8.3-apache

RUN a2enmod ssl && a2enmod socache_shmcb

RUN apt-get update \
 && apt-get install -y --no-install-recommends htop \
 && rm -rf /var/lib/apt/lists/*


## adding certs
ADD ./config/apache/000-default.conf /etc/apache2/sites-available/000-default.conf
ADD ./config/apache/000-default.ssl.conf /etc/apache2/sites-enabled/000-default.ssl.conf

## SSL certificates for local development
ADD ./config/apache/certs/local-dev.crt /etc/ssl/certs/local-dev.crt
ADD ./config/apache/certs/local-dev.key /etc/ssl/private/local-dev.key
