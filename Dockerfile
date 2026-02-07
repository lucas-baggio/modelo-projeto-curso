FROM php:8.4-cli

# 1. Instala o GIT e outras dependências de sistema essenciais
RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    unzip \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# 2. Instala as extensões PHP (usando o script rápido)
ADD https://github.com/mlocati/docker-php-extension-installer/releases/latest/download/install-php-extensions /usr/bin/
RUN chmod +x /usr/bin/install-php-extensions && \
    install-php-extensions pdo_pgsql mbstring zip bcmath intl

COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

WORKDIR /var/www/html

# IMPORTANTE: Garantir que o diretório seja considerado seguro pelo Git
# O Laravel costuma dar o erro que você viu se o Git não confia na pasta (comum no Docker)
RUN git config --global --add safe.directory /var/www/html

RUN mkdir -p storage bootstrap/cache && \
    chown -R www-data:www-data /var/www/html && \
    chmod -R 775 storage bootstrap/cache

EXPOSE 8000

CMD ["php", "artisan", "serve", "--host=0.0.0.0", "--port=8000"]
