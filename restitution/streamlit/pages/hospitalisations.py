import plotly.express as px
import streamlit as st
from data_loader import find_col, fmt_dec, fmt_int, load_enriched_events, load_table, render_standard_filters, render_top_tabs, t

render_top_tabs()
st.title(f"{t('nav_hosp')} (Q3, Q4, Q5)")

df_evt, cols = load_enriched_events()
if df_evt.empty:
    st.stop()

df_f, _ = render_standard_filters(df_evt, cols)
t_col, p_col, d_col = cols["evt_type"], cols["evt_pat_key"], cols["evt_duree_j"]
s_type = df_f[t_col].astype(str).str.upper() if t_col else None
df_h = df_f[s_type == "HOSPITALISATION"] if s_type is not None else df_f

nb_actifs = int(df_f.loc[s_type.isin(["CONSULTATION", "HOSPITALISATION"]), p_col].nunique()) if (s_type is not None and p_col) else 0
nb_hosp_pat = int(df_h[p_col].nunique()) if p_col else 0
taux_hosp = (nb_hosp_pat / nb_actifs * 100) if nb_actifs > 0 else None
dms = float(df_h[d_col].mean()) if d_col else None

c1, c2, c3 = st.columns(3)
c1.metric(t("hospitalisations"), fmt_int(len(df_h)))
c2.metric(t("hosp_rate"), f"{fmt_dec(taux_hosp, 2)} %")
c3.metric(t("dms"), fmt_dec(dms, 1))

dim_diag = load_table("dim_diagnostic")
if cols["evt_diag_key"] and p_col and not dim_diag.empty:
    dg_key = find_col(dim_diag, ["diagnostic_key"])
    dg_lib = find_col(dim_diag, ["libelle_diagnostic", "code_diagnostic"])
    if dg_key and dg_lib:
        q4 = (
            df_h.groupby(cols["evt_diag_key"], dropna=False)[p_col]
            .nunique().reset_index(name="patients_hosp")
            .merge(dim_diag[[dg_key, dg_lib]].drop_duplicates(), left_on=cols["evt_diag_key"], right_on=dg_key, how="left")
            .sort_values("patients_hosp", ascending=False).head(10)
        )
        st.plotly_chart(px.bar(q4, x="patients_hosp", y=dg_lib, orientation="h", title="Q4"), width="stretch")

dim_age = load_table("dim_tranche_age")
if cols["evt_age_key"] and p_col and not dim_age.empty:
    a_key = find_col(dim_age, ["tranche_age_key"])
    a_lib = find_col(dim_age, ["libelle_tranche_age"])
    if a_key and a_lib:
        q5 = (
            df_h.groupby(cols["evt_age_key"], dropna=False)[p_col]
            .nunique().reset_index(name="patients_hosp")
            .merge(dim_age[[a_key, a_lib]].drop_duplicates(), left_on=cols["evt_age_key"], right_on=a_key, how="left")
            .sort_values("patients_hosp", ascending=False)
        )
        st.plotly_chart(px.bar(q5, x=a_lib, y="patients_hosp", title="Q5"), width="stretch")