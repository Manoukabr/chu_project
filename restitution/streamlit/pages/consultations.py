import plotly.express as px
import streamlit as st
from data_loader import find_col, fmt_int, load_enriched_events, load_table, render_standard_filters, render_top_tabs, t

render_top_tabs()
st.title(f"{t('nav_consult')} (Q1 & Q2)")

df_evt, cols = load_enriched_events()
if df_evt.empty:
    st.stop()

df_f, _ = render_standard_filters(df_evt, cols)
t_col, p_col = cols["evt_type"], cols["evt_pat_key"]
df_c = df_f[df_f[t_col].astype(str).str.upper() == "CONSULTATION"] if t_col else df_f

c1, c2 = st.columns(2)
c1.metric(t("consultations"), fmt_int(len(df_c)))
c2.metric(t("distinct_patients"), fmt_int(df_c[p_col].nunique()) if p_col else "N/A")

dim_etab = load_table("dim_etablissement")
if cols["evt_etab_key"] and p_col and not dim_etab.empty:
    e_key = find_col(dim_etab, ["etablissement_key"])
    e_nom = find_col(dim_etab, ["nom_etablissement", "etablissement_bk"])
    if e_key and e_nom:
        q1 = (
            df_c.groupby(cols["evt_etab_key"], dropna=False)[p_col]
            .nunique().reset_index(name="patients_distincts")
            .merge(dim_etab[[e_key, e_nom]].drop_duplicates(), left_on=cols["evt_etab_key"], right_on=e_key, how="left")
            .sort_values("patients_distincts", ascending=False).head(10)
        )
        st.plotly_chart(px.bar(q1, x="patients_distincts", y=e_nom, orientation="h", title="Q1"), width="stretch")

dim_diag = load_table("dim_diagnostic")
if cols["evt_diag_key"] and p_col and not dim_diag.empty:
    dg_key = find_col(dim_diag, ["diagnostic_key"])
    dg_lib = find_col(dim_diag, ["libelle_diagnostic", "code_diagnostic"])
    if dg_key and dg_lib:
        q2 = (
            df_c.groupby(cols["evt_diag_key"], dropna=False)[p_col]
            .nunique().reset_index(name="patients_distincts")
            .merge(dim_diag[[dg_key, dg_lib]].drop_duplicates(), left_on=cols["evt_diag_key"], right_on=dg_key, how="left")
            .sort_values("patients_distincts", ascending=False).head(10)
        )
        st.plotly_chart(px.bar(q2, x="patients_distincts", y=dg_lib, orientation="h", title="Q2"), width="stretch")