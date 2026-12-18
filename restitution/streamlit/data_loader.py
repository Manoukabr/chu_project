from pathlib import Path
import duckdb
import pandas as pd
import streamlit as st

BASE_DIR = Path(__file__).resolve().parent
DATA_DIR = BASE_DIR.parent / "powerbi_data"
CONFIG_PATH = BASE_DIR / ".streamlit" / "config.toml"

PAGES_META = [
    ("pages/vue_d_ensemble.py", "nav_overview", "🏠"),
    ("pages/consultations.py", "nav_consult", "🩺"),
    ("pages/hospitalisations.py", "nav_hosp", "🏨"),
    ("pages/professionnels.py", "nav_pros", "👨‍⚕️"),
    ("pages/necrologies.py", "nav_deaths", "📊"),
    ("pages/satisfactions.py", "nav_sat", "⭐"),
    ("pages/reglages.py", "nav_settings", "⚙️"),
]

I18N = {
    "fr": {
        "app_title": "CHU Reporting — Restitution Gold",
        "nav_overview": "Vue d'ensemble",
        "nav_consult": "Consultations",
        "nav_hosp": "Hospitalisations",
        "nav_pros": "Professionnels",
        "nav_deaths": "Nécrologies",
        "nav_sat": "Satisfactions",
        "nav_settings": "Réglages",
        "filters_title": "Filtres standards",
        "filter_year": "Année",
        "filter_region": "Région",
        "filter_etab": "Établissement",
        "filter_type": "Type d'événement",
        "reset_filters": "Réinitialiser les filtres",
        "events": "Événements",
        "active_patients": "Patients actifs",
        "consultations": "Consultations",
        "hospitalisations": "Hospitalisations",
        "deaths": "Décès",
        "distinct_patients": "Patients distincts",
        "hosp_rate": "Q3 — Taux global d'hospitalisation",
        "dms": "DMS moyenne (jours)",
        "deaths_scope": "Décès (périmètre filtré)",
        "sat_lines": "Lignes e-Satis",
        "sat_weighted": "Q8 — Score moyen pondéré",
        "quality_note": (
            "Repères qualité : ~54 % des consultations n'ont pas d'établissement rattaché ; "
            "décès centrés sur 2019 (taux brut non standardisé) ; "
            "e-Satis conserve les scores non publiés en NULL."
        ),
        "settings_title": "Réglages — Thème & Langue",
        "language_label": "Langue de l'interface",
        "theme_label": "Palette de thème",
        "save_theme": "Appliquer et enregistrer le thème",
        "theme_saved": "Thème enregistré dans .streamlit/config.toml. Recharge la page si nécessaire.",
        "missing_parquet": "Aucun fichier Parquet trouvé dans powerbi_data.",
    },
    "en": {
        "app_title": "CHU Reporting — Gold Layer",
        "nav_overview": "Overview",
        "nav_consult": "Consultations",
        "nav_hosp": "Hospitalizations",
        "nav_pros": "Professionals",
        "nav_deaths": "Mortality",
        "nav_sat": "Satisfaction",
        "nav_settings": "Settings",
        "filters_title": "Standard Filters",
        "filter_year": "Year",
        "filter_region": "Region",
        "filter_etab": "Facility",
        "filter_type": "Event Type",
        "reset_filters": "Reset filters",
        "events": "Events",
        "active_patients": "Active Patients",
        "consultations": "Consultations",
        "hospitalisations": "Hospitalizations",
        "deaths": "Deaths",
        "distinct_patients": "Distinct Patients",
        "hosp_rate": "Q3 — Overall Hospitalization Rate",
        "dms": "Mean LOS (days)",
        "deaths_scope": "Deaths (filtered scope)",
        "sat_lines": "e-Satis Rows",
        "sat_weighted": "Q8 — Weighted Mean Score",
        "quality_note": (
            "Data quality notes: ~54% of consultations lack a linked facility; "
            "mortality focuses on 2019 (crude, non-standardized rate); "
            "e-Satis keeps unpublished scores as NULL."
        ),
        "settings_title": "Settings — Theme & Language",
        "language_label": "Interface language",
        "theme_label": "Theme preset",
        "save_theme": "Apply & save theme",
        "theme_saved": "Theme written to .streamlit/config.toml. Reload if needed.",
        "missing_parquet": "No Parquet files found in powerbi_data.",
    },
}

