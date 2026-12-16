select
    evenement_key,
    code_type_evenement,
    patient_key,
    etablissement_key,
    professionnel_key
from {{ ref('fct_evenement') }}
where
    (code_type_evenement <> 'CONSULTATION' and professionnel_key <> -1)
    or (code_type_evenement = 'DECES' and (etablissement_key <> -1 or patient_key <> -1))