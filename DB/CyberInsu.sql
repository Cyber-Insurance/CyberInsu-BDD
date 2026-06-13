
\c cyber_insurance;


-- ── TABLES ───────────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS roles (
  id_role SERIAL PRIMARY KEY,
  status VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS permissions (
  id_permission SERIAL PRIMARY KEY,
  nom VARCHAR(100) UNIQUE NOT NULL,
  description TEXT
);

CREATE TABLE IF NOT EXISTS roles_permissions (
  id_role INTEGER REFERENCES roles(id_role) ON DELETE CASCADE,
  id_permission INTEGER REFERENCES permissions(id_permission) ON DELETE CASCADE,
  PRIMARY KEY (id_role, id_permission)
);

CREATE TABLE IF NOT EXISTS utilisateurs (
  id_user SERIAL PRIMARY KEY,
  email VARCHAR(255) NOT NULL UNIQUE,
  password VARCHAR(255) NOT NULL,
  mfa_enabled BOOLEAN DEFAULT FALSE,
  mfa_secret VARCHAR(255),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  id_role INT NOT NULL,
  CONSTRAINT fk_user_role FOREIGN KEY (id_role) REFERENCES roles(id_role) ON DELETE RESTRICT
);

CREATE TABLE IF NOT EXISTS entreprises (
  id_company SERIAL PRIMARY KEY,
  nom VARCHAR(255) NOT NULL,
  secteur VARCHAR(100),
  taille VARCHAR(50),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS dossiers (
  id_dossier SERIAL PRIMARY KEY,
  status VARCHAR(50) DEFAULT 'draft',
  date_creation TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  date_soumission TIMESTAMP,
  id_company INT NOT NULL,
  id_user INT NOT NULL,
  id_client INT,
  CONSTRAINT fk_dossier_company FOREIGN KEY (id_company) REFERENCES entreprises(id_company) ON DELETE CASCADE,
  CONSTRAINT fk_dossier_user FOREIGN KEY (id_user) REFERENCES utilisateurs(id_user) ON DELETE CASCADE,
  CONSTRAINT fk_dossier_client FOREIGN KEY (id_client) REFERENCES utilisateurs(id_user) ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS questionnaires (
  id_questionnaire SERIAL PRIMARY KEY,
  nom VARCHAR(255) NOT NULL,
  version VARCHAR(50) NOT NULL
);

CREATE TABLE IF NOT EXISTS questions (
  id_question SERIAL PRIMARY KEY,
  texte TEXT NOT NULL,
  type VARCHAR(50) NOT NULL,
  categorie VARCHAR(100),
  poids INT DEFAULT 1,
  options JSONB,
  inverse BOOLEAN DEFAULT FALSE,
  ordre INT DEFAULT 0,
  section VARCHAR(100) DEFAULT 'general',
  condition JSONB,
  id_questionnaire INT NOT NULL,
  CONSTRAINT fk_question_questionnaire FOREIGN KEY (id_questionnaire) REFERENCES questionnaires(id_questionnaire) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS reponses (
  id_reponse SERIAL PRIMARY KEY,
  valeur TEXT,
  score FLOAT DEFAULT 0,
  id_question INT NOT NULL,
  id_dossier INT NOT NULL,
  CONSTRAINT fk_reponse_question FOREIGN KEY (id_question) REFERENCES questions(id_question) ON DELETE CASCADE,
  CONSTRAINT fk_reponse_dossier FOREIGN KEY (id_dossier) REFERENCES dossiers(id_dossier) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS documents (
  id_document SERIAL PRIMARY KEY,
  nom VARCHAR(255),
  type VARCHAR(100),
  url TEXT NOT NULL,
  taille_ko INT,
  uploaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  id_dossier INT NOT NULL,
  CONSTRAINT fk_document_dossier FOREIGN KEY (id_dossier) REFERENCES dossiers(id_dossier) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS analyses (
  id_analyse SERIAL PRIMARY KEY,
  resultat JSONB,
  confidence FLOAT,
  modele_utilise VARCHAR(100),
  date_analyse TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  id_document INT NOT NULL,
  CONSTRAINT fk_analyse_document FOREIGN KEY (id_document) REFERENCES documents(id_document) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS scores (
  id_score SERIAL PRIMARY KEY,
  score_questionnaire FLOAT DEFAULT 0,
  score_document FLOAT DEFAULT 0,
  score_global FLOAT DEFAULT 0,
  niveau_risque VARCHAR(50),
  calculated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  id_dossier INT NOT NULL,
  CONSTRAINT fk_score_dossier FOREIGN KEY (id_dossier) REFERENCES dossiers(id_dossier) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS devis (
  id_devis SERIAL PRIMARY KEY,
  prime FLOAT NOT NULL,
  status VARCHAR(50) DEFAULT 'en_attente',
  motif TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  id_score INT NOT NULL,
  CONSTRAINT fk_devis_score FOREIGN KEY (id_score) REFERENCES scores(id_score) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS audit_logs (
  id_log SERIAL PRIMARY KEY,
  id_user INTEGER REFERENCES utilisateurs(id_user) ON DELETE SET NULL,
  action VARCHAR(100) NOT NULL,
  table_cible VARCHAR(50),
  id_cible INTEGER,
  details JSONB,
  ip_address VARCHAR(45),
  created_at TIMESTAMP DEFAULT NOW()
);


-- ── SEED: rôles ───────────────────────────────────────────────────────────

INSERT INTO roles (status) VALUES
  ('admin'),
  ('assureur'),
  ('courtier'),
  ('client')
ON CONFLICT (status) DO NOTHING;


-- ── SEED: permissions ─────────────────────────────────────────────────────

INSERT INTO permissions (nom, description) VALUES
  ('voir_dossiers',         'Consulter la liste des dossiers'),
  ('creer_dossier',         'Créer un nouveau dossier'),
  ('modifier_dossier',      'Modifier un dossier existant'),
  ('voir_score',            'Consulter les scores de risque'),
  ('valider_devis',         'Valider ou rejeter un devis'),
  ('demander_devis',        'Soumettre une demande de devis'),
  ('upload_documents',      'Uploader des documents'),
  ('lancer_analyse',        'Déclencher une analyse IA'),
  ('remplir_questionnaire', 'Remplir le questionnaire de risque'),
  ('gerer_utilisateurs',    'Créer/modifier/supprimer des utilisateurs'),
  ('gerer_roles',           'Gérer les rôles et permissions'),
  ('voir_dashboard',        'Accéder aux tableaux de bord'),
  ('voir_recommandations',  'Consulter les recommandations IA'),
  ('suivre_dossier',        'Suivre l''avancement d''un dossier'),
  ('inviter_client',        'Inviter un client sur la plateforme')
ON CONFLICT (nom) DO NOTHING;


-- ── SEED: rôles ↔ permissions ─────────────────────────────────────────────

-- admin (id=1) : toutes les permissions
INSERT INTO roles_permissions (id_role, id_permission)
SELECT 1, id_permission FROM permissions
ON CONFLICT DO NOTHING;

-- assureur (id=2) : consultation + validation devis
INSERT INTO roles_permissions (id_role, id_permission)
SELECT 2, id_permission FROM permissions
WHERE nom IN (
  'voir_dossiers', 'voir_score', 'valider_devis', 'voir_dashboard', 'voir_recommandations'
)
ON CONFLICT DO NOTHING;

-- courtier (id=3) : gestion dossiers clients
INSERT INTO roles_permissions (id_role, id_permission)
SELECT 3, id_permission FROM permissions
WHERE nom IN (
  'voir_dossiers', 'creer_dossier', 'modifier_dossier',
  'demander_devis', 'upload_documents', 'lancer_analyse',
  'voir_score', 'voir_dashboard', 'suivre_dossier', 'inviter_client'
)
ON CONFLICT DO NOTHING;

-- client (id=4) : remplir questionnaire et upload uniquement
INSERT INTO roles_permissions (id_role, id_permission)
SELECT 4, id_permission FROM permissions
WHERE nom IN (
  'remplir_questionnaire', 'upload_documents', 'suivre_dossier', 'demander_devis'
)
ON CONFLICT DO NOTHING;


-- ── SEED: questionnaire de base ───────────────────────────────────────────

INSERT INTO questionnaires (nom, version) VALUES
  ('Questionnaire de risque cyber', '1.0')
ON CONFLICT DO NOTHING;

INSERT INTO questions (texte, type, categorie, poids, inverse, ordre, section, id_questionnaire) VALUES
  ('Avez-vous une politique de sécurité informatique documentée ?',  'boolean',        'Gouvernance', 3, FALSE, 1,  'gouvernance', 1),
  ('Un responsable sécurité (RSSI) est-il désigné ?',                'boolean',        'Gouvernance', 2, FALSE, 2,  'gouvernance', 1),
  ('Avez-vous subi une cyberattaque ces 3 dernières années ?',       'boolean',        'Historique',  3, TRUE,  3,  'incidents',   1),
  ('Évaluez votre maturité en gestion des identités et accès (IAM) :', 'scale',        'Technique',   3, FALSE, 4,  'securite',    1),
  ('Évaluez votre niveau de protection des endpoints :',             'scale',          'Technique',   2, FALSE, 5,  'securite',    1),
  ('Disposez-vous d''un plan de continuité d''activité (PCA/PRI) ?', 'boolean',        'Résilience',  3, FALSE, 6,  'gouvernance', 1),
  ('Quelle est la fréquence de vos sauvegardes ?',                   'choix_multiple', 'Résilience',  2, FALSE, 7,  'infrastructure', 1),
  ('Évaluez le niveau de sensibilisation cyber de vos employés :',   'scale',          'Humain',      2, FALSE, 8,  'gouvernance', 1),
  ('Avez-vous un processus de gestion des correctifs (patch management) ?', 'boolean', 'Technique',   3, FALSE, 9,  'securite',    1),
  ('Vos données sensibles sont-elles chiffrées au repos et en transit ?',   'boolean', 'Données',     3, FALSE, 10, 'securite',    1)
ON CONFLICT DO NOTHING;

UPDATE questions
SET options = '["Jamais", "Mensuelle", "Hebdomadaire", "Quotidienne", "Continue"]'::jsonb
WHERE texte = 'Quelle est la fréquence de vos sauvegardes ?';
