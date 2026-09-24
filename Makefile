# Project shortcuts. Run `make` to list them.
# .env is loaded and exported, so the loader and dbt read the same settings.
-include .env
export

# dbt 1.12 requires Python 3.9-3.12; the system python3 may be newer.
PYTHON_BIN ?= python3.12
PYTHON := ./.venv/bin/python
DBT := ./.venv/bin/dbt
# profiles.yml lives in the project, not in ~/.dbt/
DBT_PROFILES_DIR := .

.DEFAULT_GOAL := help
.PHONY: help install up down data load build run test docs lineage freshness \
        all preview psql debug reset clean

help:  ## Show this help
	@# firstword: MAKEFILE_LIST also holds .env
	@grep -E '^[a-z-]+:.*?## .*$$' $(firstword $(MAKEFILE_LIST)) \
		| awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-10s\033[0m %s\n", $$1, $$2}'

install:  ## Create the virtualenv, install dbt and its packages
	$(PYTHON_BIN) -m venv .venv
	$(PYTHON) -m pip install --upgrade pip
	$(PYTHON) -m pip install -r requirements.txt
	@test -f .env || cp .env.example .env
	$(DBT) deps

up:  ## Start PostgreSQL and Adminer
	docker compose up -d
	@echo "PostgreSQL on localhost:$(POSTGRES_PORT)  |  Adminer on http://localhost:$(ADMINER_PORT)"

down:  ## Stop the containers, keeping the data
	docker compose down

data:  ## Generate the raw CSV files
	$(PYTHON) scripts/generate_raw_data.py

load:  ## Load the CSVs into the raw schema (extract + load)
	$(PYTHON) -m src.load_raw

build:  ## Run every model and every test (the usual command)
	$(DBT) build

run:  ## Run the models without the tests
	$(DBT) run

test:  ## Run the tests without rebuilding
	$(DBT) test

docs:  ## Generate and serve the documentation and the lineage graph
	$(DBT) docs generate
	$(DBT) docs serve --port 8083

lineage: docs  ## Alias for `make docs` - the lineage graph lives there

freshness:  ## Check how old the raw data is
	$(DBT) source freshness

all: data load build  ## Full pipeline: generate, load, build, test

preview:  ## Print a few rows from each mart
	@$(PYTHON) scripts/preview_marts.py

psql:  ## Open a SQL console
	docker compose exec postgres psql -U $(POSTGRES_USER) -d $(POSTGRES_DB)

debug:  ## Check the dbt connection and configuration
	$(DBT) debug

reset:  ## Wipe the database and start over
	docker compose down -v
	docker compose up -d
	@echo "Database wiped. Run: make all"

clean:  ## Delete generated files
	$(DBT) clean
	rm -rf data/raw/*.csv logs/
	find . -type d -name __pycache__ -prune -exec rm -rf {} +
