INSTALL encodings; LOAD encodings;

DESCRIBE SELECT * FROM read_csv(
  'data/sources/DECES EN FRANCE/deces.csv',
  delim=',', encoding='CP1252', all_varchar=true
);

SELECT count(*) AS nb_lignes_deces
FROM read_csv(
  'data/sources/DECES EN FRANCE/deces.csv',
  delim=',', encoding='CP1252', all_varchar=true
);