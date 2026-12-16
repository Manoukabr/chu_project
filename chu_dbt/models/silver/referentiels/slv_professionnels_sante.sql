with source as (
    select * from {{ source('bronze_postgres', 'professionnel_de_sante') }}
),

renamed as (
    select
        nullif(trim("Identifiant"), '') as professionnel_sante_id,
        nullif(trim("Civilite"), '') as civilite,
        upper(nullif(trim("Categorie_professionnelle"), '')) as categorie_professionnelle,
        nullif(trim("Nom"), '') as nom,
        nullif(trim("Prenom"), '') as prenom,
        nullif(trim("Profession"), '') as profession,
        upper(nullif(trim("Type_identifiant"), '')) as type_identifiant,
        upper(nullif(trim("Code_specialite"), '')) as code_specialite
    from source
    where nullif(trim("Identifiant"), '') is not null
)

select * from renamed