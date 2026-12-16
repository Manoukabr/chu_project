with hospitalisations as (
    select
        extract(year from d.date_jour) as annee,
        r.code_region,
        r.libelle_region,
        f.nb_evenements,
        f.duree_jours
    from {{ ref('fct_evenement') }} as f
    inner join {{ ref('dim_type_evenement') }} as te
        on f.type_evenement_key = te.type_evenement_key
    inner join {{ ref('dim_date') }} as d
        on f.date_evenement_key = d.date_key
    inner join {{ ref('dim_region') }} as r
        on f.region_key = r.region_key
    where upper(te.code_type_evenement) like '%HOSP%'
      and f.region_key not in (0, -1)
)

select
    annee,
    code_region,
    libelle_region,
    sum(nb_evenements) as total_hospitalisations,
    sum(coalesce(duree_jours, 0)) as total_journees_hospitalisation,
    round(avg(duree_jours), 2) as duree_moyenne_sejour_jours
from hospitalisations
group by
    annee,
    code_region,
    libelle_region
order by
    annee,
    total_hospitalisations desc