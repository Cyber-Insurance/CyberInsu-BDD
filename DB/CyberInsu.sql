
\c cyber_insurance;


CREATE TABLE roles (
id_role SERIAL PRIMARY KEY,
status VARCHAR(50) NOT NULL UNIQUE
);


CREATE TABLE utilisateurs (
id_user SERIAL PRIMARY KEY,
email VARCHAR(255) NOT NULL UNIQUE,
password VARCHAR(255) NOT NULL,
mfa_enabled BOOLEAN DEFAULT FALSE,
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
id_role INT NOT NULL,
CONSTRAINT fk_user_role
FOREIGN KEY (id_role)
REFERENCES roles(id_role)
ON DELETE RESTRICT
);


CREATE TABLE entreprises (
id_company SERIAL PRIMARY KEY,
nom VARCHAR(255) NOT NULL,
secteur VARCHAR(100),
taille VARCHAR(50),
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


CREATE TABLE dossiers (
id_dossier SERIAL PRIMARY KEY,
status VARCHAR(50) DEFAULT 'draft',
date_creation TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
date_soumission TIMESTAMP,
id_company INT NOT NULL,
id_user INT NOT NULL,
CONSTRAINT fk_dossier_company
FOREIGN KEY (id_company)
REFERENCES entreprises(id_company)
ON DELETE CASCADE,
CONSTRAINT fk_dossier_user
FOREIGN KEY (id_user)
REFERENCES utilisateurs(id_user)
ON DELETE CASCADE
);



CREATE TABLE questionnaires (
id_questionnaire SERIAL PRIMARY KEY,
nom VARCHAR(255) NOT NULL,
version VARCHAR(50) NOT NULL
);



CREATE TABLE questions (
id_question SERIAL PRIMARY KEY,
texte TEXT NOT NULL,
type VARCHAR(50) NOT NULL,
categorie VARCHAR(100),
poids INT DEFAULT 1,
id_questionnaire INT NOT NULL,
CONSTRAINT fk_question_questionnaire
FOREIGN KEY (id_questionnaire)
REFERENCES questionnaires(id_questionnaire)
ON DELETE CASCADE
);



CREATE TABLE reponses (
id_reponse SERIAL PRIMARY KEY,
valeur TEXT,
score FLOAT DEFAULT 0,
id_question INT NOT NULL,
id_dossier INT NOT NULL,
CONSTRAINT fk_reponse_question
FOREIGN KEY (id_question)
REFERENCES questions(id_question)
ON DELETE CASCADE,
CONSTRAINT fk_reponse_dossier
FOREIGN KEY (id_dossier)
REFERENCES dossiers(id_dossier)
ON DELETE CASCADE
);



CREATE TABLE documents (
id_document SERIAL PRIMARY KEY,
type VARCHAR(100),
url TEXT NOT NULL,
uploaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
id_dossier INT NOT NULL,
CONSTRAINT fk_document_dossier
FOREIGN KEY (id_dossier)
REFERENCES dossiers(id_dossier)
ON DELETE CASCADE
);



CREATE TABLE analyses (
id_analyse SERIAL PRIMARY KEY,
resultat JSONB,
confidence FLOAT,
modele_utilise VARCHAR(100),
date_analyse TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
id_document INT NOT NULL,
CONSTRAINT fk_analyse_document
FOREIGN KEY (id_document)
REFERENCES documents(id_document)
ON DELETE CASCADE
);



CREATE TABLE scores (
id_score SERIAL PRIMARY KEY,
score_questionnaire FLOAT DEFAULT 0,
score_document FLOAT DEFAULT 0,
score_global FLOAT DEFAULT 0,
niveau_risque VARCHAR(50),
calculated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
id_dossier INT NOT NULL,
CONSTRAINT fk_score_dossier
FOREIGN KEY (id_dossier)
REFERENCES dossiers(id_dossier)
ON DELETE CASCADE
);



CREATE TABLE devis (
id_devis SERIAL PRIMARY KEY,
prime FLOAT NOT NULL,
status VARCHAR(50) DEFAULT 'draft',
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
id_score INT NOT NULL,
CONSTRAINT fk_devis_score
FOREIGN KEY (id_score)
REFERENCES scores(id_score)
ON DELETE CASCADE
);



INSERT INTO permissions (nom, description) VALUES
  ('voir_dossiers', 'Consulter la liste des dossiers'),
  ('creer_dossier', 'Créer un nouveau dossier'),
  ('modifier_dossier', 'Modifier un dossier existant'),
  ('voir_score', 'Consulter les scores de risque'),
  ('valider_devis', 'Valider ou rejeter un devis'),
  ('demander_devis', 'Soumettre une demande de devis'),
  ('upload_documents', 'Uploader des documents'),
  ('lancer_analyse', 'Déclencher une analyse IA'),
  ('gerer_utilisateurs', 'Créer/modifier/supprimer des utilisateurs'),
  ('gerer_roles', 'Gérer les rôles et permissions'),
  ('voir_dashboard', 'Accéder aux tableaux de bord')
ON CONFLICT (nom) DO NOTHING;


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




INSERT INTO roles (status)
VALUES
('admin'),
('assureur'),
('courtier');
