.DEFAULT_GOAL := help

ENV_FILE ?= .env
DBT_PROFILES_DIR ?= .

.PHONY: help
help: ## Show this help
	@echo "Available commands:"
	@awk 'BEGIN {FS=":.*##"} /^[a-zA-Z0-9_.-]+:.*##/ {printf "  %-24s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

.PHONY: env
env: ## Print expected env vars (uses .env)
	@echo "Using ENV_FILE=$(ENV_FILE)"
	@echo "Expected vars: DBT_POSTGRES_HOST DBT_POSTGRES_PORT DBT_POSTGRES_USER DBT_POSTGRES_PASSWORD DBT_POSTGRES_DBNAME DBT_POSTGRES_SCHEMA"
	@echo "Tip: cp .env.example .env"

# --- Docker (Postgres only) ---

.PHONY: up
up: ## Start Postgres in Docker (detached)
	@docker compose up -d --remove-orphans postgres

.PHONY: down
down: ## Stop Postgres containers
	@docker compose down

.PHONY: reset-db
reset-db: ## Stop + remove Postgres volume (DANGEROUS: deletes data)
	@docker compose down -v

.PHONY: logs
logs: ## Tail Postgres logs
	@docker compose logs -f postgres

.PHONY: psql
psql: ## Open a psql shell inside the Postgres container
	@docker compose exec -it postgres psql -U "$${DBT_POSTGRES_USER:-postgres}" -d "$${DBT_POSTGRES_DBNAME:-postgres}"

# --- Python / uv + dbt Core (execution) ---

.PHONY: uv-sync
uv-sync: ## Install/update Python env with uv
	@uv sync

.PHONY: dbt-seed

dbt-seed: ## Run dbt seed via uv (requires Postgres up)
	@set -a; [ -f $(ENV_FILE) ] && . $(ENV_FILE); set +a; DBT_PROFILES_DIR=$(DBT_PROFILES_DIR) uv run dbt seed

.PHONY: dbt-run

dbt-run: ## Run dbt run via uv (requires Postgres up)
	@set -a; [ -f $(ENV_FILE) ] && . $(ENV_FILE); set +a; DBT_PROFILES_DIR=$(DBT_PROFILES_DIR) uv run dbt run

.PHONY: dbt-test

dbt-test: ## Run dbt test via uv (requires Postgres up)
	@set -a; [ -f $(ENV_FILE) ] && . $(ENV_FILE); set +a; DBT_PROFILES_DIR=$(DBT_PROFILES_DIR) uv run dbt test

.PHONY: dbt-build

dbt-build: ## Run dbt seed+run+test via uv
	@$(MAKE) dbt-seed
	@$(MAKE) dbt-run
	@$(MAKE) dbt-test

# --- Fusion (parse/compile only) ---

.PHONY: fusion-parse
fusion-parse: ## Run dbt Fusion parse (no database required)
	@DBT_PROFILES_DIR=$(DBT_PROFILES_DIR) dbtf parse

.PHONY: fusion-compile
fusion-compile: ## Run dbt Fusion compile (no database required)
	@DBT_PROFILES_DIR=$(DBT_PROFILES_DIR) dbtf compile