THEMES = {
    "CHU Clinique (Clair)": {
        "base": "light",
        "primaryColor": "#0F6CBD",
        "backgroundColor": "#F7F9FC",
        "secondaryBackgroundColor": "#FFFFFF",
        "textColor": "#16202A",
    },
    "Sombre Médical": {
        "base": "dark",
        "primaryColor": "#4EA8DE",
        "backgroundColor": "#0E151C",
        "secondaryBackgroundColor": "#17222D",
        "textColor": "#E6EEF6",
    },
    "Émeraude Santé": {
        "base": "light",
        "primaryColor": "#0E7C66",
        "backgroundColor": "#F4FAF8",
        "secondaryBackgroundColor": "#FFFFFF",
        "textColor": "#122620",
    },
}


def init_prefs() -> None:
    st.session_state.setdefault("lang", "fr")
    st.session_state.setdefault("theme_name", "CHU Clinique (Clair)")


def t(key: str) -> str:
    init_prefs()
    return I18N.get(st.session_state["lang"], I18N["fr"]).get(key, key)


def save_theme_config(theme_name: str) -> None:
    preset = THEMES.get(theme_name, THEMES["CHU Clinique (Clair)"])
    CONFIG_PATH.parent.mkdir(parents=True, exist_ok=True)
    content = (
        "[theme]\n"
        f'base = "{preset["base"]}"\n'
        f'primaryColor = "{preset["primaryColor"]}"\n'
        f'backgroundColor = "{preset["backgroundColor"]}"\n'
        f'secondaryBackgroundColor = "{preset["secondaryBackgroundColor"]}"\n'
        f'textColor = "{preset["textColor"]}"\n'
    )
    CONFIG_PATH.write_text(content, encoding="utf-8")
    st.session_state["theme_name"] = theme_name


@st.cache_data
def load_table(name: str) -> pd.DataFrame:
    path = DATA_DIR / f"{name}.parquet"
    if not path.exists():
        return pd.DataFrame()
    return duckdb.query(f"SELECT * FROM read_parquet('{path.as_posix()}')").to_df()


def find_col(df: pd.DataFrame, candidates: list[str]) -> str | None:
    if df.empty:
        return None
    lower_map = {c.lower(): c for c in df.columns}
    for cand in candidates:
        if cand.lower() in lower_map:
            return lower_map[cand.lower()]
    return None


def fmt_int(val: int | float | None) -> str:
    if val is None or pd.isna(val):
        return "N/A"
    return f"{int(round(float(val))):,}".replace(",", " ")


def fmt_dec(val: float | None, decimals: int = 2) -> str:
    if val is None or pd.isna(val):
        return "N/A"
    sep = "," if st.session_state.get("lang", "fr") == "fr" else "."
    return f"{float(val):,.{decimals}f}".replace(",", " ").replace(".", sep)


def render_top_tabs() -> None:
    init_prefs()
    cols = st.columns(len(PAGES_META))
    for col, (path, label_key, icon) in zip(cols, PAGES_META):
        with col:
            st.page_link(path, label=f"{icon} {t(label_key)}", use_container_width=True)
    st.divider()


