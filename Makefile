DOCKER ?= docker
COMPOSE = $(DOCKER) compose --env-file srcs/.env -f srcs/docker-compose.yml

.PHONY: all up setup build stop down restart ps logs config

all: up

up: setup
	$(COMPOSE) up --build -d --wait

setup:
	sh srcs/setup.sh

build: setup
	$(COMPOSE) build

stop:
	$(COMPOSE) stop

down:
	$(COMPOSE) down

restart:
	$(COMPOSE) restart

ps:
	$(COMPOSE) ps

logs:
	$(COMPOSE) logs --tail=100

config: setup
	$(COMPOSE) config --quiet
