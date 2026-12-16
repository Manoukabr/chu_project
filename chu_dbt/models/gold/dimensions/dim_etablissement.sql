with etablissements as (
    select
        dense_rank() over (order by organisation_id) as etablissement_key,
        organisation_id,
        finess_site,
        finess_juridique,
        raison_sociale,
        code_commune,
        commune,
        code_postal
    from {{ ref('slv_etablissements') }}
),

lignes_reservees as (
    select
        0 as etablissement_key,
        'INCONNU' as organisation_id,
        null as finess_site,
        null as finess_juridique,
        'Établissement inconnu ou ambigu' as raison_sociale,
        null as code_commune,
        null as commune,
        null as code_postal
    union all
    select
        -1 as etablissement_key,
        'NON_APPLICABLE' as organisation_id,
        null as finess_site,
        null as finess_juridique,
        'Non applicable' as raison_sociale,
        null as code_commune,
        null as commune,
        null as code_postal
)

select * from etablissements
union all
select * from lignes_reservees