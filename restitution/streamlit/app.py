import streamlit as st
from data_loader import init_prefs, t

init_prefs()
st.set_page_config(page_title=t("app_title"), page_icon="🏥", layout="wide")

pg = st.navigation([
    st.Page("pages/vue_d_ensemble.py", title=t("nav_overview"), icon="🏠", default=True),
    st.Page("pages/consultations.py", title=t("nav_consult"), icon="🩺"),
    st.Page("pages/hospitalisations.py", title=t("nav_hosp"), icon="🏨"),
    st.Page("pages/professionnels.py", title=t("nav_pros"), icon="👨‍⚕️"),
    st.Page("pages/necrologies.py", title=t("nav_deaths"), icon="📊"),
    st.Page("pages/satisfactions.py", title=t("nav_sat"), icon="⭐"),
    st.Page("pages/reglages.py", title=t("nav_settings"), icon="⚙️"),
])

pg.run()