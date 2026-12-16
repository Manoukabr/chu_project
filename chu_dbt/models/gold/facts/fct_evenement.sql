{{ config(materialized='table') }}

{% set annee_deces_cible = var('annee_deces', 2019) %}

{% set expr_region_commune %}
    case
        when __CODE__ is null or trim(__CODE__) = '' then null::varchar
        when left(upper(trim(__CODE__)), 3) = '971' then '01'
        when left(upper(trim(__CODE__)), 3) = '972' then '02'
        when left(upper(trim(__CODE__)), 3) = '973' then '03'
        when left(upper(trim(__CODE__)), 3) = '974' then '04'
        when left(upper(trim(__CODE__)), 3) = '976' then '06'
        when left(upper(trim(__CODE__)), 3) in ('975', '977', '978', '986', '987', '988') then '98'
        when left(upper(trim(__CODE__)), 2) = '99' then '99'
        when left(upper(trim(__CODE__)), 2) in ('2A', '2B', '20') then '94'
        when left(upper(trim(__CODE__)), 2) in ('75', '77', '78', '91', '92', '93', '94', '95') then '11'
        when left(upper(trim(__CODE__)), 2) in ('18', '28', '36', '37', '41', '45') then '24'
        when left(upper(trim(__CODE__)), 2) in ('21', '25', '39', '58', '70', '71', '89', '90') then '27'
        when left(upper(trim(__CODE__)), 2) in ('14', '27', '50', '61', '76') then '28'
        when left(upper(trim(__CODE__)), 2) in ('02', '59', '60', '62', '80') then '32'
        when left(upper(trim(__CODE__)), 2) in ('08', '10', '51', '52', '54', '55', '57', '67', '68', '88') then '44'
        when left(upper(trim(__CODE__)), 2) in ('44', '49', '53', '72', '85') then '52'
        when left(upper(trim(__CODE__)), 2) in ('22', '29', '35', '56') then '53'
        when left(upper(trim(__CODE__)), 2) in ('16', '17', '19', '23', '24', '33', '40', '47', '64', '79', '86', '87') then '75'
        when left(upper(trim(__CODE__)), 2) in ('09', '11', '12', '30', '31', '32', '34', '46', '48', '65', '66', '81', '82') then '76'
        when left(upper(trim(__CODE__)), 2) in ('01', '03', '07', '15', '26', '38', '42', '43', '63', '69', '73', '74') then '84'
        when left(upper(trim(__CODE__)), 2) in ('04', '05', '06', '13', '83', '84') then '93'
        else null::varchar
    end
{% endset %}

with consultations_src as (
    select
        'CONSULTATION'::varchar as code_type_evenement,
        trim(cast(consultation_id as varchar)) as id_evenement_source,
        cast(date_consultation as date) as date_evenement,
        trim(cast(patient_id as varchar)) as patient_bk,
        trim(cast(professionnel_sante_id as varchar)) as professionnel_bk,
        trim(cast(code_diagnostic as varchar)) as code_diagnostic,
        null::varchar as organisation_id,
        null::varchar as code_commune_deces,
        null::integer as duree_jours,
        null::varchar as sexe_deces
    from main_silver.slv_consultations
    where consultation_id is not null
      and date_consultation is not null
),

hospitalisations_src as (
    select
        'HOSPITALISATION'::varchar as code_type_evenement,
        trim(cast(hospitalisation_id as varchar)) as id_evenement_source,
        cast(date_entree as date) as date_evenement,
        trim(cast(patient_id as varchar)) as patient_bk,
        null::varchar as professionnel_bk,
        trim(cast(code_diagnostic as varchar)) as code_diagnostic,
        trim(cast(organisation_id as varchar)) as organisation_id,
        null::varchar as code_commune_deces,
        try_cast(duree_jours as integer) as duree_jours,
        null::varchar as sexe_deces
    from main_silver.slv_hospitalisations
    where hospitalisation_id is not null
      and date_entree is not null
),

deces_dedupliques as (
    select
        numero_acte_deces,
        nom_hash,
        prenom_hash,
        sexe,
        date_naissance,
        code_lieu_naissance,
        date_deces,
        code_lieu_deces,
        row_number() over (
            partition by
                coalesce(trim(cast(numero_acte_deces as varchar)), ''),
                coalesce(trim(cast(nom_hash as varchar)), ''),
                coalesce(trim(cast(prenom_hash as varchar)), ''),
                coalesce(cast(date_naissance as varchar), ''),
                coalesce(trim(cast(code_lieu_naissance as varchar)), ''),
                cast(date_deces as varchar)
            order by coalesce(trim(cast(code_lieu_deces as varchar)), '') desc
        ) as rn_acte_personne
    from main_silver.slv_deces
    where date_deces is not null
      and extract(year from cast(date_deces as date)) = {{ annee_deces_cible }}
),

