{{ config(materialized='table') }}

with etablissements_ref as (
    select
        finess_juridique,
        any_value(organisation_id) as organisation_id
    from {{ ref('dim_etablissement') }}
    where finess_juridique is not null
      and trim(finess_juridique) <> ''
    group by finess_juridique
),

raw_2017_48h as (
    select *
    from read_csv(
        '../data/sources/Satisfaction/ESATIS48H_MCO_recueil2017_donnees.csv',
        delim=';',
        encoding='CP1252',
        all_varchar=true
    )
),

raw_2019_48h as (
    select *
    from read_csv(
        '../data/sources/Satisfaction/2019/resultats-esatis48h-mco-open-data-2019.csv',
        delim=';',
        encoding='CP1252',
        all_varchar=true
    )
),

raw_2019_ca as (
    select *
    from read_csv(
        '../data/sources/Satisfaction/2019/resultats-esatisca-mco-open-data-2019.csv',
        delim=';',
        encoding='CP1252',
        all_varchar=true
    )
),

raw_2020_48h as (
    select *
    from read_xlsx(
        '../data/sources/Satisfaction/2020/resultats-esatis48h-mco-open-data-2020.xlsx',
        all_varchar=true
    )
),

raw_2020_ca as (
    select *
    from read_xlsx(
        '../data/sources/Satisfaction/2020/resultats-esatisca-mco-open-data-2020.xlsx',
        all_varchar=true
    )
),

