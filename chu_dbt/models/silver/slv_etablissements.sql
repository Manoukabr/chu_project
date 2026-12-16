with source as (
    select * from {{ source('bronze_files', 'etablissement_sante') }}
),

renamed as (
    select
        nullif(trim(identifiant_organisation), '') as organisation_id,
        nullif(trim(finess_site), '') as finess_site,
        nullif(trim(finess_etablissement_juridique), '') as finess_juridique,
        nullif(trim(siren_site), '') as siren_site,
        nullif(trim(siret_site), '') as siret_site,
        nullif(trim(raison_sociale_site), '') as raison_sociale,
        nullif(trim(enseigne_commerciale_site), '') as enseigne_commerciale,
        nullif(trim(adresse), '') as adresse,
        nullif(trim(code_postal), '') as code_postal,
        nullif(trim(code_commune), '') as code_commune,
        upper(nullif(trim(commune), '')) as commune,
        upper(nullif(trim(pays), '')) as pays,
        nullif(trim(telephone), '') as telephone,
        lower(nullif(trim(email), '')) as email
    from source
    where nullif(trim(identifiant_organisation), '') is not null
)

select * from renamed