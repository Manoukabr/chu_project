-- Exploration de PostgreSQL chu_soins, en lecture seule.
-- Avant de lancer : dans PowerShell, définir $env:PGPASSWORD, puis ouvrir DuckDB depuis ce même terminal.
-- Ne jamais écrire le mot de passe dans ce fichier.

INSTALL postgres; LOAD postgres;

ATTACH IF NOT EXISTS 'dbname=chu_soins host=localhost port=5432 user=postgres'
  AS soins (TYPE postgres, READ_ONLY);

-- 1. Tables disponibles
SHOW ALL TABLES;

-- 2. Colonnes de toutes les tables (structure uniquement, aucune donnée)
SELECT table_name, ordinal_position, column_name, data_type
FROM information_schema.columns
WHERE table_catalog = 'soins' AND table_schema = 'public'
ORDER BY table_name, ordinal_position;

-- 3. Nombre de lignes par table
SELECT 'AAAA' AS table_name, count(*) AS nb_lignes FROM soins.public."AAAA"
UNION ALL SELECT 'Adher', count(*) FROM soins.public."Adher"
UNION ALL SELECT 'Consultation', count(*) FROM soins.public."Consultation"
UNION ALL SELECT 'Diagnostic', count(*) FROM soins.public."Diagnostic"
UNION ALL SELECT 'Laboratoire', count(*) FROM soins.public."Laboratoire"
UNION ALL SELECT 'Medicaments', count(*) FROM soins.public."Medicaments"
UNION ALL SELECT 'Mutuelle', count(*) FROM soins.public."Mutuelle"
UNION ALL SELECT 'Patient', count(*) FROM soins.public."Patient"
UNION ALL SELECT 'Prescription', count(*) FROM soins.public."Prescription"
UNION ALL SELECT 'Professionnel_de_sante', count(*) FROM soins.public."Professionnel_de_sante"
UNION ALL SELECT 'Salle', count(*) FROM soins.public."Salle"
UNION ALL SELECT 'Specialites', count(*) FROM soins.public."Specialites"
UNION ALL SELECT 'date', count(*) FROM soins.public."date";

-- 4. Aperçu d'une table de référence non nominative (codes et libellés de diagnostics)
SELECT * FROM soins.public."Diagnostic" LIMIT 5;

-- Pour les tables nominatives (Patient, Consultation, Prescription, Adher,
-- Professionnel_de_sante), faire seulement un DESCRIBE, jamais un SELECT *.
-- DESCRIBE soins.public."Patient";