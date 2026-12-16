with source as (
    select * from {{ source('bronze_postgres', 'consultation') }}
),

renamed as (
    select
        nullif(trim("Num_consultation"), '') as consultation_id,
        nullif(trim("Id_patient"), '') as patient_id,
        nullif(trim("Id_prof_sante"), '') as professionnel_sante_id,
        nullif(trim("Id_mut"), '') as mutuelle_id,
        upper(nullif(trim("Code_diag"), '')) as code_diagnostic,
        nullif(trim("Motif"), '') as motif,
        try_cast(nullif(trim("Date"), '') as date) as date_consultation,
        try_cast(nullif(trim("Heure_debut"), '') as time) as heure_debut,
        try_cast(nullif(trim("Heure_fin"), '') as time) as heure_fin
    from source
    where nullif(trim("Num_consultation"), '') is not null
)

select * from renamed