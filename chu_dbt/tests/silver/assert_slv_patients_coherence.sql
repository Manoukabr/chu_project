{{ config(severity = 'warn') }}

select
    patient_id,
    date_reference,
    age
from {{ ref('slv_patients') }}
where
    date_reference > current_date
    or (
        age is not null
        and (age < 0 or age > 130)
    )