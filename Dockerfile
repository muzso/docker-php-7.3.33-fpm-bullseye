# muzso

FROM php:7.3.33-fpm-bullseye

RUN set -eux; \
	\
	echo "deb http://archive.debian.org/debian/ bullseye main contrib non-free" > /etc/apt/sources.list \
	&& echo "deb-src http://archive.debian.org/debian/ bullseye main contrib non-free" >> /etc/apt/sources.list \
	&& echo "deb http://archive.debian.org/debian-security/ bullseye-security main contrib non-free" >> /etc/apt/sources.list \
	&& echo "deb-src http://archive.debian.org/debian-security/ bullseye-security main contrib non-free" >> /etc/apt/sources.list; \

	# update APT package cache
	apt-get update \
	# update pecl channel definitions
	# https://github.com/docker-library/php/issues/443
	&& pecl update-channels \
	# GD with freetype
        && apt-get install -y --no-install-recommends \
		# Runtime libraries
		libfreetype6 \
		libjpeg62-turbo \
		libpng16-16 \
		# Build dependencies
		libfreetype-dev \
		libjpeg62-turbo-dev \
		libpng-dev \
	&& docker-php-ext-configure gd --with-freetype-dir=/usr/include --with-jpeg-dir=/usr/include \
	&& docker-php-ext-install -j$(nproc) \
		gd \
	&& apt-get purge --auto-remove -y \
		libfreetype-dev \
		libjpeg62-turbo-dev \
		libpng-dev \
	# Uploadprogress
	&& pecl install uploadprogress \
	&& docker-php-ext-enable uploadprogress \
	# MySQL
	&& docker-php-ext-install -j$(nproc) \
		mysqli \
		pdo_mysql \
	# ImageMagick
	&& apt-get install -y --no-install-recommends \
		# Runtime libraries
		libmagickwand-6.q16-6 \
		# Build dependencies
		libmagickwand-dev \
	&& yes "" | pecl install imagick \
	&& docker-php-ext-enable imagick \
	&& apt-get purge --auto-remove -y \
		libmagickwand-dev \
	# clean up
	&& apt-get clean \
	&& rm -rf /var/lib/apt/lists/* \
	&& (sh -c "rm -rf /tmp/*" 2> /dev/null || true) \
	&& (sh -c "rm -rf /var/tmp/*" 2> /dev/null || true) \
	\
	# create a link to the production "php.ini"
	&& cd "$PHP_INI_DIR" \
	&& ln -s php.ini-production php.ini \
	\
	# smoke test
	&& php --version

