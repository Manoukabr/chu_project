INSTALL encodings; LOAD encodings;

-- etablissement_sante
DESCRIBE SELECT * FROM read_csv(
  'data/sources/Etablissement de SANTE/etablissement_sante.csv',
  delim=';', encoding='utf-8', all_varchar=true, ignore_errors=true
);

SELECT count(*) AS nb_lignes_etablissement
FROM read_csv(
  'data/sources/Etablissement de SANTE/etablissement_sante.csv',
  delim=';', encoding='utf-8', all_varchar=true, ignore_errors=true
);

SELECT * FROM read_csv(
  'data/sources/Etablissement de SANTE/etablissement_sante.csv',
  delim=';', encoding='utf-8', all_varchar=true, ignore_errors=true
) LIMIT 5;

-- professionnel_sante
DESCRIBE SELECT * FROM read_csv(
  'data/sources/Etablissement de SANTE/professionnel_sante.csv',
  delim=';', encoding='utf-8', all_varchar=true, ignore_errors=true
);

SELECT count(*) AS nb_lignes_professionnel
FROM read_csv(
  'data/sources/Etablissement de SANTE/professionnel_sante.csv',
  delim=';', encoding='utf-8', all_varchar=true, ignore_errors=true
);

-- activite_professionnel_sante
DESCRIBE SELECT * FROM read_csv(
  'data/sources/Etablissement de SANTE/activite_professionnel_sante.csv',
  delim=';', encoding='CP1252', all_varchar=true
);

SELECT count(*) AS nb_lignes_activite
FROM read_csv(
  'data/sources/Etablissement de SANTE/activite_professionnel_sante.csv',
  delim=';', encoding='CP1252', all_varchar=true
);

-- Hospitalisations
DESCRIBE SELECT * FROM read_csv(
  'data/sources/Hospitalisation/Hospitalisations.csv',
  delim=';', encoding='utf-8', all_varchar=true, ignore_errors=true
);

SELECT count(*) AS nb_lignes_hospitalisations
FROM read_csv(
  'data/sources/Hospitalisation/Hospitalisations.csv',
  delim=';', encoding='utf-8', all_varchar=true, ignore_errors=true
);