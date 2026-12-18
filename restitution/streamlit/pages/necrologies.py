import pandas as pd
import plotly.express as px
import streamlit as st
from data_loader import find_col, fmt_int, load_enriched_events, load_table, render_standard_filters, render_top_tabs, t

render_top_tabs()
st.title(f"{t('nav_deaths')} (Q7)")

df_evt, cols = load_enriched_events()
if df_evt.empty:
    st.stop()

df_f, sel_years = render_standard_filters(df_evt, cols)
t_col, reg_key = cols["evt_type"], cols["evt_reg_key"]
df_d = df_f[df_f[t_col].astype(str).str.upper() == "DECES"] if t_col else df_f
st.metric(t("deaths_scope"), fmt_int(len(df_d)))

dim_pop = load_table("dim_population")
dim_region = load_table("dim_region")
pop_col = find_col(dim_pop, ["population"])
pop_reg_key = find_col(dim_pop, ["region_key"])
pop_yr = find_col(dim_pop, ["annee"])

if reg_key and not dim_region.empty and pop_col and pop_reg_key:
    deces_reg = df_d.groupby(reg_key, dropna=False).size().reset_index(name="nb_deces")
    pop_df = dim_pop.copy()
    if pop_yr and len(sel_years) == 1:
        pop_df = pop_df[pop_df[pop_yr] == sel_years[0]]
    pop_reg = pop_df.groupby(pop_reg_key, as_index=False)[pop_col].sum()

    r_key = find_col(dim_region, ["region_key"])
    r_lib = find_col(dim_region, ["libelle_region", "code_region"])
    q7 = (
        dim_region[[r_key, r_lib]].drop_duplicates()
        .merge(deces_reg, left_on=r_key, right_on=reg_key, how="left")
        .merge(pop_reg, left_on=r_key, right_on=pop_reg_key, how="left")
    )
    q7["nb_deces"] = q7["nb_deces"].fillna(0)
    q7["taux_100k"] = q7.apply(
        lambda r: (r["nb_deces"] * 100_000.0 / r[pop_col]) if pd.notna(r[pop_col]) and r[pop_col] > 0 else None,
        axis=1,
    )
    q7 = q7.sort_values("taux_100k", ascending=False, na_position="last")
    st.plotly_chart(px.bar(q7.dropna(subset=["taux_100k"]), x="taux_100k", y=r_lib, orientation="h", title="Q7"), width="stretch")
    st.dataframe(q7[[r_lib, "nb_deces", pop_col, "taux_100k"]], width="stretch")