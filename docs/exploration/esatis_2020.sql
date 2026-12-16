INSTALL excel; LOAD excel;

-- e-Satis 48h MCO 2020
DESCRIBE SELECT * FROM read_xlsx(
  'data/sources/Satisfaction/2020/resultats-esatis48h-mco-open-data-2020.xlsx',
  all_varchar=true
);

SELECT count(*) AS nb_lignes_esatis48h_2020
FROM read_xlsx(
  'data/sources/Satisfaction/2020/resultats-esatis48h-mco-open-data-2020.xlsx',
  all_varchar=true
);

SELECT * FROM read_xlsx(
  'data/sources/Satisfaction/2020/resultats-esatis48h-mco-open-data-2020.xlsx',
  all_varchar=true
) LIMIT 5;

-- Lexique 48h 2020
SELECT * FROM read_xlsx(
  'data/sources/Satisfaction/2020/lexique-esatis48h-mco-open-data-2020.xlsx',
  all_varchar=true
);

-- e-Satis chirurgie ambulatoire (CA) 2020
DESCRIBE SELECT * FROM read_xlsx(
  'data/sources/Satisfaction/2020/resultats-esatisca-mco-open-data-2020.xlsx',
  all_varchar=true
);

SELECT count(*) AS nb_lignes_esatisca_2020
FROM read_xlsx(
  'data/sources/Satisfaction/2020/resultats-esatisca-mco-open-data-2020.xlsx',
  all_varchar=true
);

-- Lexique CA 2020
SELECT * FROM read_xlsx(
  'data/sources/Satisfaction/2020/lexique-esatisca-mco-open-data-2020.xlsx',
  all_varchar=true
);