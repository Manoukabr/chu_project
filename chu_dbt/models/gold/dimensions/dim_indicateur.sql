with indicateurs_source as (
    -- Indicateurs 48h MCO (2017, 2019, 2020)
    select
        'SCORE_ALL_REA_AJUST'::varchar as indicateur_bk,
        'SCORE_ALL_REA_AJUST'::varchar as code_indicateur,
        'Score global ajusté (48h MCO)'::varchar as libelle_indicateur,
        'SCORE_AJUSTE'::varchar as nature_mesure,
        'POINTS'::varchar as unite,
        0.00::decimal(8, 2) as borne_min,
        100.00::decimal(8, 2) as borne_max,
        'MOYENNE_PONDEREE'::varchar as regle_agregation

    union all

    select
        'SCORE_ACCUEIL_REA_AJUST'::varchar as indicateur_bk,
        'SCORE_ACCUEIL_REA_AJUST'::varchar as code_indicateur,
        'Score accueil ajusté (48h MCO)'::varchar as libelle_indicateur,
        'SCORE_AJUSTE'::varchar as nature_mesure,
        'POINTS'::varchar as unite,
        0.00::decimal(8, 2) as borne_min,
        100.00::decimal(8, 2) as borne_max,
        'MOYENNE_PONDEREE'::varchar as regle_agregation

    union all

    select
        'SCORE_PECINF_REA_AJUST'::varchar as indicateur_bk,
        'SCORE_PECINF_REA_AJUST'::varchar as code_indicateur,
        'Score prise en charge infirmière ajusté (48h MCO)'::varchar as libelle_indicateur,
        'SCORE_AJUSTE'::varchar as nature_mesure,
        'POINTS'::varchar as unite,
        0.00::decimal(8, 2) as borne_min,
        100.00::decimal(8, 2) as borne_max,
        'MOYENNE_PONDEREE'::varchar as regle_agregation

    union all

    select
        'SCORE_PECMED_REA_AJUST'::varchar as indicateur_bk,
        'SCORE_PECMED_REA_AJUST'::varchar as code_indicateur,
        'Score prise en charge médicale ajusté (48h MCO)'::varchar as libelle_indicateur,
        'SCORE_AJUSTE'::varchar as nature_mesure,
        'POINTS'::varchar as unite,
        0.00::decimal(8, 2) as borne_min,
        100.00::decimal(8, 2) as borne_max,
        'MOYENNE_PONDEREE'::varchar as regle_agregation

    union all

    select
        'SCORE_CHAMBRE_REA_AJUST'::varchar as indicateur_bk,
        'SCORE_CHAMBRE_REA_AJUST'::varchar as code_indicateur,
        'Score chambre ajusté (48h MCO)'::varchar as libelle_indicateur,
        'SCORE_AJUSTE'::varchar as nature_mesure,
        'POINTS'::varchar as unite,
        0.00::decimal(8, 2) as borne_min,
        100.00::decimal(8, 2) as borne_max,
        'MOYENNE_PONDEREE'::varchar as regle_agregation

    union all

    select
        'SCORE_REPAS_REA_AJUST'::varchar as indicateur_bk,
        'SCORE_REPAS_REA_AJUST'::varchar as code_indicateur,
        'Score repas ajusté (48h MCO)'::varchar as libelle_indicateur,
        'SCORE_AJUSTE'::varchar as nature_mesure,
        'POINTS'::varchar as unite,
        0.00::decimal(8, 2) as borne_min,
        100.00::decimal(8, 2) as borne_max,
        'MOYENNE_PONDEREE'::varchar as regle_agregation

    union all

    select
        'SCORE_SORTIE_REA_AJUST'::varchar as indicateur_bk,
        'SCORE_SORTIE_REA_AJUST'::varchar as code_indicateur,
        'Score sortie ajusté (48h MCO)'::varchar as libelle_indicateur,
        'SCORE_AJUSTE'::varchar as nature_mesure,
        'POINTS'::varchar as unite,
        0.00::decimal(8, 2) as borne_min,
        100.00::decimal(8, 2) as borne_max,
        'MOYENNE_PONDEREE'::varchar as regle_agregation

    -- Indicateurs Chirurgie Ambulatoire MCO (2019, 2020)
    union all

    select
        'SCORE_ALL_AJUST'::varchar as indicateur_bk,
        'SCORE_ALL_AJUST'::varchar as code_indicateur,
        'Score global ajusté (Chirurgie ambulatoire MCO)'::varchar as libelle_indicateur,
        'SCORE_AJUSTE'::varchar as nature_mesure,
        'POINTS'::varchar as unite,
        0.00::decimal(8, 2) as borne_min,
        100.00::decimal(8, 2) as borne_max,
        'MOYENNE_PONDEREE'::varchar as regle_agregation

    union all

    select
        'SCORE_AVH_AJUST'::varchar as indicateur_bk,
        'SCORE_AVH_AJUST'::varchar as code_indicateur,
        'Score avant hospitalisation ajusté (Chirurgie ambulatoire MCO)'::varchar as libelle_indicateur,
        'SCORE_AJUSTE'::varchar as nature_mesure,
        'POINTS'::varchar as unite,
        0.00::decimal(8, 2) as borne_min,
        100.00::decimal(8, 2) as borne_max,
        'MOYENNE_PONDEREE'::varchar as regle_agregation

    union all

    select
        'SCORE_ACC_AJUST'::varchar as indicateur_bk,
        'SCORE_ACC_AJUST'::varchar as code_indicateur,
        'Score accueil ajusté (Chirurgie ambulatoire MCO)'::varchar as libelle_indicateur,
        'SCORE_AJUSTE'::varchar as nature_mesure,
        'POINTS'::varchar as unite,
        0.00::decimal(8, 2) as borne_min,
        100.00::decimal(8, 2) as borne_max,
        'MOYENNE_PONDEREE'::varchar as regle_agregation

    union all

    select
        'SCORE_PEC_AJUST'::varchar as indicateur_bk,
        'SCORE_PEC_AJUST'::varchar as code_indicateur,
        'Score prise en charge ajusté (Chirurgie ambulatoire MCO)'::varchar as libelle_indicateur,
        'SCORE_AJUSTE'::varchar as nature_mesure,
        'POINTS'::varchar as unite,
        0.00::decimal(8, 2) as borne_min,
        100.00::decimal(8, 2) as borne_max,
        'MOYENNE_PONDEREE'::varchar as regle_agregation

    union all

    select
        'SCORE_CER_AJUST'::varchar as indicateur_bk,
        'SCORE_CER_AJUST'::varchar as code_indicateur,
        'Score organisation / documents ajusté (Chirurgie ambulatoire MCO)'::varchar as libelle_indicateur,
        'SCORE_AJUSTE'::varchar as nature_mesure,
        'POINTS'::varchar as unite,
        0.00::decimal(8, 2) as borne_min,
        100.00::decimal(8, 2) as borne_max,
        'MOYENNE_PONDEREE'::varchar as regle_agregation

    union all

    select
        'SCORE_OVS_AJUST'::varchar as indicateur_bk,
        'SCORE_OVS_AJUST'::varchar as code_indicateur,
        'Score sortie / suivi ajusté (Chirurgie ambulatoire MCO)'::varchar as libelle_indicateur,
        'SCORE_AJUSTE'::varchar as nature_mesure,
        'POINTS'::varchar as unite,
        0.00::decimal(8, 2) as borne_min,
        100.00::decimal(8, 2) as borne_max,
        'MOYENNE_PONDEREE'::varchar as regle_agregation

    -- Indicateurs de recommandation e-Satis (2019 et 2020)
    union all

    select
        'TAUX_RECO_BRUT'::varchar as indicateur_bk,
        'TAUX_RECO_BRUT'::varchar as code_indicateur,
        'Taux de recommandation brut'::varchar as libelle_indicateur,
        'TAUX_BRUT'::varchar as nature_mesure,
        'POURCENTAGE'::varchar as unite,
        0.00::decimal(8, 2) as borne_min,
        100.00::decimal(8, 2) as borne_max,
        'MOYENNE_PONDEREE'::varchar as regle_agregation

    union all

    select
        'NB_RECO_BRUT'::varchar as indicateur_bk,
        'NB_RECO_BRUT'::varchar as code_indicateur,
        'Nombre de réponses de recommandation brut'::varchar as libelle_indicateur,
        'VOLUME_BRUT'::varchar as nature_mesure,
        'REPONSES'::varchar as unite,
        0.00::decimal(8, 2) as borne_min,
        null::decimal(8, 2) as borne_max,
        'SOMME'::varchar as regle_agregation
),

