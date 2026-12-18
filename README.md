
# CHU Healthcare — Pipeline Data Local (DuckDB / dbt / Streamlit)

Pipeline ELT local pour l'analyse de l'activité hospitalière (consultations, hospitalisations, décès, professionnels de santé et satisfaction **e-Satis**), structuré autour d'une architecture **Médaillon (Bronze / Silver / Gold)**, d'un **modèle en constellation** (**2 faits, 11 dimensions**) et d'une **pseudonymisation déterministe HMAC-SHA256**.

## 📌 Aperçu de l'architecture

Le projet remplace un socle lourd par une exécution locale reproductible pour ingérer, transformer et gouverner les flux hospitaliers (`consultations`, `hospitalisations`, `deces`, `e-Satis`).

```mermaid
flowchart LR
  subgraph SRC["1. Sources & Ingestion (collecte/)"]
    PG["PostgreSQL\n(11 tables)"] --> BRZ["Parquet Bronze\n(HMAC-SHA256)"]
    FLT["Fichiers plats\n(décès, hospit., ES)"] --> BRZ
    BRZ -.-> REJ["data/rejets/\n(audit local, hors Git)"]
  end

  subgraph DBT["2. Transformation (DuckDB + dbt)"]
    BRZ --> SLV["Silver (slv_*)\nNettoyage & tests"]
    SLV --> GLD["Gold — Constellation\n2 faits · 11 dimensions\nClés sentinelles (0, -1)"]
  end

  subgraph GOV["3. Gouvernance & Qualité"]
    ENV[".env (clé HMAC)"] -.-> BRZ
    IGN[".gitignore\n(.env, data/, *.pbix)"] -.-> SRC
    DOCS["dbt docs generate\n(localhost:8080)"] -.-> DBT
  end

  subgraph OUT["4. Restitution"]
    GLD --> STR["Streamlit\n(multi-pages + repli)"]
    GLD --> PRQ["Export Parquet\n(local / BI hors Git)"]
  end
```

---

## 1. Contexte & Problématique métier

Les données hospitalières et d'évaluation de la qualité (**e-Satis**) proviennent de sources hétérogènes (bases relationnelles, exports plats, référentiels) et présentent des contraintes fortes :
* Exposition de données nominatives exigeant une pseudonymisation avant exploitation analytique.
* Hétérogénéité des clés, dates et référentiels (établissements, diagnostics, spécialités, médicaments).
* Besoin de restitutions fiables (tableaux de bord, exports Parquet, reporting BI) sans alourdir le dépôt Git avec des binaires volumineux.

### Comparaison : Ancienne vs Nouvelle architecture

| Critère | Ancienne approche | Nouvelle architecture (DuckDB / dbt / Streamlit) |
| :--- | :--- | :--- |
| **Ingestion & stockage** | Lectures directes des sources / fichiers locaux non standardisés | Extraction Python vers **Parquet** (`data/bronze/postgres`, `data/bronze/files`) |
| **Sécurité & RGPD** | Risque d'exposition de données nominatives en aval | **Pseudonymisation déterministe HMAC-SHA256** à l'ingestion (clé isolée dans `.env`) |
| **Transformations** | Scripts ad hoc ou logique métier dispersée dans les rapports BI | Pipeline **dbt Core + DuckDB** structuré en **Bronze / Silver / Gold** |
| **Modélisation** | Jointures à la volée, gestion fragile des valeurs manquantes | **Modèle en constellation** (2 faits, 11 dimensions) avec **clés sentinelles** (`0` = inconnu, `-1` = N/A) |
| **Qualité & lignage** | Contrôles manuels sans documentation centralisée | Tests dbt (`unique`, `not_null`, `relationships`, `accepted_values`) + `dbt docs` |
| **Restitution & Git** | Fichier Power BI monolithique (`*.pbix` ~179 Mo) bloquant GitHub (`GH001`) | App **Streamlit** multi-pages + exports Parquet ; `*.pbix` et `data/` exclus via `.gitignore` |

### Outils & limites de l'ancienne approche
* **Outils :** requêtage direct **PostgreSQL** + fichiers plats (CSV/Excel), scripts ad hoc, et reporting monolithique **Power BI** (`.pbix` ~179 Mo).
* **Limites :** logique métier dispersée (scripts / Power Query / DAX), absence de tests et de lignage automatisés, exposition potentielle de données nominatives en aval, et blocage GitHub sur la taille du binaire (`GH001`).

