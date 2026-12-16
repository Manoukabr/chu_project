select
    f.evenement_key,
    f.id_evenement_source,
    f.date_evenement,
    f.date_key,
    d.date_complete
from {{ ref('fct_evenement') }} as f
inner join {{ ref('dim_date') }} as d
    on f.date_key = d.date_key
where
    f.date_key not in (0, -1)
    and f.date_evenement is distinct from d.date_complete