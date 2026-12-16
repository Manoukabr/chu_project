INSTALL encodings; LOAD encodings;

-- e-Satis 48h MCO 2019
DESCRIBE SELECT * FROM read_csv(
  'data/sources/Satisfaction/2019/resultats-esatis48h-mco-open-data-2019.csv',
  delim=';', encoding='CP1252', all_varchar=true
);

SELECT count(*) AS nb_lignes_esatis48h_2019
FROM read_csv(
  'data/sources/Satisfaction/2019/resultats-esatis48h-mco-open-data-2019.csv',
  delim=';', encoding='CP1252', all_varchar=true
);

SELECT * FROM read_csv(
  'data/sources/Satisfaction/2019/resultats-esatis48h-mco-open-data-2019.csv',
  delim=';', encoding='CP1252', all_varchar=true
) LIMIT 5;

-- Lexique 48h 2019
SELECT * FROM read_csv(
  'data/sources/Satisfaction/2019/lexique-esatis48h-mco-open-data-2019.csv',
  delim=';', encoding='CP1252', all_varchar=true
);

-- e-Satis chirurgie ambulatoire (CA) 2019
DESCRIBE SELECT * FROM read_csv(
  'data/sources/Satisfaction/2019/resultats-esatisca-mco-open-data-2019.csv',
  delim=';', encoding='CP1252', all_varchar=true
);

SELECT count(*) AS nb_lignes_esatisca_2019
FROM read_csv(
  'data/sources/Satisfaction/2019/resultats-esatisca-mco-open-data-2019.csv',
  delim=';', encoding='CP1252', all_varchar=true
);

-- Lexique CA 2019
SELECT * FROM read_csv(
  'data/sources/Satisfaction/2019/lexique-esatisca-mco-open-data-2019.csv',
  delim=';', encoding='CP1252', all_varchar=true
);