sources_brutes as (
    -- 2017 48h MCO (7 scores ajustés)
    select 2017::smallint as annee_donnees, 'ESATIS_48H_MCO_2017'::varchar as campagne_bk, 'SCORE_ALL_REA_AJUST'::varchar as indicateur_bk,
           trim(cast(finess as varchar)) as finess_jur, trim(cast(finess_geo as varchar)) as finess_geo_code, trim(cast(region as varchar)) as region_libelle,
           try_cast(replace(trim(cast(score_all_rea_ajust as varchar)), ',', '.') as decimal(8, 2)) as valeur_brute,
           try_cast(trim(cast(nb_rep_score_all_rea_ajust as varchar)) as integer) as nb_reponses_brut,
           nullif(trim(cast(participation as varchar)), '') as participation, nullif(trim(cast(Depot as varchar)), '') as depot, nullif(trim(cast(classement as varchar)), '') as classement
    from raw_2017_48h
    union all
    select 2017::smallint, 'ESATIS_48H_MCO_2017'::varchar, 'SCORE_ACCUEIL_REA_AJUST'::varchar,
           trim(cast(finess as varchar)), trim(cast(finess_geo as varchar)), trim(cast(region as varchar)),
           try_cast(replace(trim(cast(score_accueil_rea_ajust as varchar)), ',', '.') as decimal(8, 2)),
           try_cast(trim(cast(nb_rep_score_accueil_rea_ajust as varchar)) as integer),
           nullif(trim(cast(participation as varchar)), ''), nullif(trim(cast(Depot as varchar)), ''), nullif(trim(cast(classement as varchar)), '')
    from raw_2017_48h
    union all
    select 2017::smallint, 'ESATIS_48H_MCO_2017'::varchar, 'SCORE_PECINF_REA_AJUST'::varchar,
           trim(cast(finess as varchar)), trim(cast(finess_geo as varchar)), trim(cast(region as varchar)),
           try_cast(replace(trim(cast(score_PECinf_rea_ajust as varchar)), ',', '.') as decimal(8, 2)),
           try_cast(trim(cast(nb_rep_score_PECinf_rea_ajust as varchar)) as integer),
           nullif(trim(cast(participation as varchar)), ''), nullif(trim(cast(Depot as varchar)), ''), nullif(trim(cast(classement as varchar)), '')
    from raw_2017_48h
    union all
    select 2017::smallint, 'ESATIS_48H_MCO_2017'::varchar, 'SCORE_PECMED_REA_AJUST'::varchar,
           trim(cast(finess as varchar)), trim(cast(finess_geo as varchar)), trim(cast(region as varchar)),
           try_cast(replace(trim(cast(score_PECmed_rea_ajust as varchar)), ',', '.') as decimal(8, 2)),
           try_cast(trim(cast(nb_rep_score_PECmed_rea_ajust as varchar)) as integer),
           nullif(trim(cast(participation as varchar)), ''), nullif(trim(cast(Depot as varchar)), ''), nullif(trim(cast(classement as varchar)), '')
    from raw_2017_48h
    union all
    select 2017::smallint, 'ESATIS_48H_MCO_2017'::varchar, 'SCORE_CHAMBRE_REA_AJUST'::varchar,
           trim(cast(finess as varchar)), trim(cast(finess_geo as varchar)), trim(cast(region as varchar)),
           try_cast(replace(trim(cast(score_chambre_rea_ajust as varchar)), ',', '.') as decimal(8, 2)),
           try_cast(trim(cast(nb_rep_score_chambre_rea_ajust as varchar)) as integer),
           nullif(trim(cast(participation as varchar)), ''), nullif(trim(cast(Depot as varchar)), ''), nullif(trim(cast(classement as varchar)), '')
    from raw_2017_48h
    union all
    select 2017::smallint, 'ESATIS_48H_MCO_2017'::varchar, 'SCORE_REPAS_REA_AJUST'::varchar,
           trim(cast(finess as varchar)), trim(cast(finess_geo as varchar)), trim(cast(region as varchar)),
           try_cast(replace(trim(cast(score_repas_rea_ajust as varchar)), ',', '.') as decimal(8, 2)),
           try_cast(trim(cast(nb_rep_score_repas_rea_ajust as varchar)) as integer),
           nullif(trim(cast(participation as varchar)), ''), nullif(trim(cast(Depot as varchar)), ''), nullif(trim(cast(classement as varchar)), '')
    from raw_2017_48h
    union all
    select 2017::smallint, 'ESATIS_48H_MCO_2017'::varchar, 'SCORE_SORTIE_REA_AJUST'::varchar,
           trim(cast(finess as varchar)), trim(cast(finess_geo as varchar)), trim(cast(region as varchar)),
           try_cast(replace(trim(cast(score_sortie_rea_ajust as varchar)), ',', '.') as decimal(8, 2)),
           try_cast(trim(cast(nb_rep_score_sortie_rea_ajust as varchar)) as integer),
           nullif(trim(cast(participation as varchar)), ''), nullif(trim(cast(Depot as varchar)), ''), nullif(trim(cast(classement as varchar)), '')
    from raw_2017_48h

    -- 2019 48h MCO (7 scores ajustés)
    union all
    select 2019::smallint, 'ESATIS_48H_MCO_2019'::varchar, 'SCORE_ALL_REA_AJUST'::varchar,
           trim(cast(finess as varchar)), trim(cast(finess_geo as varchar)), trim(cast(region as varchar)),
           try_cast(replace(trim(cast(score_all_rea_ajust as varchar)), ',', '.') as decimal(8, 2)),
           try_cast(trim(cast(nb_rep_score_all_rea_ajust as varchar)) as integer),
           nullif(trim(cast(participation as varchar)), ''), nullif(trim(cast(Depot as varchar)), ''), nullif(trim(cast(classement as varchar)), '')
    from raw_2019_48h
    union all
    select 2019::smallint, 'ESATIS_48H_MCO_2019'::varchar, 'SCORE_ACCUEIL_REA_AJUST'::varchar,
           trim(cast(finess as varchar)), trim(cast(finess_geo as varchar)), trim(cast(region as varchar)),
           try_cast(replace(trim(cast(score_accueil_rea_ajust as varchar)), ',', '.') as decimal(8, 2)),
           try_cast(trim(cast(nb_rep_score_accueil_rea_ajust as varchar)) as integer),
           nullif(trim(cast(participation as varchar)), ''), nullif(trim(cast(Depot as varchar)), ''), nullif(trim(cast(classement as varchar)), '')
    from raw_2019_48h
    union all
    select 2019::smallint, 'ESATIS_48H_MCO_2019'::varchar, 'SCORE_PECINF_REA_AJUST'::varchar,
           trim(cast(finess as varchar)), trim(cast(finess_geo as varchar)), trim(cast(region as varchar)),
           try_cast(replace(trim(cast(score_PECinf_rea_ajust as varchar)), ',', '.') as decimal(8, 2)),
           try_cast(trim(cast(nb_rep_score_PECinf_rea_ajust as varchar)) as integer),
           nullif(trim(cast(participation as varchar)), ''), nullif(trim(cast(Depot as varchar)), ''), nullif(trim(cast(classement as varchar)), '')
    from raw_2019_48h
    union all
    select 2019::smallint, 'ESATIS_48H_MCO_2019'::varchar, 'SCORE_PECMED_REA_AJUST'::varchar,
           trim(cast(finess as varchar)), trim(cast(finess_geo as varchar)), trim(cast(region as varchar)),
           try_cast(replace(trim(cast(score_PECmed_rea_ajust as varchar)), ',', '.') as decimal(8, 2)),
           try_cast(trim(cast(nb_rep_score_PECmed_rea_ajust as varchar)) as integer),
           nullif(trim(cast(participation as varchar)), ''), nullif(trim(cast(Depot as varchar)), ''), nullif(trim(cast(classement as varchar)), '')
    from raw_2019_48h
    union all
    select 2019::smallint, 'ESATIS_48H_MCO_2019'::varchar, 'SCORE_CHAMBRE_REA_AJUST'::varchar,
           trim(cast(finess as varchar)), trim(cast(finess_geo as varchar)), trim(cast(region as varchar)),
           try_cast(replace(trim(cast(score_chambre_rea_ajust as varchar)), ',', '.') as decimal(8, 2)),
           try_cast(trim(cast(nb_rep_score_chambre_rea_ajust as varchar)) as integer),
           nullif(trim(cast(participation as varchar)), ''), nullif(trim(cast(Depot as varchar)), ''), nullif(trim(cast(classement as varchar)), '')
    from raw_2019_48h
    union all
    select 2019::smallint, 'ESATIS_48H_MCO_2019'::varchar, 'SCORE_REPAS_REA_AJUST'::varchar,
           trim(cast(finess as varchar)), trim(cast(finess_geo as varchar)), trim(cast(region as varchar)),
           try_cast(replace(trim(cast(score_repas_rea_ajust as varchar)), ',', '.') as decimal(8, 2)),
           try_cast(trim(cast(nb_rep_score_repas_rea_ajust as varchar)) as integer),
           nullif(trim(cast(participation as varchar)), ''), nullif(trim(cast(Depot as varchar)), ''), nullif(trim(cast(classement as varchar)), '')
    from raw_2019_48h
    union all
    select 2019::smallint, 'ESATIS_48H_MCO_2019'::varchar, 'SCORE_SORTIE_REA_AJUST'::varchar,
           trim(cast(finess as varchar)), trim(cast(finess_geo as varchar)), trim(cast(region as varchar)),
           try_cast(replace(trim(cast(score_sortie_rea_ajust as varchar)), ',', '.') as decimal(8, 2)),
           try_cast(trim(cast(nb_rep_score_sortie_rea_ajust as varchar)) as integer),
           nullif(trim(cast(participation as varchar)), ''), nullif(trim(cast(Depot as varchar)), ''), nullif(trim(cast(classement as varchar)), '')
    from raw_2019_48h

    -- 2019 CA MCO (6 scores ajustés)
    union all
    select 2019::smallint, 'ESATIS_CA_MCO_2019'::varchar, 'SCORE_ALL_AJUST'::varchar,
           trim(cast(finess as varchar)), trim(cast(finess_geo as varchar)), trim(cast(region as varchar)),
           try_cast(replace(trim(cast(score_all_ajust as varchar)), ',', '.') as decimal(8, 2)),
           try_cast(trim(cast(nb_rep_score_all_ajust as varchar)) as integer),
           nullif(trim(cast(participation as varchar)), ''), nullif(trim(cast(Depot as varchar)), ''), nullif(trim(cast(classement as varchar)), '')
    from raw_2019_ca
    union all
    select 2019::smallint, 'ESATIS_CA_MCO_2019'::varchar, 'SCORE_AVH_AJUST'::varchar,
           trim(cast(finess as varchar)), trim(cast(finess_geo as varchar)), trim(cast(region as varchar)),
           try_cast(replace(trim(cast(score_AVH_ajust as varchar)), ',', '.') as decimal(8, 2)),
           try_cast(trim(cast(nb_rep_score_AVH_ajust as varchar)) as integer),
           nullif(trim(cast(participation as varchar)), ''), nullif(trim(cast(Depot as varchar)), ''), nullif(trim(cast(classement as varchar)), '')
    from raw_2019_ca
    union all
    select 2019::smallint, 'ESATIS_CA_MCO_2019'::varchar, 'SCORE_ACC_AJUST'::varchar,
           trim(cast(finess as varchar)), trim(cast(finess_geo as varchar)), trim(cast(region as varchar)),
           try_cast(replace(trim(cast(score_ACC_ajust as varchar)), ',', '.') as decimal(8, 2)),
           try_cast(trim(cast(nb_rep_score_ACC_ajust as varchar)) as integer),
           nullif(trim(cast(participation as varchar)), ''), nullif(trim(cast(Depot as varchar)), ''), nullif(trim(cast(classement as varchar)), '')
    from raw_2019_ca
    union all
    select 2019::smallint, 'ESATIS_CA_MCO_2019'::varchar, 'SCORE_PEC_AJUST'::varchar,
           trim(cast(finess as varchar)), trim(cast(finess_geo as varchar)), trim(cast(region as varchar)),
           try_cast(replace(trim(cast(score_PEC_ajust as varchar)), ',', '.') as decimal(8, 2)),
           try_cast(trim(cast(nb_rep_score_PEC_ajust as varchar)) as integer),
           nullif(trim(cast(participation as varchar)), ''), nullif(trim(cast(Depot as varchar)), ''), nullif(trim(cast(classement as varchar)), '')
    from raw_2019_ca
    union all
    select 2019::smallint, 'ESATIS_CA_MCO_2019'::varchar, 'SCORE_CER_AJUST'::varchar,
           trim(cast(finess as varchar)), trim(cast(finess_geo as varchar)), trim(cast(region as varchar)),
           try_cast(replace(trim(cast(score_CER_ajust as varchar)), ',', '.') as decimal(8, 2)),
           try_cast(trim(cast(nb_rep_score_CER_ajust as varchar)) as integer),
           nullif(trim(cast(participation as varchar)), ''), nullif(trim(cast(Depot as varchar)), ''), nullif(trim(cast(classement as varchar)), '')
    from raw_2019_ca
    union all
    select 2019::smallint, 'ESATIS_CA_MCO_2019'::varchar, 'SCORE_OVS_AJUST'::varchar,
           trim(cast(finess as varchar)), trim(cast(finess_geo as varchar)), trim(cast(region as varchar)),
           try_cast(replace(trim(cast(score_OVS_ajust as varchar)), ',', '.') as decimal(8, 2)),
           try_cast(trim(cast(nb_rep_score_OVS_ajust as varchar)) as integer),
           nullif(trim(cast(participation as varchar)), ''), nullif(trim(cast(Depot as varchar)), ''), nullif(trim(cast(classement as varchar)), '')
    from raw_2019_ca

    -- 2020 48h MCO (7 scores ajustés)
    union all
    select 2020::smallint, 'ESATIS_48H_MCO_2020'::varchar, 'SCORE_ALL_REA_AJUST'::varchar,
           trim(cast(finess as varchar)), trim(cast(finess_geo as varchar)), trim(cast(region as varchar)),
           try_cast(replace(trim(cast(score_all_rea_ajust as varchar)), ',', '.') as decimal(8, 2)),
           try_cast(trim(cast(nb_rep_score_all_rea_ajust as varchar)) as integer),
           nullif(trim(cast(participation as varchar)), ''), nullif(trim(cast(Depot as varchar)), ''), nullif(trim(cast(classement as varchar)), '')
    from raw_2020_48h
    union all
    select 2020::smallint, 'ESATIS_48H_MCO_2020'::varchar, 'SCORE_ACCUEIL_REA_AJUST'::varchar,
           trim(cast(finess as varchar)), trim(cast(finess_geo as varchar)), trim(cast(region as varchar)),
           try_cast(replace(trim(cast(score_accueil_rea_ajust as varchar)), ',', '.') as decimal(8, 2)),
           try_cast(trim(cast(nb_rep_score_accueil_rea_ajust as varchar)) as integer),
           nullif(trim(cast(participation as varchar)), ''), nullif(trim(cast(Depot as varchar)), ''), nullif(trim(cast(classement as varchar)), '')
    from raw_2020_48h
    union all
    select 2020::smallint, 'ESATIS_48H_MCO_2020'::varchar, 'SCORE_PECINF_REA_AJUST'::varchar,
           trim(cast(finess as varchar)), trim(cast(finess_geo as varchar)), trim(cast(region as varchar)),
           try_cast(replace(trim(cast(score_PECinf_rea_ajust as varchar)), ',', '.') as decimal(8, 2)),
           try_cast(trim(cast(nb_rep_score_PECinf_rea_ajust as varchar)) as integer),
           nullif(trim(cast(participation as varchar)), ''), nullif(trim(cast(Depot as varchar)), ''), nullif(trim(cast(classement as varchar)), '')
    from raw_2020_48h
    union all
    select 2020::smallint, 'ESATIS_48H_MCO_2020'::varchar, 'SCORE_PECMED_REA_AJUST'::varchar,
           trim(cast(finess as varchar)), trim(cast(finess_geo as varchar)), trim(cast(region as varchar)),
           try_cast(replace(trim(cast(score_PECmed_rea_ajust as varchar)), ',', '.') as decimal(8, 2)),
           try_cast(trim(cast(nb_rep_score_PECmed_rea_ajust as varchar)) as integer),
           nullif(trim(cast(participation as varchar)), ''), nullif(trim(cast(Depot as varchar)), ''), nullif(trim(cast(classement as varchar)), '')
    from raw_2020_48h
    union all
    select 2020::smallint, 'ESATIS_48H_MCO_2020'::varchar, 'SCORE_CHAMBRE_REA_AJUST'::varchar,
           trim(cast(finess as varchar)), trim(cast(finess_geo as varchar)), trim(cast(region as varchar)),
           try_cast(replace(trim(cast(score_chambre_rea_ajust as varchar)), ',', '.') as decimal(8, 2)),
           try_cast(trim(cast(nb_rep_score_chambre_rea_ajust as varchar)) as integer),
           nullif(trim(cast(participation as varchar)), ''), nullif(trim(cast(Depot as varchar)), ''), nullif(trim(cast(classement as varchar)), '')
    from raw_2020_48h
    union all
    select 2020::smallint, 'ESATIS_48H_MCO_2020'::varchar, 'SCORE_REPAS_REA_AJUST'::varchar,
           trim(cast(finess as varchar)), trim(cast(finess_geo as varchar)), trim(cast(region as varchar)),
           try_cast(replace(trim(cast(score_repas_rea_ajust as varchar)), ',', '.') as decimal(8, 2)),
           try_cast(trim(cast(nb_rep_score_repas_rea_ajust as varchar)) as integer),
           nullif(trim(cast(participation as varchar)), ''), nullif(trim(cast(Depot as varchar)), ''), nullif(trim(cast(classement as varchar)), '')
    from raw_2020_48h
    union all
    select 2020::smallint, 'ESATIS_48H_MCO_2020'::varchar, 'SCORE_SORTIE_REA_AJUST'::varchar,
           trim(cast(finess as varchar)), trim(cast(finess_geo as varchar)), trim(cast(region as varchar)),
           try_cast(replace(trim(cast(score_sortie_rea_ajust as varchar)), ',', '.') as decimal(8, 2)),
           try_cast(trim(cast(nb_rep_score_sortie_rea_ajust as varchar)) as integer),
           nullif(trim(cast(participation as varchar)), ''), nullif(trim(cast(Depot as varchar)), ''), nullif(trim(cast(classement as varchar)), '')
    from raw_2020_48h

    -- 2020 CA MCO (6 scores ajustés)
    union all
    select 2020::smallint, 'ESATIS_CA_MCO_2020'::varchar, 'SCORE_ALL_AJUST'::varchar,
           trim(cast(finess as varchar)), trim(cast(finess_geo as varchar)), trim(cast(region as varchar)),
           try_cast(replace(trim(cast(score_all_ajust as varchar)), ',', '.') as decimal(8, 2)),
           try_cast(trim(cast(nb_rep_score_all_ajust as varchar)) as integer),
           nullif(trim(cast(participation as varchar)), ''), nullif(trim(cast(Depot as varchar)), ''), nullif(trim(cast(classement as varchar)), '')
    from raw_2020_ca
    union all
    select 2020::smallint, 'ESATIS_CA_MCO_2020'::varchar, 'SCORE_AVH_AJUST'::varchar,
           trim(cast(finess as varchar)), trim(cast(finess_geo as varchar)), trim(cast(region as varchar)),
           try_cast(replace(trim(cast(score_AVH_ajust as varchar)), ',', '.') as decimal(8, 2)),
           try_cast(trim(cast(nb_rep_score_AVH_ajust as varchar)) as integer),
           nullif(trim(cast(participation as varchar)), ''), nullif(trim(cast(Depot as varchar)), ''), nullif(trim(cast(classement as varchar)), '')
    from raw_2020_ca
    union all
    select 2020::smallint, 'ESATIS_CA_MCO_2020'::varchar, 'SCORE_ACC_AJUST'::varchar,
           trim(cast(finess as varchar)), trim(cast(finess_geo as varchar)), trim(cast(region as varchar)),
           try_cast(replace(trim(cast(score_ACC_ajust as varchar)), ',', '.') as decimal(8, 2)),
           try_cast(trim(cast(nb_rep_score_ACC_ajust as varchar)) as integer),
           nullif(trim(cast(participation as varchar)), ''), nullif(trim(cast(Depot as varchar)), ''), nullif(trim(cast(classement as varchar)), '')
    from raw_2020_ca
    union all
    select 2020::smallint, 'ESATIS_CA_MCO_2020'::varchar, 'SCORE_PEC_AJUST'::varchar,
           trim(cast(finess as varchar)), trim(cast(finess_geo as varchar)), trim(cast(region as varchar)),
           try_cast(replace(trim(cast(score_PEC_ajust as varchar)), ',', '.') as decimal(8, 2)),
           try_cast(trim(cast(nb_rep_score_PEC_ajust as varchar)) as integer),
           nullif(trim(cast(participation as varchar)), ''), nullif(trim(cast(Depot as varchar)), ''), nullif(trim(cast(classement as varchar)), '')
    from raw_2020_ca
    union all
    select 2020::smallint, 'ESATIS_CA_MCO_2020'::varchar, 'SCORE_CER_AJUST'::varchar,
           trim(cast(finess as varchar)), trim(cast(finess_geo as varchar)), trim(cast(region as varchar)),
           try_cast(replace(trim(cast(score_CER_ajust as varchar)), ',', '.') as decimal(8, 2)),
           try_cast(trim(cast(nb_rep_score_CER_ajust as varchar)) as integer),
           nullif(trim(cast(participation as varchar)), ''), nullif(trim(cast(Depot as varchar)), ''), nullif(trim(cast(classement as varchar)), '')
    from raw_2020_ca
    union all
    select 2020::smallint, 'ESATIS_CA_MCO_2020'::varchar, 'SCORE_OVS_AJUST'::varchar,
           trim(cast(finess as varchar)), trim(cast(finess_geo as varchar)), trim(cast(region as varchar)),
           try_cast(replace(trim(cast(score_OVS_ajust as varchar)), ',', '.') as decimal(8, 2)),
           try_cast(trim(cast(nb_rep_score_OVS_ajust as varchar)) as integer),
           nullif(trim(cast(participation as varchar)), ''), nullif(trim(cast(Depot as varchar)), ''), nullif(trim(cast(classement as varchar)), '')
    from raw_2020_ca

    -- Recommandation (2019_48h, 2019_ca, 2020_48h, 2020_ca uniquement)
    union all
    select 2019::smallint, 'ESATIS_48H_MCO_2019'::varchar, 'TAUX_RECO_BRUT'::varchar,
           trim(cast(finess as varchar)), trim(cast(finess_geo as varchar)), trim(cast(region as varchar)),
           try_cast(replace(trim(cast(taux_reco_brut as varchar)), ',', '.') as decimal(8, 2)),
           try_cast(trim(cast(nb_reco_brut as varchar)) as integer),
           nullif(trim(cast(participation as varchar)), ''), nullif(trim(cast(Depot as varchar)), ''), nullif(trim(cast(classement as varchar)), '')
    from raw_2019_48h
    union all
    select 2019::smallint, 'ESATIS_48H_MCO_2019'::varchar, 'NB_RECO_BRUT'::varchar,
           trim(cast(finess as varchar)), trim(cast(finess_geo as varchar)), trim(cast(region as varchar)),
           try_cast(replace(trim(cast(nb_reco_brut as varchar)), ',', '.') as decimal(8, 2)),
           try_cast(trim(cast(nb_reco_brut as varchar)) as integer),
           nullif(trim(cast(participation as varchar)), ''), nullif(trim(cast(Depot as varchar)), ''), nullif(trim(cast(classement as varchar)), '')
    from raw_2019_48h

    union all
    select 2019::smallint, 'ESATIS_CA_MCO_2019'::varchar, 'TAUX_RECO_BRUT'::varchar,
           trim(cast(finess as varchar)), trim(cast(finess_geo as varchar)), trim(cast(region as varchar)),
           try_cast(replace(trim(cast(taux_reco_brut as varchar)), ',', '.') as decimal(8, 2)),
           try_cast(trim(cast(nb_reco_brut as varchar)) as integer),
           nullif(trim(cast(participation as varchar)), ''), nullif(trim(cast(Depot as varchar)), ''), nullif(trim(cast(classement as varchar)), '')
    from raw_2019_ca
    union all
    select 2019::smallint, 'ESATIS_CA_MCO_2019'::varchar, 'NB_RECO_BRUT'::varchar,
           trim(cast(finess as varchar)), trim(cast(finess_geo as varchar)), trim(cast(region as varchar)),
           try_cast(replace(trim(cast(nb_reco_brut as varchar)), ',', '.') as decimal(8, 2)),
           try_cast(trim(cast(nb_reco_brut as varchar)) as integer),
           nullif(trim(cast(participation as varchar)), ''), nullif(trim(cast(Depot as varchar)), ''), nullif(trim(cast(classement as varchar)), '')
    from raw_2019_ca

    union all
    select 2020::smallint, 'ESATIS_48H_MCO_2020'::varchar, 'TAUX_RECO_BRUT'::varchar,
           trim(cast(finess as varchar)), trim(cast(finess_geo as varchar)), trim(cast(region as varchar)),
           try_cast(replace(trim(cast(taux_reco_brut as varchar)), ',', '.') as decimal(8, 2)),
           try_cast(trim(cast(nb_reco_brut as varchar)) as integer),
           nullif(trim(cast(participation as varchar)), ''), nullif(trim(cast(Depot as varchar)), ''), nullif(trim(cast(classement as varchar)), '')
    from raw_2020_48h
    union all
    select 2020::smallint, 'ESATIS_48H_MCO_2020'::varchar, 'NB_RECO_BRUT'::varchar,
           trim(cast(finess as varchar)), trim(cast(finess_geo as varchar)), trim(cast(region as varchar)),
           try_cast(replace(trim(cast(nb_reco_brut as varchar)), ',', '.') as decimal(8, 2)),
           try_cast(trim(cast(nb_reco_brut as varchar)) as integer),
           nullif(trim(cast(participation as varchar)), ''), nullif(trim(cast(Depot as varchar)), ''), nullif(trim(cast(classement as varchar)), '')
    from raw_2020_48h

    union all
    select 2020::smallint, 'ESATIS_CA_MCO_2020'::varchar, 'TAUX_RECO_BRUT'::varchar,
           trim(cast(finess as varchar)), trim(cast(finess_geo as varchar)), trim(cast(region as varchar)),
           try_cast(replace(trim(cast(taux_reco_brut as varchar)), ',', '.') as decimal(8, 2)),
           try_cast(trim(cast(nb_reco_brut as varchar)) as integer),
           nullif(trim(cast(participation as varchar)), ''), nullif(trim(cast(Depot as varchar)), ''), nullif(trim(cast(classement as varchar)), '')
    from raw_2020_ca
    union all
    select 2020::smallint, 'ESATIS_CA_MCO_2020'::varchar, 'NB_RECO_BRUT'::varchar,
           trim(cast(finess as varchar)), trim(cast(finess_geo as varchar)), trim(cast(region as varchar)),
           try_cast(replace(trim(cast(nb_reco_brut as varchar)), ',', '.') as decimal(8, 2)),
           try_cast(trim(cast(nb_reco_brut as varchar)) as integer),
           nullif(trim(cast(participation as varchar)), ''), nullif(trim(cast(Depot as varchar)), ''), nullif(trim(cast(classement as varchar)), '')
    from raw_2020_ca
),

