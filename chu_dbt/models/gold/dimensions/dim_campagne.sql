with campagnes_source as (
    select
        'ESATIS_48H_MCO_2017'::varchar as campagne_bk,
        'ESATIS_48H_MCO'::varchar as dispositif,
        2017::smallint as annee_recueil,
        2017::smallint as annee_donnees,
        '2017-01-01'::date as periode_debut,
        '2017-12-31'::date as periode_fin,
        'e-Satis 48h MCO'::varchar as version_methode

    union all

    select
        'ESATIS_48H_MCO_2019'::varchar as campagne_bk,
        'ESATIS_48H_MCO'::varchar as dispositif,
        2019::smallint as annee_recueil,
        2019::smallint as annee_donnees,
        '2019-01-01'::date as periode_debut,
        '2019-12-31'::date as periode_fin,
        'e-Satis 48h MCO'::varchar as version_methode

    union all

    select
        'ESATIS_CA_MCO_2019'::varchar as campagne_bk,
        'ESATIS_CA_MCO'::varchar as dispositif,
        2019::smallint as annee_recueil,
        2019::smallint as annee_donnees,
        '2019-01-01'::date as periode_debut,
        '2019-12-31'::date as periode_fin,
        'e-Satis Chirurgie Ambulatoire MCO'::varchar as version_methode

    union all

    select
        'ESATIS_48H_MCO_2020'::varchar as campagne_bk,
        'ESATIS_48H_MCO'::varchar as dispositif,
        2020::smallint as annee_recueil,
        2020::smallint as annee_donnees,
        '2020-01-01'::date as periode_debut,
        '2020-12-31'::date as periode_fin,
        'e-Satis 48h MCO'::varchar as version_methode

    union all

    select
        'ESATIS_CA_MCO_2020'::varchar as campagne_bk,
        'ESATIS_CA_MCO'::varchar as dispositif,
        2020::smallint as annee_recueil,
        2020::smallint as annee_donnees,
        '2020-01-01'::date as periode_debut,
        '2020-12-31'::date as periode_fin,
        'e-Satis Chirurgie Ambulatoire MCO'::varchar as version_methode
),

campagnes_nettoyees as (
    select
        trim(cast(campagne_bk as varchar)) as campagne_bk,
        coalesce(nullif(trim(cast(dispositif as varchar)), ''), 'INCONNU') as dispositif,
        cast(annee_recueil as smallint) as annee_recueil,
        cast(annee_donnees as smallint) as annee_donnees,
        cast(periode_debut as date) as periode_debut,
        cast(periode_fin as date) as periode_fin,
        nullif(trim(cast(version_methode as varchar)), '') as version_methode
    from campagnes_source
    where campagne_bk is not null
      and trim(cast(campagne_bk as varchar)) <> ''
),

campagnes_dedupliquees as (
    select distinct
        campagne_bk,
        dispositif,
        annee_recueil,
        annee_donnees,
        periode_debut,
        periode_fin,
        version_methode
    from campagnes_nettoyees
),

campagnes_enrichies as (
    select
        dense_rank() over (order by campagne_bk) as campagne_key,
        campagne_bk,
        dispositif,
        annee_recueil,
        annee_donnees,
        periode_debut,
        periode_fin,
        version_methode
    from campagnes_dedupliquees
),

lignes_reservees as (
    select
        0 as campagne_key,
        'INCONNU' as campagne_bk,
        'INCONNU' as dispositif,
        null::smallint as annee_recueil,
        null::smallint as annee_donnees,
        null::date as periode_debut,
        null::date as periode_fin,
        null::varchar as version_methode
    union all
    select
        -1 as campagne_key,
        'NON_APPLICABLE' as campagne_bk,
        'Non applicable' as dispositif,
        null::smallint as annee_recueil,
        null::smallint as annee_donnees,
        null::date as periode_debut,
        null::date as periode_fin,
        null::varchar as version_methode
)

select * from campagnes_enrichies
union all
select * from lignes_reservees