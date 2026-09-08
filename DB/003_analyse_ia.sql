-- Migration 003 : module d'analyse documentaire par IA générative (bloc E2).
--
-- La table `analyses` existait déjà (créée avec le schéma initial) mais n'était
-- pas exploitée. Cette migration lui ajoute le cycle de vie (status/erreur), la
-- volumétrie des appels (tokens, latence, fournisseur) et le score documentaire
-- dérivé, puis déclare les deux permissions du module.
--
-- ⚠️ SQLAlchemy auto-crée les TABLES manquantes au démarrage de l'API mais
-- n'ajoute pas de COLONNES à une table existante : cette migration doit être
-- jouée sur les bases déjà initialisées.

-- ─── Colonnes du module IA ──────────────────────────────────────────────────

ALTER TABLE analyses ADD COLUMN IF NOT EXISTS status         VARCHAR(20) NOT NULL DEFAULT 'en_attente';
ALTER TABLE analyses ADD COLUMN IF NOT EXISTS erreur         TEXT;
ALTER TABLE analyses ADD COLUMN IF NOT EXISTS provider       VARCHAR(50);
ALTER TABLE analyses ADD COLUMN IF NOT EXISTS latence_ms     FLOAT;
ALTER TABLE analyses ADD COLUMN IF NOT EXISTS tokens_entree  INTEGER;
ALTER TABLE analyses ADD COLUMN IF NOT EXISTS tokens_sortie  INTEGER;
ALTER TABLE analyses ADD COLUMN IF NOT EXISTS score_document FLOAT;

CREATE INDEX IF NOT EXISTS idx_analyses_document ON analyses (id_document);
CREATE INDEX IF NOT EXISTS idx_analyses_status   ON analyses (status);

-- ─── Permissions du module ──────────────────────────────────────────────────

INSERT INTO permissions (nom, description)
VALUES
  ('lancer_analyse',       'Déclencher l''analyse IA d''une preuve documentaire'),
  ('voir_recommandations', 'Consulter les résultats des analyses documentaires')
ON CONFLICT (nom) DO NOTHING;

-- admin (1) : les deux ; assureur (2) et client (4) : lecture seule ;
-- courtier (3) : déclenchement + lecture.
INSERT INTO roles_permissions (id_role, id_permission)
SELECT r.id_role, p.id_permission
FROM roles r
CROSS JOIN permissions p
WHERE (r.id_role = 1 AND p.nom IN ('lancer_analyse', 'voir_recommandations'))
   OR (r.id_role = 2 AND p.nom = 'voir_recommandations')
   OR (r.id_role = 3 AND p.nom IN ('lancer_analyse', 'voir_recommandations'))
   OR (r.id_role = 4 AND p.nom = 'voir_recommandations')
ON CONFLICT DO NOTHING;