indicateurs_nettoyes as (
    select
        trim(cast(indicateur_bk as varchar)) as indicateur_bk,
        coalesce(nullif(trim(cast(code_indicateur as varchar)), ''), 'INCONNU') as code_indicateur,
        coalesce(nullif(trim(cast(libelle_indicateur as varchar)), ''), 'INCONNU') as libelle_indicateur,
        coalesce(nullif(trim(cast(nature_mesure as varchar)), ''), 'INCONNU') as nature_mesure,
        coalesce(nullif(trim(cast(unite as varchar)), ''), 'INCONNU') as unite,
        cast(borne_min as decimal(8, 2)) as borne_min,
        cast(borne_max as decimal(8, 2)) as borne_max,
        coalesce(nullif(trim(cast(regle_agregation as varchar)), ''), 'NON_AGREGEABLE') as regle_agregation
    from indicateurs_source
    where indicateur_bk is not null
      and trim(cast(indicateur_bk as varchar)) <> ''
),

indicateurs_dedupliques as (
    select distinct
        indicateur_bk,
        code_indicateur,
        libelle_indicateur,
        nature_mesure,
        unite,
        borne_min,
        borne_max,
        regle_agregation
    from indicateurs_nettoyes
),

indicateurs_enrichis as (
    select
        dense_rank() over (order by indicateur_bk) as indicateur_key,
        indicateur_bk,
        code_indicateur,
        libelle_indicateur,
        nature_mesure,
        unite,
        borne_min,
        borne_max,
        regle_agregation
    from indicateurs_dedupliques
),

lignes_reservees as (
    select
        0 as indicateur_key,
        'INCONNU' as indicateur_bk,
        'INCONNU' as code_indicateur,
        'Indicateur inconnu' as libelle_indicateur,
        'INCONNU' as nature_mesure,
        'INCONNU' as unite,
        null::decimal(8, 2) as borne_min,
        null::decimal(8, 2) as borne_max,
        'NON_AGREGEABLE' as regle_agregation
    union all
    select
        -1 as indicateur_key,
        'NON_APPLICABLE' as indicateur_bk,
        'NON_APPLICABLE' as code_indicateur,
        'Non applicable' as libelle_indicateur,
        'NON_APPLICABLE' as nature_mesure,
        'NON_APPLICABLE' as unite,
        null::decimal(8, 2) as borne_min,
        null::decimal(8, 2) as borne_max,
        'NON_AGREGEABLE' as regle_agregation
)

select * from indicateurs_enrichis
union all
select * from lignes_reservees