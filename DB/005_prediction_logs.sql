-- Migration 005 : traçabilité des prédictions du modèle ML de scoring
-- (surveillance : dérive des classes, latence, taux d'erreur).
-- La table est aussi auto-créée par SQLAlchemy au démarrage de l'API.

CREATE TABLE IF NOT EXISTS prediction_logs (
  id_prediction  SERIAL PRIMARY KEY,
  id_dossier     INTEGER REFERENCES dossiers(id_dossier),
  entree         JSONB,           -- features envoyées au modèle
  classe_predite VARCHAR(50),
  probabilites   JSONB,
  latence_ms     FLOAT,
  modele         VARCHAR(100),
  created_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
