with source as (
    select * from {{ source('bronze_postgres', 'mutuelle') }}
),

renamed as (
    select
        nullif(trim("Id_Mut"), '') as mutuelle_id,
        nullif(trim("Nom"), '') as nom_mutuelle
    from source
    where nullif(trim("Id_Mut"), '') is not null
)

select * from renamed