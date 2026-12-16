INSTALL encodings; LOAD encodings;

DESCRIBE SELECT * FROM read_csv(
  'data/sources/Satisfaction/ESATIS48H_MCO_recueil2017_donnees.csv',
  delim=';', encoding='CP1252', all_varchar=true
);

SELECT count(*) AS nb_lignes
FROM read_csv(
  'data/sources/Satisfaction/ESATIS48H_MCO_recueil2017_donnees.csv',
  delim=';', encoding='CP1252', all_varchar=true
);

SELECT * FROM read_csv(
  'data/sources/Satisfaction/ESATIS48H_MCO_recueil2017_donnees.csv',
  delim=';', encoding='CP1252', all_varchar=true
) LIMIT 5;

-- Lexique 2017
SELECT * FROM read_csv(
  'data/sources/Satisfaction/ESATIS48H_MCO_recueil2017_lexique.csv',
  delim=';', encoding='CP1252', all_varchar=true
);