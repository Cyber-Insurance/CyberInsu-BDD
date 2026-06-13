-- Migration 002 : Questionnaire dynamique intelligent
-- Ajoute les colonnes de conditions, d'ordre et de section à la table questions

ALTER TABLE questions
    ADD COLUMN IF NOT EXISTS condition     JSONB,
    ADD COLUMN IF NOT EXISTS ordre         INTEGER NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS section       VARCHAR(100) NOT NULL DEFAULT 'general';

-- Affecter les sections existantes à partir de la catégorie
UPDATE questions SET section = 'profil'
    WHERE LOWER(categorie) LIKE '%profil%'
       OR LOWER(categorie) LIKE '%entreprise%'
       OR LOWER(categorie) LIKE '%activit%';

UPDATE questions SET section = 'infrastructure'
    WHERE LOWER(categorie) LIKE '%infra%'
       OR LOWER(categorie) LIKE '%syst%me%'
       OR LOWER(categorie) LIKE '%r%seau%'
       OR LOWER(categorie) LIKE '%cloud%'
       OR LOWER(categorie) LIKE '%si%';

UPDATE questions SET section = 'securite'
    WHERE LOWER(categorie) LIKE '%s%curit%'
       OR LOWER(categorie) LIKE '%technique%'
       OR LOWER(categorie) LIKE '%mot de passe%'
       OR LOWER(categorie) LIKE '%authentif%'
       OR LOWER(categorie) LIKE '%chiffr%';

UPDATE questions SET section = 'gouvernance'
    WHERE LOWER(categorie) LIKE '%gouvernance%'
       OR LOWER(categorie) LIKE '%conformit%'
       OR LOWER(categorie) LIKE '%politique%'
       OR LOWER(categorie) LIKE '%rgpd%'
       OR LOWER(categorie) LIKE '%sensibilis%';

UPDATE questions SET section = 'incidents'
    WHERE LOWER(categorie) LIKE '%incident%'
       OR LOWER(categorie) LIKE '%attaque%'
       OR LOWER(categorie) LIKE '%sinistre%'
       OR LOWER(categorie) LIKE '%ransomware%'
       OR LOWER(categorie) LIKE '%pca%'
       OR LOWER(categorie) LIKE '%pra%';

-- Mettre à jour l'ordre pour refléter les sections (profil en premier)
UPDATE questions SET ordre = 10 WHERE section = 'profil';
UPDATE questions SET ordre = 20 WHERE section = 'infrastructure';
UPDATE questions SET ordre = 30 WHERE section = 'securite';
UPDATE questions SET ordre = 40 WHERE section = 'gouvernance';
UPDATE questions SET ordre = 50 WHERE section = 'incidents';

-- Exemples de conditions sectorielles (à adapter selon les questions réelles)
-- UPDATE questions SET condition = '{"type":"secteur_in","values":["Santé","Pharmacie"]}'
--     WHERE LOWER(texte) LIKE '%dmp%' OR LOWER(texte) LIKE '%héberg%dato%santé%';
-- UPDATE questions SET condition = '{"type":"secteur_in","values":["Finance","Banque","Assurance"]}'
--     WHERE LOWER(texte) LIKE '%pci-dss%' OR LOWER(texte) LIKE '%swift%';
