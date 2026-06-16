FROM php:8.2-apache
# Install required PHP extensions & Composer
RUN apt-get update && apt-get install -y \
    git unzip curl libzip-dev libpng-dev libonig-dev \
    && docker-php-ext-install pdo_mysql mysqli zip gd mbstring \
    && a2enmod rewrite headers

COPY --from=composer:latest /usr/bin/composer /usr/bin/composer
WORKDIR /var/www/html
