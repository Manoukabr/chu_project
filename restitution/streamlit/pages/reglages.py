import streamlit as st
from data_loader import THEMES, init_prefs, render_top_tabs, save_theme_config, t

init_prefs()
render_top_tabs()
st.title(t("settings_title"))

col1, col2 = st.columns(2)

with col1:
    lang_choice = st.radio(
        t("language_label"),
        options=["fr", "en"],
        format_func=lambda x: "Français" if x == "fr" else "English",
        index=0 if st.session_state["lang"] == "fr" else 1,
    )
    if lang_choice != st.session_state["lang"]:
        st.session_state["lang"] = lang_choice
        st.rerun()

with col2:
    theme_names = list(THEMES.keys())
    current_idx = theme_names.index(st.session_state["theme_name"]) if st.session_state["theme_name"] in theme_names else 0
    theme_choice = st.selectbox(t("theme_label"), theme_names, index=current_idx)
    if st.button(t("save_theme"), type="primary"):
        save_theme_config(theme_choice)
        st.success(t("theme_saved"))

st.json(THEMES[theme_choice])