with source as (
    select * from {{ source('bronze_postgres', 'adher') }}
),

cleaned as (
    select distinct
        nullif(trim("Id_patient"), '') as patient_id,
        nullif(trim("Id_mut"), '') as mutuelle_id
    from source
)

select
    patient_id,
    mutuelle_id
from cleaned
where patient_id is not null
  and mutuelle_id is not null