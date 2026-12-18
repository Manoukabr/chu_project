# chu_project_pipeline — Pipeline ELT Hospitalier (Médaillon)

> Pipeline qui transforme des données hospitalières brutes en indicateurs fiables (consultations, hospitalisations, décès, satisfaction patients), avec pseudonymisation des données de santé.

## 1. Ce que le projet permet d'éclairer

* **Activité & parcours** : volumes et dynamiques des consultations, hospitalisations et décès.
* **Satisfaction** : suivi des scores patients (ex. indicateurs type e-Satis / Q8).
* **Pilotage territorial** : comparaisons par établissement (FINESS) et périodes sans exposer d'identités.

---

## 2. Contexte & Architecture

Ce projet met en œuvre une architecture **ELT locale** suivant le pattern **Médaillon** (Bronze → Silver → Gold) :

```mermaid
flowchart LR
    A[Sources Brutes<br/>Postgres / CSV / Excel] -->|Python + HMAC-SHA256| B[(Bronze<br/>Parquet)]
    B -->|dbt Core + DuckDB| C[(Silver<br/>slv_* nettoyé)]
    C -->|dbt Core + DuckDB| D[(Gold<br/>Constellation: 2 faits, 11 dims)]
    D -->|Export Parquet / DuckDB| E[Restitution<br/>Streamlit & Power BI]
```

* **Ingestion (`collecte/`)** : extraction des données sources, pseudonymisation déterministe (**HMAC-SHA256**) et stockage en **Parquet** dans la couche Bronze.
* **Transformation (`chu_dbt/`)** : nettoyage, typage, jointures et agrégations orchestrés avec **dbt Core** sur **DuckDB**.
* **Restitution (`restitution/`)** : application multi-pages **Streamlit** (et Power BI hors dépôt).

---

## 3. Modélisation (Constellation & Lignage dbt)

La couche **Gold** repose sur un schéma en **constellation** :

* **2 tables de faits** (événements patient : consultations, hospitalisations, décès ; satisfaction).
* **11 dimensions partagées** (temps, établissement/FINESS, patient pseudonymisé, pathologie, etc.).
* **Clés sentinelles (`0`, `-1`)** pour rattacher proprement les valeurs non renseignées ou absentes sans casser les jointures.

![Lignage dbt](docs/dbt_lineage.png)

---

## 4. Aperçu de la restitution (Streamlit)

*(Les données réelles et le fichier `.duckdb` étant exclus du dépôt pour des raisons de confidentialité, ces captures illustrent le résultat final sur des indicateurs agrégés.)*

![Aperçu du dashboard Streamlit](docs/dashboard_overview.png)

---

## 5. Gouvernance, Sécurité & Qualité

* **Pseudonymisation** : hachage déterministe **HMAC-SHA256** avec clé secrète stockée hors du dépôt (`.env`).
* **Hygiène Git (`.gitignore`)** : exclusion stricte de `data/`, `.env`, `*.duckdb` et `*.pbix`.
* **Tests dbt** : `unique`, `not_null`, `relationships` et `accepted_values` (`CONSULTATION`, `HOSPITALISATION`, `DECES` sur `fct_evenement`).
* **Catalogue & lignage** : générés via `dbt docs generate` et consultables en local (`dbt docs serve`).

---

## 6. Structure du dépôt

```text
chu_project_pipeline/
├── collecte/                 # Ingestion Python -> Parquet Bronze (HMAC-SHA256)
├── chu_dbt/                  # Projet dbt Core (DuckDB)
│   └── models/
│       ├── sources.yml       # Déclaration bronze_postgres & bronze_files
│       ├── silver/           # slv_*.sql + schema.yml
│       └── gold/             # 2 faits, 11 dimensions + schema.yml
├── restitution/
│   ├── streamlit/            # app.py, pages/ & export_gold_to_parquet.py
│   └── power_bi/             # Hors dépôt (*.pbix exclu via .gitignore)
├── docs/                     # Captures (dbt_lineage.png, dashboard_overview.png)
├── data/                     # Hors Git (sources/, bronze/, rejets/)
├── .env.example              # Exemple de variables (sans clé)
├── .gitignore
├── requirements.txt
└── README.md
```

---

## 7. Installation & Exécution locale

> **Note** : les données sources n'étant pas versionnées dans ce dépôt (`data/` exclu via `.gitignore`), la démonstration complète du pipeline s'appuie sur le schéma d'architecture, le DAG dbt et les captures ci-dessus. Pour exécuter le projet en local, placez vos sources dans `data/sources/` et configurez `.env` à partir de `.env.example`.

```powershell
# 1. Environnement
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt

# 2. dbt (tests + documentation)
cd chu_dbt
dbt run
dbt test
dbt docs generate
dbt docs serve

# 3. Application Streamlit
cd ..\restitution\streamlit
streamlit run app.py
```

---

## 8. Mini-glossaire

* **FINESS** : identifiant officiel des établissements sanitaires et médico-sociaux en France.
* **e-Satis** : dispositif national de mesure de la satisfaction et de l'expérience des patients.
* **Constellation** : schéma analytique articulé autour de plusieurs tables de faits partageant des dimensions communes.
* **Clés sentinelles (`0`, `-1`)** : valeurs techniques déterministes pour rattacher proprement les cas non renseignés ou absents sans casser les jointures.

---

## Auteur

**Emmanuel Kaboré** — [GitHub](https://github.com/Manoukabr)
