with source as (
    select * from {{ source('bronze_postgres', 'prescription') }}
),

cleaned as (
    select distinct
        nullif(trim("Num_consultation"), '') as consultation_id,
        nullif(trim("Code_CIS"), '') as code_cis
    from source
)

select
    consultation_id,
    code_cis
from cleaned
where consultation_id is not null
  and code_cis is not null