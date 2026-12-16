with professionnels as (
    select *
    from {{ ref('slv_professionnels_sante') }}
),

specialites as (
    select *
    from {{ ref('slv_specialites') }}
),

professionnels_enrichis as (
    select
        dense_rank() over (order by p.professionnel_sante_id) as professionnel_key,
        p.professionnel_sante_id,
        coalesce(nullif(trim(p.profession), ''), 'INCONNU') as profession,
        coalesce(nullif(trim(p.categorie_professionnelle), ''), 'INCONNU') as categorie_professionnelle,
        coalesce(nullif(trim(p.code_specialite), ''), 'INCONNU') as specialite
    from professionnels as p
    left join specialites as s
        on p.code_specialite = s.code_specialite
),

lignes_reservees as (
    select
        0 as professionnel_key,
        'INCONNU' as professionnel_sante_id,
        'INCONNU' as profession,
        'INCONNU' as categorie_professionnelle,
        'INCONNU' as specialite
    union all
    select
        -1 as professionnel_key,
        'NON_APPLICABLE' as professionnel_sante_id,
        'Non applicable' as profession,
        'Non applicable' as categorie_professionnelle,
        'Non applicable' as specialite
)

select * from professionnels_enrichis
union all
select * from lignes_reservees