# DWH Course — Data Warehouse Hands-on Lab

Cluster Docker complet pour un cours de 20h sur le Data Warehousing.
Contexte métier : chaîne de boutiques en **Afrique de l'Ouest** (Sénégal, Guinée, Djibouti).

---

## Prérequis

Vérifie que tu as **tout ça** avant de commencer :

| Outil          | Version min | Vérification                    |
|----------------|-------------|---------------------------------|
| Docker         | 24.0        | `docker --version`              |
| Docker Compose | v2.20       | `docker compose version`        |
| RAM libre      | **6 GB**    | Fermer Chrome, Teams, etc.      |
| Disque libre   | 10 GB       | pour images + volumes           |
| `make`         | optionnel   | Git Bash (Windows) ou WSL/Linux |

**Windows** : installer Docker Desktop + Git Bash. Les commandes `make` passent par Git Bash.
**Mac** : Docker Desktop suffit.
**Linux** : `docker` + `docker compose` natifs.

Si `make` n'est pas dispo, toutes les commandes `make X` ont leur équivalent `docker compose` dans le Makefile — ouvre-le pour les voir.

---

## Démarrage rapide

```bash
# 0. Cloner le repo
git clone https://github.com/MamadouSaidou-hub/dit-dwh-course
cd dit-dwh-course

# 1. Copier le template d'environnement
cp .env.example .env

# 2. Générer une Fernet key pour Airflow (OBLIGATOIRE)
#    Linux/Mac/Git Bash :
docker run --rm python:3.11-slim bash -c \
  "pip install -q cryptography && python -c 'from cryptography.fernet import Fernet; print(Fernet.generate_key().decode())'"
#    → Copier la sortie (ex: "koe4XpSpR7CktesK5R0VkAF9JcOLfmt29aTDtfTvAyQ=")
#    → Ouvrir .env et remplacer la ligne AIRFLOW__CORE__FERNET_KEY=REMPLACE_ME_... par la clé obtenue

# 3. Démarrer toute la stack (build inclus, ~3-5 min la première fois)
make up

# 4. Vérifier que la source a bien les données de démo
make seed

# 5. Lancer la pipeline complète (extract puis dbt)
make pipeline

# 6. Explorer dans Metabase, Jupyter, Adminer
```

### Pourquoi une Fernet key ?

Airflow chiffre les mots de passe des connexions (celles vers `postgres-source` et `postgres-dwh` créées par `init-airflow.sh`) avec cette clé. Si tu la régénères après coup, les connexions existantes deviennent illisibles — fais-la une bonne fois au départ et garde-la dans ton `.env` local.

**Windows sans Docker en Bash ?** Depuis PowerShell :
```powershell
docker run --rm python:3.11-slim python -c "from cryptography.fernet import Fernet; print(Fernet.generate_key().decode())"
```
(sans `pip install` car l'image slim ne l'a pas → fallback :)
```powershell
python -c "from cryptography.fernet import Fernet; print(Fernet.generate_key().decode())"
# si Python local a déjà cryptography installé
```

## Services exposés

| Service         | Port  | URL                   | Credentials             |
|-----------------|-------|-----------------------|-------------------------|
| PostgreSQL OLTP | 5432  | `localhost:5432`      | `source_user` / `source_pass_2024` |
| PostgreSQL DWH  | 5433  | `localhost:5433`      | `dwh_user` / `dwh_pass_2024`       |
| Airflow         | 8080  | http://localhost:8080 | `admin` / `admin`       |
| Metabase        | 3030  | http://localhost:3030 | setup au 1er login      |
| Jupyter         | 8888  | http://localhost:8888 | token : `dwh2024`       |
| Adminer         | 8081  | http://localhost:8081 | identifiants ci-dessus  |

---

## Architecture

```
┌───────────────┐  extract_load   ┌───────────┐   dbt run    ┌──────────────────┐
│   OLTP DB     │ ──────────────> │  raw.*    │ ───────────> │ staging → dwh →  │
│  (source)     │  (Airflow DAG)  │ (Postgres)│ (dbt models) │      marts       │
│  port:5432    │                 │ port:5433 │              │                  │
└───────────────┘                 └───────────┘              └────────┬─────────┘
                                                                      │
                                              ┌──────────────┐        │
                                              │   Metabase   │ <──────┘
                                              │  port:3030   │
                                              └──────────────┘
```

### Schémas DWH (4 couches)

- **`raw`** → images brutes des tables source (truncate + reload par Airflow extract_load)
- **`staging`** → vues dbt (nettoyage, typage, enrichissement léger)
- **`dwh`** → vues intermédiaires + dimensions + faits (par dbt)
- **`marts`** → tables analytiques pour la BI (par dbt)

