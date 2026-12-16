with population_source as (
    select
        lpad(trim(cast(code_region as varchar)), 2, '0') as code_region,
        cast(annee as smallint) as annee,
        cast(population as bigint) as population
    from {{ ref('population_regions') }}
    where code_region is not null
      and annee is not null
),

population_dedupliquee as (
    select
        code_region,
        annee,
        max(population) as population
    from population_source
    group by code_region, annee
)

select
    row_number() over (order by code_region, annee) as population_key,
    code_region,
    annee,
    population
from population_dedupliquee