ARG version=latest
FROM php:$version

# lowest|highest, passed by mock-server/docker-compose.yml and read by `make install`.
ARG dependencies

# The php:7.3, 7.4 and 8.0 images are Debian 11 (bullseye), whose packages have moved to archive.debian.org.
RUN if grep -q bullseye /etc/os-release; then \
      sed -i "s|http://deb.debian.org/debian|http://archive.debian.org/debian|; s|http://security.debian.org/debian-security|http://archive.debian.org/debian-security|" /etc/apt/sources.list; \
    fi

RUN apt-get update \
    && apt-get install -y zip \
    && apt-get install -y libgmp-dev \
    && docker-php-ext-install gmp

RUN curl -s https://getcomposer.org/installer | php \
    && mv composer.phar /usr/local/bin/composer

# Trust the mock server's api.sendgrid.com certificate (see mock-server/).
COPY mock-server/nginx/cert.crt /usr/local/share/ca-certificates/cert.crt
RUN update-ca-certificates

WORKDIR /app
COPY . .

RUN make install
