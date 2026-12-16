with types_evenement as (
    select
        1 as type_evenement_key,
        'CONSULTATION' as code_type_evenement,
        'Consultation' as libelle_type_evenement
    union all
    select
        2 as type_evenement_key,
        'HOSPITALISATION' as code_type_evenement,
        'Hospitalisation' as libelle_type_evenement
    union all
    select
        3 as type_evenement_key,
        'DECES' as code_type_evenement,
        'Décès' as libelle_type_evenement
)

select *
from types_evenement