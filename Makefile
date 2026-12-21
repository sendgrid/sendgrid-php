.PHONY: clean install ci-install test test-integ test-docker test-docker-deps bundle

clean:
	@rm -rf vendor composer.lock sendgrid-php.zip

php_version = `php -v | head -n 1 | cut -d " " -f 2`

install: clean
ifdef GIT_HUB_TOKEN
	composer config -g github-oauth.github.com $(GIT_HUB_TOKEN)
endif

	composer install

ifeq ($(dependencies), lowest)
	composer update --prefer-lowest --prefer-stable -n
endif

ci-install: clean
	composer install --no-dev

test:
	vendor/bin/phpunit test/unit --filter test*
	vendor/bin/phpcs lib/*/*
	vendor/bin/phpstan analyse --memory-limit 1G --no-progress --level 1 lib test

test-integ: test
	vendor/bin/phpunit test --filter test*

version ?= latest
COMPOSE := $(shell docker compose version >/dev/null 2>&1 && echo "docker compose" || echo "docker-compose")
test-docker:
	$(MAKE) test-docker-deps dependencies=lowest
	$(MAKE) test-docker-deps dependencies=highest

test-docker-deps:
	version=$(version) dependencies=$(dependencies) $(COMPOSE) -f mock-server/docker-compose.yml up --build --force-recreate \
		--abort-on-container-exit --exit-code-from helper-runner --remove-orphans; \
	status=$$?; version=$(version) dependencies=$(dependencies) $(COMPOSE) -f mock-server/docker-compose.yml down --remove-orphans; exit $$status

bundle: ci-install
	zip -r sendgrid-php.zip . -x \*.git\* \*composer.json\* \*scripts\* \*test\* \*prism\*
