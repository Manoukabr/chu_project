with source as (
    select * from {{ source('bronze_files', 'deces') }}
),

renamed as (
    select
        nullif(trim(numero_acte_deces), '') as numero_acte_deces,
        nullif(trim(nom), '') as nom_hash,
        nullif(trim(prenom), '') as prenom_hash,
        upper(nullif(trim(sexe), '')) as sexe,
        try_cast(nullif(trim(date_naissance), '') as date) as date_naissance,
        upper(nullif(trim(code_lieu_naissance), '')) as code_lieu_naissance,
        nullif(trim(lieu_naissance), '') as lieu_naissance,
        upper(nullif(trim(pays_naissance), '')) as pays_naissance,
        try_cast(nullif(trim(date_deces), '') as date) as date_deces,
        upper(nullif(trim(code_lieu_deces), '')) as code_lieu_deces
    from source
)

select *
from renamed
where date_deces is not null