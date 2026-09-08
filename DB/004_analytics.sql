-- Migration 004 : data mart "analytics" (Bloc 1 — ETL / modèle de données)
-- Schéma en étoile alimenté par le pipeline BACK-END/app/etl/ (run_etl.py).
-- Le DDL est également appliqué automatiquement par l'ETL (idempotent).

CREATE SCHEMA IF NOT EXISTS analytics;

-- Traçabilité des exécutions du pipeline
CREATE TABLE IF NOT EXISTS analytics.etl_runs (
  id_run          SERIAL PRIMARY KEY,
  started_at      TIMESTAMP NOT NULL,
  finished_at     TIMESTAMP,
  status          VARCHAR(20) NOT NULL DEFAULT 'running', -- running | success | partial | failed
  lignes_traitees INTEGER DEFAULT 0,
  sources         JSONB,           -- statut de chaque source (interne, grc, cisa_kev, nvd)
  rapport_qualite JSONB,           -- lignes / % manquants par table
  erreur          TEXT
);

-- ── Dimensions ──────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS analytics.dim_entreprise (
  id_company  INTEGER PRIMARY KEY,
  nom         VARCHAR(255),
  secteur     VARCHAR(100),        -- normalisé (minuscule, sans accent)
  taille      VARCHAR(50),
  created_at  TIMESTAMP
);

CREATE TABLE IF NOT EXISTS analytics.dim_question (
  id_question INTEGER PRIMARY KEY,
  texte       TEXT,
  type        VARCHAR(50),
  categorie   VARCHAR(100),
  section     VARCHAR(100),
  poids       INTEGER,
  inverse     BOOLEAN
);

CREATE TABLE IF NOT EXISTS analytics.dim_temps (
  date         DATE PRIMARY KEY,
  annee        INTEGER,
  trimestre    INTEGER,
  mois         INTEGER,
  jour         INTEGER,
  jour_semaine INTEGER
);

-- Exposition menaces par secteur (source Open Data : CISA KEV)
CREATE TABLE IF NOT EXISTS analytics.dim_secteur_menaces (
  secteur           VARCHAR(100) PRIMARY KEY,
  kev_matches       INTEGER,
  kev_recents_90j   INTEGER,
  indice_exposition FLOAT,         -- 0-100, normalisation min-max
  source_statut     VARCHAR(20),   -- live | cache | absent
  extracted_at      TIMESTAMP
);

-- ── Faits ───────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS analytics.fait_reponses (
  id_reponse    INTEGER PRIMARY KEY,
  id_dossier    INTEGER,
  id_company    INTEGER,
  secteur       VARCHAR(100),
  id_question   INTEGER,
  section       VARCHAR(100),
  valeur        TEXT,
  score         FLOAT,
  poids         INTEGER,
  score_pondere FLOAT
);

CREATE TABLE IF NOT EXISTS analytics.fait_dossiers (
  id_dossier             INTEGER PRIMARY KEY,
  id_company             INTEGER,
  secteur                VARCHAR(100),
  taille                 VARCHAR(50),
  statut                 VARCHAR(50),
  date_creation          TIMESTAMP,
  date_soumission        TIMESTAMP,
  delai_soumission_jours FLOAT,
  nb_reponses            INTEGER,
  completude_pct         FLOAT,
  nb_documents           INTEGER,
  nb_documents_grc       INTEGER,
  score_infrastructure   FLOAT,   -- variables d'entree du modele ML
  score_securite         FLOAT,
  score_gouvernance      FLOAT,
  score_incidents        FLOAT,
  indice_exposition      FLOAT,   -- Open Data CISA KEV, joint par secteur
  score_questionnaire    FLOAT,
  score_document         FLOAT,
  score_global           FLOAT,
  niveau_risque          VARCHAR(50),
  a_devis                BOOLEAN,
  prime                  FLOAT,
  statut_devis           VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS analytics.fait_devis (
  id_devis   INTEGER PRIMARY KEY,
  id_dossier INTEGER,
  prime      FLOAT,
  status     VARCHAR(50),
  created_at TIMESTAMP
);

-- Lignes brutes des exports GRC clients (hétérogènes → JSONB)
CREATE TABLE IF NOT EXISTS analytics.grc_exports (
  id          SERIAL PRIMARY KEY,
  id_dossier  INTEGER,
  source_file VARCHAR(255),
  row_data    JSONB
);
