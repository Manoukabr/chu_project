import plotly.express as px
import streamlit as st
from data_loader import find_col, load_enriched_events, load_table, render_standard_filters, render_top_tabs, t

render_top_tabs()
st.title(f"{t('nav_pros')} (Q6)")

df_evt, cols = load_enriched_events()
if df_evt.empty:
    st.stop()

df_f, _ = render_standard_filters(df_evt, cols)
t_col = cols["evt_type"]
df_c = df_f[df_f[t_col].astype(str).str.upper() == "CONSULTATION"] if t_col else df_f

dim_pro = load_table("dim_professionnel")
if cols["evt_pro_key"] and not dim_pro.empty:
    p_key = find_col(dim_pro, ["professionnel_key"])
    p_spec = find_col(dim_pro, ["specialite", "profession", "professionnel_pseudo"])
    if p_key and p_spec:
        q6 = (
            df_c.groupby(cols["evt_pro_key"], dropna=False).size().reset_index(name="nb_consultations")
            .merge(dim_pro[[p_key, p_spec]].drop_duplicates(), left_on=cols["evt_pro_key"], right_on=p_key, how="left")
            .sort_values("nb_consultations", ascending=False).head(10)
        )
        q6["part_pct"] = q6["nb_consultations"] / max(len(df_c), 1) * 100
        st.plotly_chart(px.bar(q6, x="part_pct", y=p_spec, orientation="h", title="Q6"), width="stretch")
        st.dataframe(q6[[p_spec, "nb_consultations", "part_pct"]], width="stretch")