@st.cache_data
def load_enriched_events() -> tuple[pd.DataFrame, dict]:
    fct_evt = load_table("fct_evenement")
    dim_type = load_table("dim_type_evenement")
    dim_region = load_table("dim_region")
    dim_etab = load_table("dim_etablissement")
    dim_date = load_table("dim_date")

    if fct_evt.empty:
        return pd.DataFrame(), {}

    cols = {
        "evt_type": find_col(fct_evt, ["code_type_evenement", "type_evenement", "TableParquet.code_type_evenement"]),
        "evt_date_key": find_col(fct_evt, ["date_key"]),
        "evt_reg_key": find_col(fct_evt, ["region_key"]),
        "evt_etab_key": find_col(fct_evt, ["etablissement_key"]),
        "evt_diag_key": find_col(fct_evt, ["diagnostic_key"]),
        "evt_pro_key": find_col(fct_evt, ["professionnel_key"]),
        "evt_pat_key": find_col(fct_evt, ["patient_key"]),
        "evt_age_key": find_col(fct_evt, ["tranche_age_key"]),
        "evt_duree_j": find_col(fct_evt, ["duree_jours"]),
        "evt_nb": find_col(fct_evt, ["nb_evenements"]),
        "region_label": None,
        "etab_label": None,
        "annee": None,
    }
    df = fct_evt.copy()

    if cols["evt_type"] is None and not dim_type.empty:
        t_key = find_col(dim_type, ["type_evenement_key"])
        t_code = find_col(dim_type, ["code_type_evenement", "libelle_type_evenement"])
        f_t_key = find_col(df, ["type_evenement_key"])
        if t_key and t_code and f_t_key:
            df = df.merge(dim_type[[t_key, t_code]].drop_duplicates(), left_on=f_t_key, right_on=t_key, how="left")
            cols["evt_type"] = t_code

    if not dim_region.empty and cols["evt_reg_key"]:
        r_key = find_col(dim_region, ["region_key"])
        r_lib = find_col(dim_region, ["libelle_region", "code_region"])
        if r_key and r_lib:
            df = df.merge(dim_region[[r_key, r_lib]].drop_duplicates(), left_on=cols["evt_reg_key"], right_on=r_key, how="left")
            cols["region_label"] = r_lib

    if not dim_etab.empty and cols["evt_etab_key"]:
        e_key = find_col(dim_etab, ["etablissement_key"])
        e_nom = find_col(dim_etab, ["nom_etablissement", "etablissement_bk"])
        if e_key and e_nom:
            df = df.merge(dim_etab[[e_key, e_nom]].drop_duplicates(), left_on=cols["evt_etab_key"], right_on=e_key, how="left")
            cols["etab_label"] = e_nom

    if not dim_date.empty and cols["evt_date_key"]:
        d_key = find_col(dim_date, ["date_key"])
        d_yr = find_col(dim_date, ["annee"])
        if d_key and d_yr:
            df = df.merge(dim_date[[d_key, d_yr]].drop_duplicates(), left_on=cols["evt_date_key"], right_on=d_key, how="left")
            cols["annee"] = d_yr

    return df, cols


def render_standard_filters(df: pd.DataFrame, cols: dict) -> tuple[pd.DataFrame, list]:
    st.session_state.setdefault("flt_years", [])
    st.session_state.setdefault("flt_regions", [])
    st.session_state.setdefault("flt_etabs", [])
    st.session_state.setdefault("flt_types", [])

    with st.sidebar:
        st.header(t("filters_title"))
        if st.button(t("reset_filters"), use_container_width=True):
            st.session_state["flt_years"] = []
            st.session_state["flt_regions"] = []
            st.session_state["flt_etabs"] = []
            st.session_state["flt_types"] = []
            st.rerun()

        if cols.get("annee"):
            years = sorted(df[cols["annee"]].dropna().unique().tolist(), reverse=True)
            st.multiselect(t("filter_year"), years, key="flt_years")

        if cols.get("region_label"):
            regions = sorted(df[cols["region_label"]].dropna().astype(str).unique().tolist())
            st.multiselect(t("filter_region"), regions, key="flt_regions")

        if cols.get("etab_label"):
            etabs = sorted(df[cols["etab_label"]].dropna().astype(str).unique().tolist())
            st.multiselect(t("filter_etab"), etabs[:500], key="flt_etabs")

        if cols.get("evt_type"):
            types = sorted(df[cols["evt_type"]].dropna().astype(str).unique().tolist())
            st.multiselect(t("filter_type"), types, key="flt_types")

    df_f = df.copy()
    if cols.get("annee") and st.session_state["flt_years"]:
        df_f = df_f[df_f[cols["annee"]].isin(st.session_state["flt_years"])]
    if cols.get("region_label") and st.session_state["flt_regions"]:
        df_f = df_f[df_f[cols["region_label"]].astype(str).isin(st.session_state["flt_regions"])]
    if cols.get("etab_label") and st.session_state["flt_etabs"]:
        df_f = df_f[df_f[cols["etab_label"]].astype(str).isin(st.session_state["flt_etabs"])]
    if cols.get("evt_type") and st.session_state["flt_types"]:
        df_f = df_f[df_f[cols["evt_type"]].astype(str).isin(st.session_state["flt_types"])]

    return df_f, st.session_state["flt_years"]