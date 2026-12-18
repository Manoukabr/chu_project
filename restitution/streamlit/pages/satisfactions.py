import plotly.express as px
import streamlit as st
from data_loader import find_col, fmt_dec, fmt_int, load_enriched_events, load_table, render_standard_filters, render_top_tabs, t

render_top_tabs()
st.title(f"{t('nav_sat')} (Q8)")

df_evt, cols = load_enriched_events()
if not df_evt.empty:
    render_standard_filters(df_evt, cols)

fct_sat = load_table("fct_satisfaction")
dim_region = load_table("dim_region")
if fct_sat.empty:
    st.warning(t("missing_parquet"))
    st.stop()

val_col = find_col(fct_sat, ["valeur", "score"])
rep_col = find_col(fct_sat, ["nb_reponses"])
stat_col = find_col(fct_sat, ["statut_publication"])
sat_reg_key = find_col(fct_sat, ["region_key"])

df_s = fct_sat.copy()
if stat_col:
    stats = sorted(df_s[stat_col].dropna().astype(str).unique().tolist())
    sel_stat = st.multiselect("Statut / Status", stats, default=stats)
    if sel_stat:
        df_s = df_s[df_s[stat_col].astype(str).isin(sel_stat)]

if sat_reg_key and not dim_region.empty and st.session_state.get("flt_regions"):
    r_key = find_col(dim_region, ["region_key"])
    r_lib = find_col(dim_region, ["libelle_region", "code_region"])
    if r_key and r_lib:
        reg_ids = dim_region.loc[dim_region[r_lib].astype(str).isin(st.session_state["flt_regions"]), r_key]
        df_s = df_s[df_s[sat_reg_key].isin(reg_ids)]

c1, c2 = st.columns(2)
c1.metric(t("sat_lines"), fmt_int(len(df_s)))
if val_col and rep_col:
    valid = df_s.dropna(subset=[val_col, rep_col])
    pond = (valid[val_col] * valid[rep_col]).sum() / valid[rep_col].sum() if valid[rep_col].sum() > 0 else None
    c2.metric(t("sat_weighted"), fmt_dec(pond, 2))
elif val_col:
    c2.metric(t("sat_weighted"), fmt_dec(df_s[val_col].mean(), 2))

if sat_reg_key and val_col and not dim_region.empty:
    r_key = find_col(dim_region, ["region_key"])
    r_lib = find_col(dim_region, ["libelle_region", "code_region"])
    q8 = (
        df_s.groupby(sat_reg_key, dropna=False)[val_col].mean().reset_index(name="score_moyen")
        .merge(dim_region[[r_key, r_lib]].drop_duplicates(), left_on=sat_reg_key, right_on=r_key, how="left")
        .dropna(subset=["score_moyen"]).sort_values("score_moyen", ascending=False)
    )
    st.plotly_chart(px.bar(q8, x="score_moyen", y=r_lib, orientation="h", title="Q8"), width="stretch")