satisfaction_source as (
    select
        concat_ws(
            '|',
            sb.campagne_bk,
            sb.indicateur_bk,
            coalesce(sb.finess_jur, ''),
            coalesce(sb.finess_geo_code, ''),
            row_number() over (
                order by sb.annee_donnees, sb.campagne_bk, sb.indicateur_bk, sb.finess_jur, sb.finess_geo_code
            )
        ) as satisfaction_bk,
        er.organisation_id,
        case lower(trim(sb.region_libelle))
            when 'guadeloupe' then '01'
            when 'martinique' then '02'
            when 'guyane' then '03'
            when 'la réunion' then '04'
            when 'la reunion' then '04'
            when 'mayotte' then '06'
            when 'île-de-france' then '11'
            when 'ile-de-france' then '11'
            when 'ile de france' then '11'
            when 'centre-val de loire' then '24'
            when 'bourgogne-franche-comté' then '27'
            when 'bourgogne-franche-comte' then '27'
            when 'normandie' then '28'
            when 'hauts-de-france' then '32'
            when 'hauts de france' then '32'
            when 'grand est' then '44'
            when 'pays de la loire' then '52'
            when 'bretagne' then '53'
            when 'nouvelle-aquitaine' then '75'
            when 'nouvelle aquitaine' then '75'
            when 'occitanie' then '76'
            when 'auvergne-rhône-alpes' then '84'
            when 'auvergne-rhone-alpes' then '84'
            when 'provence-alpes-côte d''azur' then '93'
            when 'provence-alpes-cote d''azur' then '93'
            when 'paca' then '93'
            when 'corse' then '94'
            when 'océan indien' then '04'
            when 'ocean indien' then '04'
            else '00'
        end as code_region,
        sb.campagne_bk,
        sb.annee_donnees,
        sb.indicateur_bk,
        sb.valeur_brute,
        sb.nb_reponses_brut,
        case
            when sb.valeur_brute is not null and sb.nb_reponses_brut is not null then 'PUBLIE'
            else 'NON_PUBLIE'
        end as statut_publication,
        sb.participation,
        sb.depot,
        sb.classement
    from sources_brutes as sb
    left join etablissements_ref as er
        on coalesce(nullif(sb.finess_jur, ''), sb.finess_geo_code) = er.finess_juridique
),

