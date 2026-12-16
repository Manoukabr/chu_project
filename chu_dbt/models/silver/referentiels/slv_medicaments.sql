with source as (
    select * from {{ source('bronze_postgres', 'medicaments') }}
),

renamed as (
    select
        nullif(trim("Code_CIS"), '') as code_cis,
        nullif(trim("Denomination"), '') as denomination,
        nullif(trim("Forme_pharmaceutique"), '') as forme_pharmaceutique,
        nullif(trim("Voies_d_administration"), '') as voies_administration,
        nullif(trim("Statut_administratif"), '') as statut_administratif,
        nullif(trim("Type_de_procedure"), '') as type_procedure,
        nullif(trim("Etat_de_commercialisation"), '') as etat_commercialisation,
        try_cast(try_strptime(nullif(trim("Date_AMM"), ''), '%d/%m/%Y') as date) as date_amm,
        nullif(trim("StatutBdm"), '') as statut_bdm,
        nullif(trim("Num_autorisation_europeenne"), '') as num_autorisation_europeenne,
        nullif(trim("Titulaire"), '') as titulaire,
        nullif(trim("Surveillance_renforcee"), '') as surveillance_renforcee
    from source
    where nullif(trim("Code_CIS"), '') is not null
)

select * from renamed