Pourquoi cette séparation `raw` / `staging` : Airflow charge dans `raw.*` et dbt matérialise `staging.stg_*` séparément — sinon collision de noms (une table et une vue dbt ne peuvent pas porter le même nom dans le même schéma).

### Modèles dbt

```
staging/           → Views (lecture depuis raw, nettoyage, typage)
  stg_products, stg_stores, stg_customers, stg_sales
  (sources: raw.products, raw.stores, raw.customers, raw.sales)

intermediate/      → Views dans dwh (dimensions & faits)
  int_dim_date, int_dim_product, int_dim_store, int_dim_customer
  int_fact_sales

marts/             → Tables dans marts (couche BI)
  mart_sales_monthly        — agrégation mensuelle
  mart_product_performance  — performance + ranking
  mart_customer_rfm         — segmentation RFM
```

---

## Commandes utiles (`make help`)

```bash
make up           # Démarre tout et attend que ce soit prêt
make down         # Arrête (garde les volumes)
make pipeline     # Lance extract_load puis run_dbt
make extract      # Lance seulement extract_load
make transform    # Lance seulement run_dbt
make status       # Voir l'état des containers
make logs         # Suivre tous les logs

make psql-dwh     # Ouvre un psql dans le DWH
make psql-source  # Ouvre un psql dans la source
make dbt-shell    # Shell dans le container dbt
make airflow-shell # Shell dans le container airflow

make reset        # Recrée uniquement le DWH (garde la source)
make nuke         # SUPPRIME TOUT (confirmation requise)
```

### Exécuter dbt à la main

```bash
make dbt-shell
cd /opt/dbt
dbt deps
dbt run
dbt test
dbt docs generate && dbt docs serve   # docs sur :8080 interne (map un port si besoin)
```

---

## Dataset

- **40 produits** contextualisés (riz, huile, télécom, énergie, matériaux)
- **12 magasins** (6 Sénégal, 4 Guinée, 2 Djibouti)
- **200 clients** (noms ouest-africains)
- **~15 000 ventes** (2022-2024)
- Montants en **XOF (Franc CFA)**
- Paiements : Espèces, Orange Money, Wave, Free Money, Carte bancaire

---

## Dépannage

### `airflow: command not found` dans les logs
Un build précédent a cassé l'image. Rebuild propre :
```bash
make rebuild
make up
```

### Airflow ne démarre pas / health "starting" pendant 5+ min
Regarder les logs : `docker logs airflow`. Causes fréquentes :
- `Fernet key must be 32 url-safe base64-encoded bytes` → la variable `AIRFLOW__CORE__FERNET_KEY` dans `.env` doit être une vraie clé Fernet. Régénérer :
  ```bash
  docker run --rm python:3.11-slim bash -c "pip install -q cryptography && python -c 'from cryptography.fernet import Fernet; print(Fernet.generate_key().decode())'"
  ```
- Port 8080 déjà pris → modifier le mapping `"8080:8080"` dans `docker-compose.yml`.

### Le DAG `extract_load` échoue avec `The conn_id 'postgres_source' isn't defined`
Les connexions auraient dû être créées par le script d'init. Vérifier :
```bash
docker exec airflow airflow connections list
```
Si vide, redémarrer le container airflow : `docker compose restart airflow`.

### Le DAG `run_dbt` reste bloqué sur `wait_for_extract_load`
Le sensor cherche un run `extract_load` success dans les dernières 24h. Lancer `make extract` d'abord.

### dbt échoue : `relation "staging.stg_xxx" does not exist`
Ancienne config : les tables Airflow et les vues dbt se marchaient dessus. Vérifier que `extract_load` charge bien dans `raw.*` (pas `staging.stg_*`) et que `dbt/models/staging/sources.yml` pointe `schema: raw`. Puis `make reset && make pipeline`.

### `make: command not found` (Windows)
Deux options :
1. Installer Git Bash qui inclut make, OU
2. Utiliser WSL, OU
3. Lire le `Makefile` et exécuter les commandes `docker compose` à la main.

### "out of memory" / Metabase ou Airflow crashe
8 GB sont le strict minimum. Fermer Chrome/Teams/Slack. Si vraiment serré, ne pas lancer Metabase :
```bash
docker compose up -d --scale metabase=0 --scale postgres-metabase=0
```

### Reset total (dernier recours)
```bash
make nuke
make up
make pipeline
```

---

## Arrêt propre

```bash
make down        # Stop (garde les volumes → redémarre vite)
make nuke        # Stop + supprime les volumes (repart de zéro)
```
