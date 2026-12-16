{{ config(severity = 'warn') }}

select
    numero_acte_deces,
    date_naissance,
    date_deces
from {{ ref('slv_deces') }}
where
    date_deces > current_date
    or (
        date_naissance is not null
        and date_deces is not null
        and date_deces < date_naissance
    )