# OBRAIL-BDD — Base de données Cyber Insurance

Base de données PostgreSQL du projet **Cyber Insurance** — plateforme de génération automatisée de devis de cyber-assurance.

## Stack

- **PostgreSQL 15**
- **Docker & Docker Compose**

## Structure du projet

```
BDD/
├── DB/
│   └── CyberInsu.sql        # Script d'initialisation de la base
├── Dockerfile               # Image PostgreSQL custom
├── docker-compose.yml       # Orchestration du container
├── .env                     # Variables d'environnement (non versionné)
├── .env.example             # Modèle de configuration
└── .gitignore
```

## Schéma de la base

La base contient **14 tables** organisées autour des entités métier suivantes :

| Table | Description |
|---|---|
| `roles` | Rôles utilisateurs (admin, assureur, courtier) |
| `utilisateurs` | Comptes utilisateurs avec MFA |
| `permissions` | Permissions granulaires par action |
| `roles_permissions` | Association rôles ↔ permissions (RBAC) |
| `entreprises` | Entreprises clientes à assurer |
| `dossiers` | Dossiers de demande de couverture |
| `questionnaires` | Questionnaires de maturité cyber |
| `questions` | Questions dynamiques par questionnaire |
| `reponses` | Réponses soumises par les courtiers |
| `documents` | Preuves documentaires uploadées |
| `analyses` | Résultats d'analyse IA des documents |
| `scores` | Scores de risque calculés |
| `devis` | Propositions de devis générées |
| `audit_logs` | Journal de traçabilité des actions |

## Lancer la base de données

### Prérequis
- [Docker Desktop](https://www.docker.com/products/docker-desktop/) installé et démarré

### Installation

```bash
# 1. Cloner le repo
git clone https://github.com/<org>/OBRAIL-BDD.git
cd OBRAIL-BDD

# 2. Configurer les variables d'environnement
cp .env.example .env
# Éditer .env avec tes valeurs

# 3. Lancer le container
docker-compose up -d --build

# 4. Vérifier que la base est prête
docker exec -it cyber_postgres psql -U postgres -d cyber_insurance -c "\dt"
```

### Vérification

```bash
# Lister les tables
docker exec -it cyber_postgres psql -U postgres -d cyber_insurance -c "\dt"

# Se connecter en interactif
docker exec -it cyber_postgres psql -U postgres -d cyber_insurance
```

## Variables d'environnement

Copie `.env.example` en `.env` et remplis les valeurs :

```env
POSTGRES_DB=cyber_insurance
POSTGRES_USER=postgres
POSTGRES_PASSWORD=ton_mot_de_passe
```

## Connexion depuis le back-end

```env
DATABASE_URL=postgresql://postgres:ton_mot_de_passe@localhost:5433/cyber_insurance
```

> Le port exposé est **5433** (et non 5432) pour éviter les conflits avec une installation PostgreSQL locale.

## Arrêter / Réinitialiser

```bash
# Arrêter le container
docker-compose down

# Arrêter ET supprimer les données (reset complet)
docker-compose down -v
docker-compose up -d --build
```

## Réseau Docker

Le container rejoint le réseau `cyber_insurance_network` partagé avec les autres services (back-end, front-end).

```yaml
networks:
  cyber_network:
    name: cyber_insurance_network
    driver: bridge
```

## Auteur

Projet réalisé dans le cadre d'un stage — plateforme de cyber-assurance automatisée.