satisfaction_rattachee as (
    select
        ss.satisfaction_bk,
        coalesce(e.etablissement_key, 0) as etablissement_key,
        coalesce(r.region_key, 0) as region_key,
        coalesce(r.code_region, ss.code_region) as code_region_rattache,
        coalesce(c.campagne_key, 0) as campagne_key,
        coalesce(i.indicateur_key, 0) as indicateur_key,
        coalesce(pop_exact.population_key, pop_2019.population_key, 0) as population_key,
        ss.annee_donnees,
        case
            when ss.statut_publication in ('PUBLIE', 'PUBLIÉ') then ss.valeur_brute
            else null::decimal(8, 2)
        end as valeur,
        case
            when ss.statut_publication in ('PUBLIE', 'PUBLIÉ') then ss.nb_reponses_brut
            else null::integer
        end as nb_reponses,
        ss.statut_publication,
        ss.participation,
        ss.depot,
        ss.classement
    from satisfaction_source as ss
    left join {{ ref('dim_etablissement') }} as e
        on ss.organisation_id = e.organisation_id
    left join {{ ref('dim_region') }} as r
        on ss.code_region = r.code_region
    left join {{ ref('dim_campagne') }} as c
        on ss.campagne_bk = c.campagne_bk
    left join {{ ref('dim_indicateur') }} as i
        on ss.indicateur_bk = i.indicateur_bk
    left join {{ ref('dim_population') }} as pop_exact
        on coalesce(r.code_region, ss.code_region) = pop_exact.code_region
       and ss.annee_donnees = pop_exact.annee
    left join {{ ref('dim_population') }} as pop_2019
        on coalesce(r.code_region, ss.code_region) = pop_2019.code_region
       and pop_2019.annee = 2019
)

select
    row_number() over (
        order by annee_donnees, campagne_key, etablissement_key, indicateur_key, satisfaction_bk
    ) as satisfaction_key,
    satisfaction_bk,
    etablissement_key,
    region_key,
    campagne_key,
    indicateur_key,
    population_key,
    annee_donnees,
    valeur,
    nb_reponses,
    statut_publication,
    participation,
    depot,
    classement
from satisfaction_rattachee