### Limites de la nouvelle architecture (pistes d'amélioration)
* **Scalabilité & concurrence :** **DuckDB** reste optimisé pour un usage analytique local / mono-utilisateur ; un passage à l'échelle multi-utilisateurs ou temps réel nécessiterait un warehouse distribué (BigQuery, Snowflake, etc.).
* **Automatisation :** pas encore d'orchestrateur (Airflow/Dagster) ni de CI/CD GitHub Actions (`dbt parse` / `dbt test` automatisés sur PR).
* **Traçabilité des rejets :** la journalisation systématique dans `data/rejets/` à chaque run d'ingestion reste à généraliser.
* **Sécurité & RGPD :** le hachage **HMAC-SHA256** protège l'identifiant direct mais impose de sécuriser la clé (`.env`) et de surveiller les risques de ré-identification par croisement de quasi-identifiants.
* **BI hors dépôt :** le fichier `.pbix` reste non versionné dans Git et dépend d'un stockage local ou externe.


---

## 2. Stack technique & Outils

* **Ingestion :** Python (`collecte/`) vers fichiers **Parquet** (`data/bronze/postgres`, `data/bronze/files`).
* **Environnement :** `.venv` piloté via `requirements.txt` (cible Windows/PowerShell).
* **Warehouse local & transformation :** **DuckDB** + **dbt Core** (`chu_dbt/`, `models/sources.yml`, `models/silver/schema.yml`, `models/gold/schema.yml`).
* **Restitution :** **Streamlit** (`restitution/streamlit/app.py` + `pages/`) et exports Parquet (`restitution/export_gold_to_parquet.py`) ; reporting Power BI conservé hors dépôt.

---

## 3. Stratégie d'ingestion & Stockage

Les flux sont isolés en deux familles de sources déclarées dans `chu_dbt/models/sources.yml` :
* **`bronze_postgres`** (`../data/bronze/postgres/{name}.parquet`) : `patient`, `professionnel_de_sante`, `consultation`, `adher`, `mutuelle`, `specialites`, `diagnostic`, `prescription`, `medicaments`, `laboratoire`, `salle`.
* **`bronze_files`** (`../data/bronze/files/{name}.parquet`) : `deces`, `hospitalisations`, `etablissement_sante`.

### Contrôle des rejets & audits locaux
* Les anomalies et rapports de contrôle sont destinés à `data/rejets/` en local (hors Git).
* L'absence de fichier de rejet correspond soit à **0 anomalie bloquante** sur le run courant, soit à l'absence d'export d'audit systématique dans le script d'ingestion.

---

## 4. Modélisation multicouche (Médaillon & Constellation)

* **🥉 Bronze (`sources.yml`)** : déclaration des sources Parquet externes.
* **🥈 Silver (`models/silver/slv_*.sql`)** : nettoyage, typage et référentiels (`slv_patients`, `slv_etablissements`, `slv_professionnels_sante`, `slv_specialites`, `slv_diagnostics`, `slv_mutuelles`, `slv_medicaments`, `slv_laboratoires`, `slv_consultations`, `slv_hospitalisations`, `slv_salles`, `slv_prescriptions`, `slv_adhesions`, `slv_deces`).
* **🥇 Gold (modèle en constellation)** :
  * **Faits (2)** : `fct_evenement`, `fct_satisfaction`.
  * **Dimensions (11)** : `dim_date`, `dim_patient`, `dim_professionnel`, `dim_diagnostic`, `dim_etablissement`, `dim_region`, `dim_tranche_age`, `dim_type_evenement`, `dim_population`, `dim_campagne`, `dim_indicateur`.

---

## 5. Gouvernance, Sécurité & Hygiène Git

* **Pseudonymisation :** hachage déterministe **HMAC-SHA256** à l'ingestion ; la clé reste dans `.env` (jamais commitée).
* **Exclusions (`.gitignore`) :** `.env`, `.venv/`, `data/` (`sources/`, `bronze/`, `rejets/`), `*.duckdb`, `chu_dbt/target/`, `chu_dbt/logs/`, `restitution/powerbi_data/`, `*.pbix`.
* **Limite GitHub (`GH001`) :** `restitution/power_bi/chu_reporting.pbix` (179,46 Mo > 100 Mo) a été purgé de l'historique `main` et conservé hors dépôt (stockage local / release).

---

## 6. Qualité des données & Documentation dbt

* **Tests :** `unique`, `not_null`, `relationships` (avec `severity: warn` sur certaines jointures Silver) et `accepted_values` (`CONSULTATION`, `HOSPITALISATION`, `DECES` sur `fct_evenement`).
* **Catalogue & lignage :** générés via `dbt docs generate` et consultables sur `http://localhost:8080` (`dbt docs serve`).

---

## 7. Installation & Exécution locale

```powershell
# 1. Environnement
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt

# 2. dbt (tests + documentation)
cd C:\projet_emmanuel_kabore\data\chu_project\chu_dbt
dbt run
dbt test
dbt docs generate
dbt docs serve

# 3. Application Streamlit
cd C:\projet_emmanuel_kabore\data\chu_project\restitution\streamlit
streamlit run app.py
```
```
