{{ config(materialized='table') }}

with satisfaction_source as (
    select
        null::varchar as satisfaction_bk,
        null::varchar as organisation_id,
        '00'::varchar as code_region,
        null::varchar as campagne_bk,
        null::smallint as annee_donnees,
        null::varchar as indicateur_bk,
        null::decimal(8, 2) as valeur_brute,
        null::integer as nb_reponses_brut,
        'INCONNU'::varchar as statut_publication,
        null::varchar as participation,
        null::varchar as depot,
        null::varchar as classement
    where false
),

satisfaction_rattachee as (
    select
        ss.satisfaction_bk,
        coalesce(e.etablissement_key, 0) as etablissement_key,
        coalesce(r.region_key, 0) as region_key,
        coalesce(r.code_region, ss.code_region) as code_region_rattache,
        coalesce(c.campagne_key, 0) as campagne_key,
        coalesce(i.indicateur_key, 0) as indicateur_key,
        coalesce(pop.population_key, 0) as population_key,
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
    left join {{ ref('dim_population') }} as pop
        on coalesce(r.code_region, ss.code_region) = pop.code_region
       and ss.annee_donnees = pop.annee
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
