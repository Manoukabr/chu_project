# CHU Healthcare — Pipeline Data Local (DuckDB / dbt / Streamlit)

Pipeline ELT local pour l'analyse de l'activité hospitalière (consultations, hospitalisations, décès, professionnels de santé et satisfaction **e-Satis**), structuré autour d'une architecture **Médaillon (Bronze / Silver / Gold)**, d'un **modèle en constellation** (**2 faits, 11 dimensions**) et d'une **pseudonymisation déterministe HMAC-SHA256**.

## 📌 Aperçu de l'architecture

Le projet remplace un socle lourd par une exécution locale reproductible :
* **Ingestion (`collecte/`)** : extraction des sources PostgreSQL et fichiers plats vers Parquet (`data/bronze/`), avec pseudonymisation HMAC-SHA256 et suivi local des audits/rejets (`data/rejets/`).
* **Transformation (`chu_dbt/`)** : orchestration **dbt + DuckDB** en couches Bronze, Silver et Gold avec clés sentinelles (`0` = inconnu, `-1` = non applicable).
* **Restitution (`restitution/streamlit/`)** : application multi-pages Streamlit (avec repli de simulation si les marts sont absents) et bascule de thème.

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
