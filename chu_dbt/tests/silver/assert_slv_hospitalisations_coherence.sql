{{ config(severity = 'warn') }}

select
    hospitalisation_id,
    patient_id,
    date_entree,
    duree_jours
from {{ ref('slv_hospitalisations') }}
where
    date_entree > current_date
    or (
        duree_jours is not null
        and (duree_jours < 0 or duree_jours > 3650)
    )