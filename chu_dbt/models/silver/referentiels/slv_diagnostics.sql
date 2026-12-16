with source as (
    select * from {{ source('bronze_postgres', 'diagnostic') }}
),

renamed as (
    select
        upper(nullif(trim("Code_diag"), '')) as code_diagnostic,
        nullif(trim("Diagnostic"), '') as libelle_diagnostic
    from source
    where nullif(trim("Code_diag"), '') is not null
)

select * from renamed