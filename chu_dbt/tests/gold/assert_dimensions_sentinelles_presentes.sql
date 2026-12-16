with dimensions_attendues as (
    select 'dim_date' as nom_dim, count(*) as nb_sentinelles
    from {{ ref('dim_date') }}
    where date_key in (0, -1)

    union all

    select 'dim_etablissement' as nom_dim, count(*) as nb_sentinelles
    from {{ ref('dim_etablissement') }}
    where etablissement_key in (0, -1)

    union all

    select 'dim_region' as nom_dim, count(*) as nb_sentinelles
    from {{ ref('dim_region') }}
    where region_key in (0, -1)
)
select
    nom_dim,
    nb_sentinelles
from dimensions_attendues
where nb_sentinelles < 2