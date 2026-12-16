with source as (
    select * from {{ source('bronze_files', 'hospitalisations') }}
),

renamed as (
    select
        nullif(trim("Num_Hospitalisation"), '') as hospitalisation_id,
        nullif(trim("Id_patient"), '') as patient_id,
        nullif(trim("identifiant_organisation"), '') as organisation_id,
        upper(nullif(trim("Code_diagnostic"), '')) as code_diagnostic,
        nullif(trim("Suite_diagnostic_consultation"), '') as suite_diagnostic_consultation,
        try_cast(try_strptime(nullif(trim("Date_Entree"), ''), '%d/%m/%Y') as date) as date_entree,
        try_cast(nullif(trim("Jour_Hospitalisation"), '') as integer) as duree_jours
    from source
    where nullif(trim("Num_Hospitalisation"), '') is not null
)

select * from renamed