with regions_reference as (
    select 1 as region_key, '01' as code_region, 'Guadeloupe' as libelle_region, 'France' as pays
    union all select 2, '02', 'Martinique', 'France'
    union all select 3, '03', 'Guyane', 'France'
    union all select 4, '04', 'La Réunion', 'France'
    union all select 6, '06', 'Mayotte', 'France'
    union all select 11, '11', 'Île-de-France', 'France'
    union all select 24, '24', 'Centre-Val de Loire', 'France'
    union all select 27, '27', 'Bourgogne-Franche-Comté', 'France'
    union all select 28, '28', 'Normandie', 'France'
    union all select 32, '32', 'Hauts-de-France', 'France'
    union all select 44, '44', 'Grand Est', 'France'
    union all select 52, '52', 'Pays de la Loire', 'France'
    union all select 53, '53', 'Bretagne', 'France'
    union all select 75, '75', 'Nouvelle-Aquitaine', 'France'
    union all select 76, '76', 'Occitanie', 'France'
    union all select 84, '84', 'Auvergne-Rhône-Alpes', 'France'
    union all select 93, '93', 'Provence-Alpes-Côte d''Azur', 'France'
    union all select 94, '94', 'Corse', 'France'
    union all select 98, '98', 'Collectivités d''outre-mer', 'France'
    union all select 99, '99', 'Étranger', 'Étranger'
),

lignes_reservees as (
    select
        0 as region_key,
        '00' as code_region,
        'Région inconnue' as libelle_region,
        'Inconnu' as pays
    union all
    select
        -1 as region_key,
        '-1' as code_region,
        'Non applicable' as libelle_region,
        'Non applicable' as pays
)

select * from regions_reference
union all
select * from lignes_reservees