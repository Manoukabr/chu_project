with calendrier as (
    select
        cast(d::date as date) as date_complete
    from generate_series(date '2015-01-01', date '2025-12-31', interval '1 day') as t(d)
),

dates_enrichies as (
    select
        cast(strftime(date_complete, '%Y%m%d') as integer) as date_key,
        date_complete,
        cast(extract(day from date_complete) as smallint) as jour_mois,
        cast(isodow(date_complete) as smallint) as jour_semaine,
        cast(extract(month from date_complete) as smallint) as mois,
        cast(extract(quarter from date_complete) as smallint) as trimestre,
        cast(extract(year from date_complete) as smallint) as annee
    from calendrier
),

lignes_reservees as (
    select
        0 as date_key,
        null::date as date_complete,
        null::smallint as jour_mois,
        null::smallint as jour_semaine,
        null::smallint as mois,
        null::smallint as trimestre,
        null::smallint as annee
    union all
    select
        -1 as date_key,
        null::date as date_complete,
        null::smallint as jour_mois,
        null::smallint as jour_semaine,
        null::smallint as mois,
        null::smallint as trimestre,
        null::smallint as annee
)

select * from dates_enrichies
union all
select * from lignes_reservees