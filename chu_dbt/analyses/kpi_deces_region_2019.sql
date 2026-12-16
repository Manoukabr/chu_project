with deces_2019 as (
    select
        f.region_key,
        f.population_key,
        sum(f.nb_evenements) as nb_deces,
        round(avg(f.age_evenement), 1) as age_moyen_deces
    from {{ ref('fct_evenement') }} as f
    inner join {{ ref('dim_type_evenement') }} as te
        on f.type_evenement_key = te.type_evenement_key
    where upper(te.code_type_evenement) like '%DECES%'
      and f.region_key not in (0, -1)
      and f.population_key not in (0, -1)
    group by
        f.region_key,
        f.population_key
)

select
    r.code_region,
    r.libelle_region,
    p.annee,
    p.population,
    d.nb_deces,
    d.age_moyen_deces,
    round((d.nb_deces * 100000.0) / nullif(p.population, 0), 2) as taux_deces_pour_100k
from deces_2019 as d
inner join {{ ref('dim_region') }} as r
    on d.region_key = r.region_key
inner join {{ ref('dim_population') }} as p
    on d.population_key = p.population_key
where p.annee = 2019
order by taux_deces_pour_100k desc