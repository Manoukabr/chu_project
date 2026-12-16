with source as (
    select * from {{ source('bronze_postgres', 'specialites') }}
),

renamed as (
    select
        upper(nullif(trim("Code_specialite"), '')) as code_specialite,
        nullif(trim("Fonction"), '') as fonction,
        nullif(trim("Specialite"), '') as specialite
    from source
    where nullif(trim("Code_specialite"), '') is not null
)

select * from renamed