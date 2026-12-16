with source as (
    select * from {{ source('bronze_postgres', 'patient') }}
),

renamed as (
    select
        nullif(trim("Id_patient"), '') as patient_id,
        nullif(trim("Nom"), '') as nom_hash,
        nullif(trim("Prenom"), '') as prenom_hash,
        upper(nullif(trim("Sexe"), '')) as sexe,
        nullif(trim("Adresse"), '') as adresse,
        upper(nullif(trim("Ville"), '')) as ville,
        nullif(trim("Code_postal"), '') as code_postal,
        upper(nullif(trim("Pays"), '')) as pays,
        lower(nullif(trim("EMail"), '')) as email,
        nullif(trim("Tel"), '') as telephone,
        try_cast(try_strptime(nullif(trim("Date"), ''), '%m/%d/%Y') as date) as date_reference,
        try_cast(nullif(trim("Age"), '') as integer) as age,
        nullif(trim("Num_Secu"), '') as num_secu_hash,
        upper(nullif(trim("Groupe_sanguin"), '')) as groupe_sanguin,
        try_cast(nullif(trim("Poid"), '') as double) as poids_kg,
        try_cast(nullif(trim("Taille"), '') as double) as taille_cm
    from source
    where nullif(trim("Id_patient"), '') is not null
)

select * from renamed