with satisfaction_publiee as (
    select
        c.campagne_bk,
        c.dispositif,
        coalesce(f.annee_donnees, c.annee_donnees) as annee_donnees,
        ind.indicateur_key,
        ind.code_indicateur,
        ind.libelle_indicateur,
        ind.unite,
        ind.regle_agregation,
        r.code_region,
        r.libelle_region,
        f.valeur,
        f.nb_reponses
    from {{ ref('fct_satisfaction') }} as f
    inner join {{ ref('dim_campagne') }} as c
        on f.campagne_key = c.campagne_key
    inner join {{ ref('dim_indicateur') }} as ind
        on f.indicateur_key = ind.indicateur_key
    inner join {{ ref('dim_region') }} as r
        on f.region_key = r.region_key
    where f.statut_publication = 'PUBLIE'
      and f.valeur is not null
      and f.region_key not in (0, -1)
)

select
    campagne_bk,
    dispositif,
    annee_donnees,
    indicateur_key,
    code_indicateur,
    libelle_indicateur,
    unite,
    regle_agregation,
    code_region,
    libelle_region,
    count(*) as nb_etablissements_mesures,
    sum(nb_reponses) as total_reponses,
    round(avg(valeur), 2) as moyenne_simple,
    case
        when regle_agregation = 'SOMME' then round(sum(valeur), 2)
        else round(
            sum(valeur * coalesce(nb_reponses, 0)) / nullif(sum(coalesce(nb_reponses, 0)), 0),
            2
        )
    end as valeur_agregee
from satisfaction_publiee
group by
    campagne_bk,
    dispositif,
    annee_donnees,
    indicateur_key,
    code_indicateur,
    libelle_indicateur,
    unite,
    regle_agregation,
    code_region,
    libelle_region
