# rdm-reference-data-demo

A minimal dbt project that demonstrates using **seed tables as reference data** (lookup tables) and joining them into a model.

## Local setup: Postgres in Docker, dbt on your machine

## Quickstart (Makefile)

Running `make` with no arguments prints the available commands:

```sh
make
```

Typical flow:

```sh
make up
make uv-sync
make dbt-build
```

### 1) Configure settings via `.env`
- Copy `.env.example` → `.env`
- For running dbt from your host machine, `DBT_POSTGRES_HOST` should be `localhost`.

Load the env vars into your shell before running dbt:

```sh
set -a
source .env
set +a
```

### 2) Start Postgres

```sh
docker compose up -d postgres
```

If you previously had a `dbt` service in compose, you may need:

```sh
docker compose up -d --remove-orphans postgres
```

### 3) Run with Fusion (parse/compile)

Fusion works for parsing/compiling this project:

```sh
DBT_PROFILES_DIR=. dbtf parse
DBT_PROFILES_DIR=. dbtf compile
```

Or via the Makefile:

```sh
make fusion-parse
make fusion-compile
```

### 4) Execute models against Postgres (current limitation)

On `dbt-fusion 2.0.0-preview.92`, executing against Postgres currently panics with:

```
not yet implemented: PostgresAdapter::create_schemas_if_not_exists
```

Until that adapter feature is implemented in Fusion, you can still run the demo end-to-end using **dbt Core** against the same Postgres container:

```sh
uv sync

DBT_PROFILES_DIR=. uv run dbt seed
DBT_PROFILES_DIR=. uv run dbt run
DBT_PROFILES_DIR=. uv run dbt test
```

Or via the Makefile:

```sh
make uv-sync
make dbt-seed
make dbt-run
make dbt-test
```

## What to look at
- Seeds (reference data): `seeds/country_codes.csv`, `seeds/product_categories.csv`
- Example facts (also a seed, for a self-contained demo): `seeds/orders.csv`
- Model joining facts + reference data: `models/orders_enriched.sql`
