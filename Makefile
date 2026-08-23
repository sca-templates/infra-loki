SHELL := /bin/bash
.ONESHELL:
.SHELLFLAGS := -euo pipefail -c
.DEFAULT_GOAL := help

COMPOSE_FILE := compose.yml
COMPOSE_PROJECT_NAME := loki
COMPOSE := docker compose -f $(COMPOSE_FILE) -p $(COMPOSE_PROJECT_NAME)

.PHONY: help
help:
	@echo 'loki — Log aggregation (Loki store + Promtail shipper)'
	@echo ''
	@echo '  make up            Start Loki (:3100) + Promtail'
	@echo '  make all           setup + up + validate'
	@echo '  make validate      Verify readiness, LogQL API and shipping pipeline'
	@echo '  make down          Stop and remove'
	@echo '  make restart       down + up'
	@echo '  make stop          Stop without removing'
	@echo '  make logs          Live logs'
	@echo '  make ps            Container status'
	@echo '  make clean         down + remove volumes + remove .env'

.PHONY: setup
setup:
	@if [[ ! -f .env ]]; then cp .env.example .env; echo '[OK] .env created from example'; else echo '[OK] .env already present'; fi

.PHONY: up
up:
	@echo '=== Starting Loki stack ==='
	$(COMPOSE) up -d

.PHONY: validate
validate:
	@echo '=== Validating Loki ==='
	scripts/validate.sh

.PHONY: all
all: setup up validate
	@echo ''
	@echo '============================================'
	@echo '  Loki ready:'
	@echo '  LogQL API: http://127.0.0.1:3100/loki/api/v1  (Grafana datasource uid: loki)'
	@echo '  Promtail:  shipping sibling container logs (loopback :9080)'
	@echo '============================================'

.PHONY: down
down:
	@echo '=== Stopping stack ==='
	$(COMPOSE) down

.PHONY: restart
restart: down up

.PHONY: stop
stop:
	$(COMPOSE) stop

.PHONY: logs
logs:
	$(COMPOSE) logs -f

.PHONY: ps
ps:
	$(COMPOSE) ps

.PHONY: clean
clean:
	@echo '=== Cleaning up ==='
	-$(COMPOSE) down -v 2>/dev/null || true
	rm -f .env
	@echo 'Done.'
