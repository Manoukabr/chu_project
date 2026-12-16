with tranches_age as (
    select
        1 as tranche_age_key,
        '0 à 17 ans' as libelle_tranche_age,
        cast(0 as smallint) as age_min,
        cast(17 as smallint) as age_max
    union all
    select
        2 as tranche_age_key,
        '18 à 34 ans' as libelle_tranche_age,
        cast(18 as smallint) as age_min,
        cast(34 as smallint) as age_max
    union all
    select
        3 as tranche_age_key,
        '35 à 49 ans' as libelle_tranche_age,
        cast(35 as smallint) as age_min,
        cast(49 as smallint) as age_max
    union all
    select
        4 as tranche_age_key,
        '50 à 64 ans' as libelle_tranche_age,
        cast(50 as smallint) as age_min,
        cast(64 as smallint) as age_max
    union all
    select
        5 as tranche_age_key,
        '65 à 79 ans' as libelle_tranche_age,
        cast(65 as smallint) as age_min,
        cast(79 as smallint) as age_max
    union all
    select
        6 as tranche_age_key,
        '80 ans et plus' as libelle_tranche_age,
        cast(80 as smallint) as age_min,
        null::smallint as age_max
    union all
    select
        0 as tranche_age_key,
        'Inconnu' as libelle_tranche_age,
        null::smallint as age_min,
        null::smallint as age_max
)

select *
from tranches_age