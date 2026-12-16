select
    satisfaction_key,
    satisfaction_bk,
    statut_publication,
    valeur,
    nb_reponses
from {{ ref('fct_satisfaction') }}
where
    upper(coalesce(statut_publication, '')) not in ('PUBLIE', 'PUBLIÉ')
    and (valeur is not null or nb_reponses is not null)
