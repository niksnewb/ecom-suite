# Makefile (repo root)
# Usage: make help

SHELL := /bin/bash

# COMPOSE_FILE := docker/compose/docker-compose.dev.yml
# ENV_FILE     := ./.env

ROOT_DIR := $(abspath $(dir $(lastword $(MAKEFILE_LIST))))
COMPOSE_FILE := $(ROOT_DIR)/docker/compose/docker-compose.dev.yml
ENV_FILE := $(ROOT_DIR)/.env


# Base docker compose command (force project directory + env-file)
# DC := docker compose --project-directory . --env-file $(ENV_FILE) -f $(COMPOSE_FILE)
DC := docker compose --project-directory $(ROOT_DIR) --env-file $(ENV_FILE) -f $(COMPOSE_FILE)

DC_OPT := $(DC) --profile optional

# Default service for targets that accept SERVICE
SERVICE ?=

.PHONY: help check-env up up-opt down stop restart ps pull build logs tail exec sh dbshell db-list db-health reset nuke urls

help:
	@echo "Targets:"
	@echo "  make up              Start dev stack (detached)"
	@echo "  make up-opt          Start dev stack + optional profile (jaeger)"
	@echo "  make down            Stop and remove containers (keeps volumes)"
	@echo "  make stop            Stop containers (keeps containers)"
	@echo "  make restart         Restart containers"
	@echo "  make ps              Show running containers"
	@echo "  make pull            Pull pinned images"
	@echo "  make build           Build images (only if any build: exists)"
	@echo "  make logs            Follow logs for all services"
	@echo "  make logs SERVICE=api  Follow logs for one service"
	@echo "  make tail SERVICE=api  Last 200 lines for one service"
	@echo "  make exec SERVICE=api CMD='env'  Run a command in a service"
	@echo "  make sh SERVICE=api   Open shell in a service"
	@echo "  make dbshell         Open psql shell into Postgres (saleor DB)"
	@echo "  make db-list         List databases in Postgres"
	@echo "  make db-health       Check Postgres readiness"
	@echo "  make reset           Recreate containers (keeps volumes)"
	@echo "  make nuke            Full reset (DOWN + DELETE VOLUMES) - dev only"
	@echo "  make urls            Print local URLs"

check-env:
	@test -f $(ENV_FILE) || (echo "Missing $(ENV_FILE). Create it at repo root."; exit 1)
	@test -f $(COMPOSE_FILE) || (echo "Missing $(COMPOSE_FILE)."; exit 1)

up: check-env
	$(DC) up -d

up-opt: check-env
	$(DC_OPT) up -d

down: check-env
	$(DC) down

stop: check-env
	$(DC) stop

restart: check-env
	$(DC) restart

ps: check-env
	$(DC) ps

pull: check-env
	$(DC) pull

build: check-env
	$(DC) build

logs: check-env
ifneq ($(strip $(SERVICE)),)
	$(DC) logs -f --tail=200 $(SERVICE)
else
	$(DC) logs -f --tail=200
endif

tail: check-env
	@test -n "$(SERVICE)" || (echo "Set SERVICE, e.g. make tail SERVICE=api"; exit 1)
	$(DC) logs --tail=200 $(SERVICE)

exec: check-env
	@test -n "$(SERVICE)" || (echo "Set SERVICE, e.g. make exec SERVICE=api CMD='python --version'"; exit 1)
	@test -n "$(CMD)" || (echo "Set CMD, e.g. make exec SERVICE=api CMD='env'"; exit 1)
	$(DC) exec -T $(SERVICE) bash -lc "$(CMD)"

sh: check-env
	@test -n "$(SERVICE)" || (echo "Set SERVICE, e.g. make sh SERVICE=api"; exit 1)
	$(DC) exec $(SERVICE) bash

# Postgres helpers
dbshell: check-env
	$(DC) exec db bash -lc 'psql -U "$$POSTGRES_USER" -d "$$POSTGRES_DB"'

db-list: check-env
	$(DC) exec -T db bash -lc 'psql -U "$$POSTGRES_USER" -d "$$POSTGRES_DB" -c "\l"'

db-health: check-env
	$(DC) exec -T db bash -lc 'pg_isready -U "$$POSTGRES_USER" -d "$$POSTGRES_DB"'

# Reset containers but keep volumes (data)
reset: check-env
	$(DC) down
	$(DC) up -d

# Full dev wipe (removes volumes => re-runs db-init scripts)
nuke: check-env
	$(DC) down -v
	$(DC) up -d

urls:
	@echo "Saleor GraphQL:  http://localhost:$${SALEOR_PORT:-8000}/graphql/"
	@echo "Dashboard:       http://localhost:$${DASHBOARD_PORT:-9000}/"
	@echo "Mailpit UI:      http://localhost:$${MAILPIT_UI_PORT:-8025}/"
	@echo "Mailpit SMTP:    localhost:$${MAILPIT_SMTP_PORT:-1025}"
	@echo "Postgres:        localhost:$${PG_PORT:-5432}"
	@echo "Redis:           localhost:$${REDIS_PORT:-6379}"
	@echo "Jaeger (opt):    http://localhost:$${JAEGER_UI_PORT:-16686}/"
# 	@echo "Prometheus (opt):http://localhost:$${PROMETHEUS_PORT:-9090}/"
# 	@echo "Grafana (opt):   http://localhost:$${GRAFANA_PORT