FROM composer:2@sha256:e9b7acaf51666397cca0df2e570b7e1bf01a3bb8154737244025b6e215baaa0e AS composer
FROM php:8.4-apache-bookworm@sha256:98d1970c5c3496f512afbc95e9aca9f7f6aaf901a54429e5dca31c07ab139c24

RUN apt-get update && apt-get install -y --no-install-recommends \
        libfreetype6-dev libjpeg62-turbo-dev libpng-dev libzip-dev libicu-dev curl \
    && docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j2 pdo_mysql gd zip intl opcache \
    && rm -rf /var/lib/apt/lists/* \
    && a2enmod rewrite headers \
    && cp "$PHP_INI_DIR/php.ini-production" "$PHP_INI_DIR/php.ini" \
    && printf 'upload_max_filesize=20M\npost_max_size=24M\n' > "$PHP_INI_DIR/conf.d/files.ini"

COPY deploy/contabo/api.conf /etc/apache2/sites-available/000-default.conf
WORKDIR /var/www/html
COPY composer.json composer.lock bootstrap.php ./
COPY src/ src/
COPY api/ api/
COPY emails/ emails/
COPY scripts/ scripts/
RUN --mount=from=composer,source=/usr/bin/composer,target=/usr/bin/composer \
    composer install --no-dev --no-plugins --no-scripts --prefer-dist --no-interaction --optimize-autoloader \
    && composer check-platform-reqs --no-dev
