with indicateurs_source as (
    select
        cast(indicateur_bk as varchar) as indicateur_bk,
        coalesce(nullif(trim(cast(code_indicateur as varchar)), ''), 'INCONNU') as code_indicateur,
        coalesce(nullif(trim(cast(libelle_indicateur as varchar)), ''), 'INCONNU') as libelle_indicateur,
        coalesce(nullif(trim(cast(nature_mesure as varchar)), ''), 'INCONNU') as nature_mesure,
        coalesce(nullif(trim(cast(unite as varchar)), ''), 'INCONNU') as unite,
        cast(borne_min as decimal(8, 2)) as borne_min,
        cast(borne_max as decimal(8, 2)) as borne_max,
        coalesce(nullif(trim(cast(regle_agregation as varchar)), ''), 'NON_AGREGEABLE') as regle_agregation
    from (
        select
            null::varchar as indicateur_bk,
            null::varchar as code_indicateur,
            null::varchar as libelle_indicateur,
            null::varchar as nature_mesure,
            null::varchar as unite,
            null::decimal(8, 2) as borne_min,
            null::decimal(8, 2) as borne_max,
            null::varchar as regle_agregation
    ) as vide
    where indicateur_bk is not null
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
    from indicateurs_source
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