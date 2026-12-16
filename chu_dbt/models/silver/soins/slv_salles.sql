with source as (
    select * from {{ source('bronze_postgres', 'salle') }}
),

renamed as (
    select
        nullif(trim("Id_salle"), '') as salle_enregistrement_id,
        nullif(trim("Num_consultation"), '') as consultation_id,
        upper(nullif(trim("Code_bloc"), '')) as code_bloc,
        try_cast(nullif(trim("Num_etage"), '') as integer) as numero_etage,
        try_cast(nullif(trim("Num_salle"), '') as integer) as numero_salle
    from source
    where nullif(trim("Id_salle"), '') is not null
)

select * from renamed