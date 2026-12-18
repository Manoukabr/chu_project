import plotly.express as px
import streamlit as st
from data_loader import fmt_int, load_enriched_events, render_standard_filters, render_top_tabs, t

render_top_tabs()
st.title(f"{t('nav_overview')} — CHU")

df_evt, cols = load_enriched_events()
if df_evt.empty:
    st.error(t("missing_parquet"))
    st.stop()

df_f, _ = render_standard_filters(df_evt, cols)
t_col, p_col, nb_col, r_col = cols["evt_type"], cols["evt_pat_key"], cols["evt_nb"], cols["region_label"]

nb_evt = int(df_f[nb_col].sum()) if nb_col else len(df_f)
s_type = df_f[t_col].astype(str).str.upper() if t_col else None
nb_cons = int((s_type == "CONSULTATION").sum()) if s_type is not None else 0
nb_hosp = int((s_type == "HOSPITALISATION").sum()) if s_type is not None else 0
nb_deces = int((s_type == "DECES").sum()) if s_type is not None else 0
nb_pat = (
    int(df_f.loc[s_type.isin(["CONSULTATION", "HOSPITALISATION"]), p_col].nunique())
    if (s_type is not None and p_col)
    else (int(df_f[p_col].nunique()) if p_col else 0)
)

c1, c2, c3, c4, c5 = st.columns(5)
c1.metric(t("events"), fmt_int(nb_evt))
c2.metric(t("active_patients"), fmt_int(nb_pat))
c3.metric(t("consultations"), fmt_int(nb_cons))
c4.metric(t("hospitalisations"), fmt_int(nb_hosp))
c5.metric(t("deaths"), fmt_int(nb_deces))

g1, g2 = st.columns(2)
with g1:
    if t_col:
        vc = df_f[t_col].value_counts().reset_index()
        vc.columns = [t("filter_type"), t("events")]
        st.plotly_chart(px.bar(vc, x=t("filter_type"), y=t("events")), width="stretch")
with g2:
    if r_col:
        vr = df_f[r_col].value_counts().head(12).reset_index()
        vr.columns = [t("filter_region"), t("events")]
        st.plotly_chart(px.bar(vr, x=t("events"), y=t("filter_region"), orientation="h"), width="stretch")

st.info(t("quality_note"))