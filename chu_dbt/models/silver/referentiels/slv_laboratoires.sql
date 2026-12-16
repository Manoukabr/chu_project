with source as (
    select * from {{ source('bronze_postgres', 'laboratoire') }}
),

renamed as (
    select
        nullif(trim("Id_labo"), '') as laboratoire_id,
        nullif(trim("Laboratoire"), '') as nom_laboratoire,
        upper(nullif(trim("Pays"), '')) as pays
    from source
    where nullif(trim("Id_labo"), '') is not null
)

select * from renamed