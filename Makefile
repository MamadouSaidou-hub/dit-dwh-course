#  DWH Course — commandes tout-en-un
#
# Prérequis : Docker Desktop (Windows/Mac) ou Docker Engine + compose (Linux),
# 8 GB de RAM disponibles, make (sur Windows : via Git Bash ou WSL).
#
# Usage : `make help` pour la liste complète.

SHELL := /bin/bash
COMPOSE := docker compose

.DEFAULT_GOAL := help

.PHONY: help up down restart build rebuild logs ps status \
        seed extract transform pipeline reset nuke \
        psql-source psql-dwh dbt-shell airflow-shell

help: ## Affiche cette aide
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "  \033[36m%-16s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

# ──────── Lifecycle ────────

up: ## Démarre toute la stack (build si nécessaire) et attend que ce soit healthy
	$(COMPOSE) up -d --build
	@echo ""
	@echo "Attente du démarrage complet d'Airflow (jusqu'à 3 min)..."
	@until [ "$$($(COMPOSE) ps --format '{{.Service}} {{.Health}}' | grep '^airflow ' | awk '{print $$2}')" = "healthy" ]; do \
		sleep 5; echo -n "." ; \
	done
	@echo ""
	@echo "Stack prête :"
	@echo "  • Airflow   : http://localhost:8080  (admin/admin)"
	@echo "  • Metabase  : http://localhost:3030"
	@echo "  • Jupyter   : http://localhost:8888  (token: dwh2024)"
	@echo "  • Adminer   : http://localhost:8081"

down: ## Arrête les containers (garde les volumes)
	$(COMPOSE) down

restart: ## Redémarre la stack
	$(COMPOSE) restart

build: ## Construit les images sans démarrer
	$(COMPOSE) build

rebuild: ## Rebuild complet sans cache (après update)
	$(COMPOSE) build --no-cache

ps: status ## Alias de status
status: ## Affiche l'état des containers
	$(COMPOSE) ps

logs: ## Suit les logs de tous les services (Ctrl+C pour sortir)
	$(COMPOSE) logs -f --tail=50

# ──────── Pipeline ────────

extract: ## Déclenche le DAG extract_load et attend la fin
	@docker exec airflow airflow dags unpause extract_load >/dev/null
	@RUN_ID=$$(docker exec airflow airflow dags trigger extract_load -o json 2>/dev/null | python3 -c "import sys,json; print(json.load(sys.stdin)[0]['run_id'])"); \
	echo "Triggered extract_load (run_id=$$RUN_ID)"; \
	until STATE=$$(docker exec airflow airflow dags list-runs -d extract_load 2>/dev/null | grep "$$RUN_ID" | awk -F'|' '{print $$3}' | tr -d ' '); [ "$$STATE" = "success" ] || [ "$$STATE" = "failed" ]; do \
		sleep 5; echo -n "." ; \
	done; \
	echo ""; echo "extract_load → $$STATE"

transform: ## Déclenche le DAG run_dbt et attend la fin
	@docker exec airflow airflow dags unpause run_dbt >/dev/null
	@RUN_ID=$$(docker exec airflow airflow dags trigger run_dbt -o json 2>/dev/null | python3 -c "import sys,json; print(json.load(sys.stdin)[0]['run_id'])"); \
	echo "Triggered run_dbt (run_id=$$RUN_ID)"; \
	until STATE=$$(docker exec airflow airflow dags list-runs -d run_dbt 2>/dev/null | grep "$$RUN_ID" | awk -F'|' '{print $$3}' | tr -d ' '); [ "$$STATE" = "success" ] || [ "$$STATE" = "failed" ]; do \
		sleep 10; echo -n "." ; \
	done; \
	echo ""; echo "run_dbt → $$STATE"

pipeline: extract transform ## Pipeline complète : extract_load puis run_dbt

seed: ## Vérifie que la source a bien les données de démo
	@docker exec pg-source psql -U $${SOURCE_DB_USER:-source_user} -d $${SOURCE_DB_NAME:-boutique_oltp} \
	  -c "SELECT 'products' AS t, count(*) FROM products UNION ALL SELECT 'stores', count(*) FROM stores UNION ALL SELECT 'customers', count(*) FROM customers UNION ALL SELECT 'sales', count(*) FROM sales;"

# ──────── Debug / shells ────────

psql-source: ## Ouvre un psql sur la base source
	docker exec -it pg-source psql -U $${SOURCE_DB_USER:-source_user} -d $${SOURCE_DB_NAME:-boutique_oltp}

psql-dwh: ## Ouvre un psql sur le DWH
	docker exec -it pg-dwh psql -U $${DWH_DB_USER:-dwh_user} -d $${DWH_DB_NAME:-data_warehouse}

dbt-shell: ## Ouvre un shell dans le container dbt
	docker exec -it dbt bash

airflow-shell: ## Ouvre un shell dans le container airflow
	docker exec -it airflow bash

# ──────── Reset ────────

reset: ## Reset uniquement les données du DWH (garde la source)
	$(COMPOSE) stop postgres-dwh
	docker volume rm dwh-course_pg_dwh_data || true
	$(COMPOSE) up -d postgres-dwh

nuke: ## Supprime TOUT (containers + volumes). Demande confirmation.
	@echo "Cela va supprimer TOUTES les données. Ctrl+C pour annuler, Entrée pour continuer."
	@read _
	$(COMPOSE) down -v
	@echo "Stack détruite. Relancer avec : make up"
