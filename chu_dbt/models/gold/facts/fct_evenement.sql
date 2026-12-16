{{ config(materialized='table') }}

with consultations as (
    select
        'CONSULTATION' as code_type_evenement,
        cast(c.consultation_id as varchar) as id_evenement_source,
        cast(c.date_consultation as date) as date_evenement,
        c.patient_id,
        0 as etablissement_key,
        'ABSENT' as statut_rattachement_etablissement,
        0 as region_key,
        c.code_diagnostic,
        c.professionnel_sante_id,
        null::integer as duree_jours,
        null::varchar as sexe_deces
    from {{ ref('slv_consultations') }} as c
),

hospitalisations as (
    select
        'HOSPITALISATION' as code_type_evenement,
        cast(h.hospitalisation_id as varchar) as id_evenement_source,
        cast(h.date_entree as date) as date_evenement,
        h.patient_id,
        coalesce(e.etablissement_key, 0) as etablissement_key,
        case
            when e.etablissement_key is not null then 'CONFIRME'
            else 'ABSENT'
        end as statut_rattachement_etablissement,
        0 as region_key,
        h.code_diagnostic,
        null::varchar as professionnel_sante_id,
        null::integer as duree_jours,
        null::varchar as sexe_deces
    from {{ ref('slv_hospitalisations') }} as h
    left join {{ ref('dim_etablissement') }} as e
        on h.organisation_id = e.organisation_id
),

deces as (
    select
        'DECES' as code_type_evenement,
        coalesce(
            cast(d.numero_acte_deces as varchar),
            md5(
                coalesce(cast(d.date_deces as varchar), '') || '|' ||
                coalesce(cast(d.nom_hash as varchar), '') || '|' ||
                coalesce(cast(d.prenom_hash as varchar), '') || '|' ||
                coalesce(cast(d.date_naissance as varchar), '')
            )
        ) as id_evenement_source,
        cast(d.date_deces as date) as date_evenement,
        null::varchar as patient_id,
        -1 as etablissement_key,
        'NON_APPLICABLE' as statut_rattachement_etablissement,
        coalesce(r.region_key, 0) as region_key,
        'NON_APPLICABLE' as code_diagnostic,
        null::varchar as professionnel_sante_id,
        null::integer as duree_jours,
        coalesce(nullif(trim(d.sexe), ''), 'INCONNU') as sexe_deces
    from {{ ref('slv_deces') }} as d
    left join {{ ref('dim_region') }} as r
        on left(lpad(trim(cast(d.code_lieu_naissance as varchar)), 2, '0'), 2) = r.code_region
    where d.date_deces is not null
),

evenements_unis as (
    select * from consultations
    union all
    select * from hospitalisations
    union all
    select * from deces
),

evenements_cles as (
    select
        eu.code_type_evenement,
        eu.id_evenement_source,
        eu.date_evenement,
        coalesce(dd.date_key, 0) as date_key,
        coalesce(te.type_evenement_key, 0) as type_evenement_key,
        coalesce(p.patient_key, -1) as patient_key,
        eu.etablissement_key,
        eu.statut_rattachement_etablissement,
        eu.region_key,
        coalesce(diag.diagnostic_key, 0) as diagnostic_key,
        case
            when eu.code_type_evenement <> 'CONSULTATION' then -1
            else coalesce(pro.professionnel_key, 0)
        end as professionnel_key,
        null::smallint as age_evenement,
        'INCONNU' as statut_calcul_age,
        0 as tranche_age_key,
        eu.duree_jours,
        eu.sexe_deces
    from evenements_unis as eu
    left join {{ ref('dim_date') }} as dd
        on eu.date_evenement = dd.date_complete
    left join {{ ref('dim_type_evenement') }} as te
        on eu.code_type_evenement = te.code_type_evenement
    left join {{ ref('dim_patient') }} as p
        on eu.patient_id = p.patient_id
    left join {{ ref('dim_diagnostic') }} as diag
        on eu.code_diagnostic = diag.code_diagnostic
    left join {{ ref('dim_professionnel') }} as pro
        on eu.professionnel_sante_id = pro.professionnel_sante_id
)

select
    row_number() over (
        order by code_type_evenement, date_evenement, id_evenement_source
    ) as evenement_key,
    type_evenement_key,
    code_type_evenement,
    id_evenement_source,
    date_evenement,
    date_key,
    patient_key,
    etablissement_key,
    statut_rattachement_etablissement,
    region_key,
    diagnostic_key,
    professionnel_key,
    tranche_age_key,
    age_evenement,
    statut_calcul_age,
    duree_jours,
    sexe_deces,
    1 as nb_evenements
from evenements_cles