with patients as (
    select *
    from {{ ref('slv_patients') }}
),

adhesions_mutuelles as (
    select
        a.patient_id,
        count(distinct a.mutuelle_id) as nb_mutuelles,
        string_agg(distinct m.nom_mutuelle, ' | ') as mutuelles_liste
    from {{ ref('slv_adhesions') }} as a
    left join {{ ref('slv_mutuelles') }} as m
        on a.mutuelle_id = m.mutuelle_id
    group by a.patient_id
),

patients_enrichis as (
    select
        dense_rank() over (order by p.patient_id) as patient_key,
        p.patient_id,
        coalesce(nullif(trim(p.sexe), ''), 'INCONNU') as sexe,
        coalesce(am.nb_mutuelles, 0) as nb_mutuelles,
        am.mutuelles_liste,
        coalesce(am.nb_mutuelles, 0) > 0 as a_mutuelle
    from patients as p
    left join adhesions_mutuelles as am
        on p.patient_id = am.patient_id
),

ligne_non_applicable as (
    select
        -1 as patient_key,
        null as patient_id,
        'INCONNU' as sexe,
        0 as nb_mutuelles,
        null as mutuelles_liste,
        false as a_mutuelle
)

select * from patients_enrichis
union all
select * from ligne_non_applicable