deces_src as (
    select
        'DECES'::varchar as code_type_evenement,
        concat_ws(
            '|',
            coalesce(trim(cast(numero_acte_deces as varchar)), ''),
            coalesce(trim(cast(nom_hash as varchar)), ''),
            coalesce(trim(cast(prenom_hash as varchar)), ''),
            coalesce(cast(date_naissance as varchar), ''),
            cast(date_deces as varchar)
        ) as id_evenement_source,
        cast(date_deces as date) as date_evenement,
        null::varchar as patient_bk,
        null::varchar as professionnel_bk,
        null::varchar as code_diagnostic,
        null::varchar as organisation_id,
        lpad(trim(cast(code_lieu_deces as varchar)), 5, '0') as code_commune_deces,
        null::integer as duree_jours,
        case upper(trim(cast(sexe as varchar)))
            when '1' then 'M'
            when '2' then 'F'
            when 'M' then 'M'
            when 'F' then 'F'
            else 'INCONNU'
        end as sexe_deces
    from deces_dedupliques
    where rn_acte_personne = 1
),

evenements_union as (
    select * from consultations_src
    union all
    select * from hospitalisations_src
    union all
    select * from deces_src
),

evenements_enrichis as (
    select
        eu.code_type_evenement,
        eu.id_evenement_source,
        eu.date_evenement,
        coalesce(d.date_key, 0) as date_key,
        extract(year from eu.date_evenement)::smallint as annee_evenement,
        case
            when eu.code_type_evenement = 'DECES' then -1
            else coalesce(p.patient_key, 0)
        end as patient_key,
        case
            when eu.code_type_evenement = 'HOSPITALISATION' then coalesce(e.etablissement_key, 0)
            when eu.code_type_evenement = 'DECES' then -1
            else 0
        end as etablissement_key,
        case
            when eu.code_type_evenement = 'HOSPITALISATION' and e.etablissement_key is not null then 'CONFIRME'
            when eu.code_type_evenement = 'HOSPITALISATION' then 'ABSENT'
            when eu.code_type_evenement = 'DECES' then 'NON_APPLICABLE'
            else 'ABSENT'
        end as statut_rattachement_etablissement,
        case
            when eu.code_type_evenement = 'HOSPITALISATION' then coalesce(r_etab.region_key, 0)
            when eu.code_type_evenement = 'DECES' then coalesce(r_deces.region_key, 0)
            else 0
        end as region_key,
        case
            when eu.code_type_evenement = 'DECES' then -1
            else coalesce(diag.diagnostic_key, 0)
        end as diagnostic_key,
        case
            when eu.code_type_evenement = 'CONSULTATION' then coalesce(prof.professionnel_key, 0)
            else -1
        end as professionnel_key,
        null::smallint as age_evenement,
        case
            when eu.code_type_evenement = 'DECES' then 'NON_APPLICABLE'
            else 'INCONNU'
        end as statut_calcul_age,
        case
            when eu.code_type_evenement = 'HOSPITALISATION' then eu.duree_jours
            else null::integer
        end as duree_jours,
        eu.sexe_deces,
        1::smallint as nb_evenements
    from evenements_union as eu
    left join {{ ref('dim_date') }} as d
        on eu.date_evenement = d.date_complete
    left join {{ ref('dim_patient') }} as p
        on eu.patient_bk = p.patient_id
    left join {{ ref('dim_etablissement') }} as e
        on eu.organisation_id = e.organisation_id
    left join {{ ref('dim_region') }} as r_etab
        on {{ expr_region_commune | replace('__CODE__', 'e.code_commune') }} = r_etab.code_region
    left join {{ ref('dim_region') }} as r_deces
        on {{ expr_region_commune | replace('__CODE__', 'eu.code_commune_deces') }} = r_deces.code_region
    left join {{ ref('dim_diagnostic') }} as diag
        on eu.code_diagnostic = diag.code_diagnostic
    left join {{ ref('dim_professionnel') }} as prof
        on eu.professionnel_bk = prof.professionnel_sante_id
),

evenements_avec_pop as (
    select
        ee.*,
        coalesce(te.type_evenement_key, 0) as type_evenement_key,
        0 as tranche_age_key,
        coalesce(pop_exact.population_key, pop_2019.population_key, 0) as population_key
    from evenements_enrichis as ee
    left join {{ ref('dim_type_evenement') }} as te
        on ee.code_type_evenement = te.code_type_evenement
    left join {{ ref('dim_region') }} as r
        on ee.region_key = r.region_key
    left join {{ ref('dim_population') }} as pop_exact
        on r.code_region = pop_exact.code_region
       and ee.annee_evenement = pop_exact.annee
    left join {{ ref('dim_population') }} as pop_2019
        on r.code_region = pop_2019.code_region
       and pop_2019.annee = 2019
)

select
    row_number() over (
        order by code_type_evenement, date_key, id_evenement_source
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
    population_key,
    diagnostic_key,
    professionnel_key,
    tranche_age_key,
    age_evenement,
    statut_calcul_age,
    duree_jours,
    sexe_deces,
    nb_evenements
from evenements_avec_pop
