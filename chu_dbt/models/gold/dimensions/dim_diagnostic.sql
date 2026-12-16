with diagnostics as (
    select
        dense_rank() over (order by code_diagnostic) as diagnostic_key,
        code_diagnostic,
        libelle_diagnostic
    from {{ ref('slv_diagnostics') }}
),

lignes_reservees as (
    select
        0 as diagnostic_key,
        'INCONNU' as code_diagnostic,
        'Diagnostic inconnu' as libelle_diagnostic
    union all
    select
        -1 as diagnostic_key,
        'NON_APPLICABLE' as code_diagnostic,
        'Non applicable' as libelle_diagnostic
)

select * from diagnostics
union all
select * from lignes_reservees