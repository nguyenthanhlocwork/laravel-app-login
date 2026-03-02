#BASE STAGE

FROM php:8.2-fpm-alpine as base

WORKDIR /app

RUN docker-php-ext-install pdo \
    pdo_mysql \
    mbstring \
    bcmath \
    opcache

#DEV STAGE

FROM base AS dev

ENV APP_ENV=development

COPY composer.json composer.lock ./
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer
RUN composer install --no-interaction

COPY . .

CMD ["php-fpm"]

#TEST STAGE

FROM base AS test

ENV APP_ENV=testing

COPY composer.json composer.lock ./
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer
RUN composer install --no-interaction

COPY . .

CMD ["php", "artisan", "test"]

#BUILD dependencies production

FROM composer:latest AS build

WORKDIR /app

COPY composer.json composer.lock ./
RUN composer install --no-dev \
    --optimize-autoloader \
    --no-interaction

COPY . .

#PRODUCTION stage

FROM base AS prod

ENV APP_ENV=production

RUN addgroup -g 1000 app \
    && adduser -G app -g app -s /bin/sh -D app

COPY --from=build /app /app
RUN chown -R app:app /app/storage /app/bootstrap/cache
USER app

CMD ["php-fpm"]




    

