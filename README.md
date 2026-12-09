# IntraVerse — L'intranet scolaire

> Projet de refonte d'un intranet pédagogique, réalisé par deux étudiants de Bachelor 3 de **La Plateforme_ Marseille**, issus des parcours Développement web et Logiciel.

**Statut :** en cours de conception et de développement
**Équipe :** Jean-Christophe GERACE et Loriana DIANO
**Année scolaire :** 2026–2027

## Sommaire

- [Présentation](#présentation)
- [Objectifs](#objectifs)
- [Profils utilisateurs et fonctionnalités](#profils-utilisateurs-et-fonctionnalités)
- [Stack technique](#stack-technique)
- [Architecture du projet](#architecture-du-projet)
- [Installation](#installation)
- [Environnement de développement](#environnement-de-développement)
- [Environnement standard](#environnement-standard)
- [Framework CSS maison](#framework-css-maison)
- [Commandes utiles](#commandes-utiles)
- [Conception et documentation](#conception-et-documentation)
- [Sécurité, erreurs et journalisation](#sécurité-erreurs-et-journalisation)
- [Workflow Git](#workflow-git)
- [Tests et CI/CD](#tests-et-cicd)
- [Avancement](#avancement)
- [Équipe](#équipe)
- [Cadre du projet](#cadre-du-projet)

## Présentation

**IntraVerse** a pour objectif de concevoir une alternative moderne, ergonomique et fiable à l'intranet scolaire existant.

La plateforme doit centraliser les informations pédagogiques et simplifier les échanges entre étudiants, formateurs et administrateurs.

Le projet est réalisé *from scratch*, avec une attention particulière portée à la qualité de l'architecture, à l'accessibilité des interfaces, à la sécurité et à la traçabilité des opérations.

## Objectifs

- Proposer une interface responsive et intuitive.
- Centraliser le suivi des projets, rendus et évaluations.
- Faciliter la gestion des promotions et des groupes.
- Mettre à disposition des outils de suivi pédagogique et d'assiduité.
- Sécuriser les accès selon les rôles et les permissions.
- Concevoir une API documentée et un système de journalisation structuré.
- Construire une architecture maintenable et évolutive.
- Mettre à disposition un environnement de développement reproductible.

## Profils utilisateurs et fonctionnalités

### Étudiant

- Consulter son tableau de bord, ses projets et leurs échéances.
- Déposer des rendus (liens GitHub, fichiers et commentaires).
- Consulter ses évaluations et les compétences validées.
- Créer des tickets d'assistance.

### Formateur

- Créer et modifier des briefs de projets.
- Suivre les rendus des étudiants par promotion.
- Évaluer les travaux et valider les compétences.
- Consulter les informations d'assiduité et de présence.
- Répondre aux tickets et assurer le suivi pédagogique.

### Administrateur / Staff

- Gérer les promotions et les années scolaires.
- Affecter les étudiants et les formateurs aux promotions.
- Superviser la plateforme et consulter les journaux système.

**Fonctionnalités complémentaires étudiées :** calendrier pédagogique, gestion des groupes, statistiques et notifications.

Leur périmètre définitif sera précisé dans le cahier des charges.

## Stack technique

| Domaine | Technologies |
| --- | --- |
| Frontend | HTML5 sémantique, CSS3, TypeScript 6.0.2 |
| Navigation | Router client-side maison |
| Styles | Framework CSS utilitaire maison |
| Typographie | Inter Variable |
| Compilation frontend | Node.js 24, TypeScript Compiler |
| Backend | Java 25 LTS, Spring Boot 4.2.0 |
| Gestion des dépendances | Maven Wrapper, npm |
| Persistance | PostgreSQL 18 |
| ORM | Spring Data JPA, Hibernate |
| Migrations | Flyway |
| Sécurité | Spring Security, OAuth2 Resource Server |
| Validation | Jakarta Bean Validation |
| Supervision | Spring Boot Actuator |
| API | REST, JSON |
| Serveur web | Nginx Alpine |
| Conteneurisation | Docker, Docker Compose |
| Conception | Merise, UML |
| Maquettage | Figma |
| Versionnement | Git, GitHub |

### Contraintes pédagogiques

- Aucun framework frontend externe tel que React, Vue ou Angular.
- Création d'un framework CSS utilitaire maison.
- Aucun recours à Tailwind CSS, PostCSS ou à un générateur de framework CSS.
- Respect des contraintes pédagogiques relatives à l'utilisation de l'intelligence artificielle.
- Développement et compréhension des mécanismes internes de l'application.

Node.js est utilisé comme environnement de compilation TypeScript pour le frontend. Le backend repose sur Java et Spring Boot.

## Architecture du projet

Le projet repose sur une séparation entre le frontend, le backend et la base de données.

    intra-ts/
    ├── .vscode/
    │   └── settings.json
    ├── backend/
    │   ├── src/
    │   └── Dockerfile
    ├── docs/
    ├── frontend/
    │   ├── public/
    │   │   └── asset/
    │   │       └── fonts/
    │   ├── src/
    │   │   ├── components/
    │   │   ├── data/
    │   │   ├── pages/
    │   │   ├── router/
    │   │   ├── scripts/
    │   │   ├── styles/
    │   │   ├── types/
    │   │   ├── utils/
    │   │   └── main.ts
    │   ├── dist/
    │   ├── index.html
    │   ├── package.json
    │   ├── package-lock.json
    │   ├── tsconfig.json
    │   ├── .dockerignore
    │   ├── Dockerfile
    │   ├── nginx.conf
    │   └── nginx.dev.conf
    ├── .env.example
    ├── .gitattributes
    ├── .gitignore
    ├── compose.yaml
    ├── compose.dev.yaml
    └── README.md

Le dossier `dist/` contient les fichiers JavaScript générés lors de la compilation TypeScript.

### Services Docker

| Service | Responsabilité |
| --- | --- |
| `frontend` | Servir les fichiers de l'application avec Nginx |
| `frontend-watch` | Compiler automatiquement le TypeScript en développement |
| `backend` | Exécuter l'application Spring Boot |
| `db` | Héberger la base de données PostgreSQL |

Le service `frontend-watch` est uniquement disponible dans l'environnement de développement.

### Architecture backend

Le backend repose sur Java 25 LTS et Spring Boot 4.2.0.

Les dépendances suivantes ont été intégrées afin de préparer
le développement de l'API REST.

| Dépendance | Responsabilité |
| --- | --- |
| Spring Web MVC | Création des endpoints REST |
| Spring Data JPA | Accès aux données et persistance |
| PostgreSQL Driver | Connexion à PostgreSQL |
| Flyway | Versionnement des migrations SQL |
| Spring Security | Authentification et contrôle des accès |
| OAuth2 Resource Server | Validation des jetons d'accès |
| Spring Validation | Validation des données entrantes |
| Spring Boot Actuator | Supervision et état de santé |
| Spring Boot DevTools | Assistance au développement |
| Spring Boot Test | Tests unitaires et d'intégration |

Le backend utilise une construction Docker multi-stage :

- Compilation avec Eclipse Temurin 25 JDK et Maven Wrapper.
- Génération d'une archive JAR.
- Exécution avec Eclipse Temurin 25 JRE.

Les dépendances sont installées, mais leur configuration
fonctionnelle sera réalisée progressivement.

## Installation

### Prérequis

- Git
- Docker Desktop ou Docker Engine
- Docker Compose v2
- Un éditeur de code, par exemple Visual Studio Code

Grâce à Docker, aucune installation locale de Node.js, Java ou PostgreSQL n'est nécessaire pour démarrer les services.

### 1. Récupérer le projet

Cloner le dépôt GitHub IntraVerse.

**Avec SSH :**

```bash
git clone git@github.com:LorianaD/intra-ts.git
```

**Avec HTTPS :**

```bash
git clone https://github.com/LorianaD/intra-ts.git
```

Accéder au dossier du projet :

```bash
cd intra-ts
```

Ouvrir le projet dans Visual Studio Code :

```bash
code .
```

L'accès au dépôt nécessite les autorisations GitHub appropriées.

### 2. Configurer les variables d'environnement

Créer un fichier `.env` à partir du fichier `.env.example`.

**Windows — CMD / Cmder :**

    copy .env.example .env

**macOS / Linux :**

    cp .env.example .env

Modifier le mot de passe PostgreSQL dans le fichier `.env`.

    POSTGRES_DB=intraverse
    POSTGRES_USER=intraverse
    POSTGRES_PASSWORD=change_me
    POSTGRES_PORT=5433

    BACKEND_PORT=8080
    FRONTEND_PORT=3000

La valeur `change_me` est un exemple et doit être remplacée.

**Important :** le fichier `.env` contient des informations propres à chaque environnement et ne doit jamais être versionné.

## Environnement de développement

L'environnement de développement combine les fichiers `compose.yaml` et `compose.dev.yaml`.

### Premier démarrage

    docker compose -f compose.yaml -f compose.dev.yaml up -d --build

### Démarrages suivants

    docker compose -f compose.yaml -f compose.dev.yaml up -d

### Vérifier les services

    docker compose -f compose.yaml -f compose.dev.yaml ps

### Accéder aux services

| Service | Adresse par défaut |
| --- | --- |
| Frontend | http://localhost:3000 |
| Backend | http://localhost:8080 |
| PostgreSQL | localhost:5433 |

Les ports exposés sont accessibles uniquement depuis la machine locale.

### Développement frontend

L'environnement de développement permet :

- La synchronisation des fichiers HTML, CSS et TypeScript.
- La compilation automatique des fichiers TypeScript.
- Le partage des fichiers JavaScript compilés avec Nginx.
- La désactivation du cache navigateur côté Nginx.
- L'isolation des dépendances Node.js dans un volume Docker.

Les modifications frontend ne nécessitent généralement pas de reconstruire l'image Docker.

Après une modification, actualiser la page dans le navigateur.

Le projet ne dispose pas actuellement d'un mécanisme de Hot Module Replacement (HMR).

### Compilation TypeScript

Le service `frontend-watch` installe les dépendances verrouillées avec `npm ci`, puis exécute le script `npm run dev`.

Pour consulter les logs de compilation :

    docker compose -f compose.yaml -f compose.dev.yaml logs -f frontend-watch

Pour lancer une compilation manuelle :

    docker compose -f compose.yaml -f compose.dev.yaml exec frontend-watch npm run build

TypeScript est configuré avec un système de polling afin de détecter les modifications des fichiers partagés avec Docker.

### Développement backend

Le backend repose sur Spring Boot et communique avec PostgreSQL via le réseau interne Docker.

Après une modification du code Java, reconstruire le service backend si nécessaire :

    docker compose -f compose.yaml -f compose.dev.yaml up -d --build backend

### Navigation frontend

L'application utilise un router client-side basé sur les fragments d'URL (hash routing).

Exemple :

    http://localhost:3000/#/dashboard

Les pages HTML sont chargées dynamiquement dans le conteneur principal de l'application.

### Arrêter l'environnement

    docker compose -f compose.yaml -f compose.dev.yaml down

Les données PostgreSQL sont conservées dans un volume Docker persistant.

## Environnement standard

Le fichier `compose.yaml` permet de démarrer les services sans le watcher TypeScript ni les montages de développement.

Avant de changer d'environnement, arrêter les services de développement.

    docker compose -f compose.yaml -f compose.dev.yaml down

Construire et démarrer les images :

    docker compose up -d --build

Arrêter les services :

    docker compose down

Cet environnement utilise les fichiers intégrés aux images Docker lors de leur construction.

Il constitue une base pour un futur environnement de production, mais ne représente pas encore un déploiement de production sécurisé.

## Framework CSS maison

Le frontend utilise un framework CSS utilitaire développé spécifiquement pour IntraVerse.

### Organisation

    styles/
    ├── base/
    │   ├── fonts.css
    │   ├── variables.css
    │   ├── reset.css
    │   └── typography.css
    ├── components/
    │   └── buttons.css
    ├── utilities/
    │   ├── colors.css
    │   ├── effects.css
    │   └── spacing.css
    └── main.css

### Responsabilités

| Fichier | Responsabilité |
| --- | --- |
| `fonts.css` | Chargement des polices locales |
| `variables.css` | Design tokens et thèmes |
| `reset.css` | Réinitialisation des styles navigateur |
| `typography.css` | Typographie et classes utilitaires |
| `colors.css` | Classes utilitaires de couleurs |
| `spacing.css` | Marges, espacements et paddings |
| `effects.css` | Effets visuels |
| `buttons.css` | Styles des boutons |
| `main.css` | Point d'entrée des styles |

### Design tokens

Les variables CSS permettent de centraliser les couleurs, les espacements, les rayons de bordure, les ombres et la typographie.

Exemple :

    :root {
      --color-primary: #0070E0;
      --space-4: 1rem;
      --radius-md: 0.75rem;
      --font-family: "Inter", Arial, sans-serif;
    }

### Typographie

La police Inter est hébergée localement.

Deux fichiers de police variable permettent de gérer les différentes graisses ainsi que les variantes normales et italiques.

La licence SIL Open Font License est conservée avec les ressources typographiques.

### Évolutions prévues

- Classes utilitaires de mise en page.
- Gestion responsive.
- Composants de formulaire.
- Badges.
- Composants de navigation.
- Composants du design system.
- Intégration progressive du thème sombre.

## Commandes utiles

Les commandes suivantes concernent l'environnement de développement.

| Action | Commande |
| --- | --- |
| Démarrer | `docker compose -f compose.yaml -f compose.dev.yaml up -d` |
| Construire et démarrer | `docker compose -f compose.yaml -f compose.dev.yaml up -d --build` |
| Arrêter | `docker compose -f compose.yaml -f compose.dev.yaml down` |
| État des services | `docker compose -f compose.yaml -f compose.dev.yaml ps` |
| Logs généraux | `docker compose -f compose.yaml -f compose.dev.yaml logs -f` |
| Logs frontend | `docker compose -f compose.yaml -f compose.dev.yaml logs -f frontend` |
| Logs TypeScript | `docker compose -f compose.yaml -f compose.dev.yaml logs -f frontend-watch` |
| Logs backend | `docker compose -f compose.yaml -f compose.dev.yaml logs -f backend` |
| Logs PostgreSQL | `docker compose -f compose.yaml -f compose.dev.yaml logs -f db` |

### Persistance des données

Le volume `postgres_data` permet de conserver les données PostgreSQL après l'arrêt ou la recréation des conteneurs.

**Attention :** la commande suivante supprime également les volumes associés au projet, notamment les données PostgreSQL.

    docker compose -f compose.yaml -f compose.dev.yaml down -v

Elle doit uniquement être utilisée lorsqu'une réinitialisation complète de l'environnement est souhaitée.

## Conception et documentation

La phase de conception comprend :

- Un cahier des charges fonctionnel et une matrice des permissions.
- Des personas, user stories, cas d'utilisation et parcours utilisateurs.
- La modélisation de la base de données : MCD, MLD et MPD.
- Des diagrammes UML (cas d'utilisation, classes, séquences).
- Des wireframes et maquettes responsive sur Figma.
- Un design system avec palette, typographie, espacements et composants.
- Un contrat d'API REST et une stratégie de gestion des erreurs.
- Une stratégie de journalisation structurée des événements serveur.

**Maquette Figma :** [Consulter le travail de maquettage](https://www.figma.com/design/IalIh1p4q5itmWyLPRXVHY/Maquette?node-id=0-1&m=dev)

### Documentation du projet

- [Documentation générale](docs/README.md)
- [Analyse fonctionnelle](docs/01-Analyse/README.md)
- [Conception technique](docs/02-Conception/README.md)

## Sécurité, erreurs et journalisation

La plateforme devra notamment prévoir :

- Une authentification et un contrôle d'accès selon les rôles.
- La validation des données reçues par l'API.
- Des messages d'erreur compréhensibles, sans divulgation de données sensibles.
- Des logs structurés comprenant la date, le niveau, l'identifiant de requête, la méthode, l'URL, le statut HTTP, la durée et, lorsque disponible, l'identifiant utilisateur.

### Codes HTTP

| Code | Signification |
| --- | --- |
| 200 | OK |
| 201 | Created |
| 204 | No Content |
| 400 | Bad Request |
| 401 | Unauthorized |
| 403 | Forbidden |
| 404 | Not Found |
| 409 | Conflict |
| 500 | Internal Server Error |

### Configuration des environnements

Les identifiants de connexion à PostgreSQL sont transmis aux conteneurs via des variables d'environnement.

Les services sont exposés sur l'interface locale `127.0.0.1`.

La configuration de production et les mécanismes d'authentification restent à finaliser.

## Workflow Git

Le projet utilise Git et GitHub pour le versionnement et la collaboration.

### Stratégie de branches proposée

| Branche | Utilisation |
| --- | --- |
| `main` | Version stable du projet |
| `feature/*` | Développement de fonctionnalités |
| `fix/*` | Correction d'anomalies |
| `docs/*` | Documentation |
| `chore/*` | Maintenance et configuration |

Les modifications devront être intégrées à la branche principale via des Pull Requests après vérification.

### Convention de commits

Le projet adopte une convention inspirée de Conventional Commits.

| Préfixe | Utilisation |
| --- | --- |
| `feat` | Nouvelle fonctionnalité |
| `fix` | Correction |
| `style` | Modifications des styles |
| `refactor` | Réorganisation du code |
| `docs` | Documentation |
| `test` | Tests |
| `build` | Compilation et dépendances |
| `ci` | Intégration continue |
| `chore` | Maintenance et configuration |

Exemples :

    feat: implement student dashboard
    fix: resolve navigation issue
    style: extend custom CSS framework
    docs: update installation guide
    build: configure Docker development environment

### Fins de ligne et formatage

Le fichier `.gitattributes` centralise les règles de normalisation des fins de ligne.

Les fichiers texte utilisent principalement le format LF afin de garantir la compatibilité entre Windows, macOS et Linux.

Le fichier `.vscode/settings.json` définit les préférences de formatage communes à l'équipe.

Avant chaque commit :

    git diff --cached --check

## Tests et CI/CD

La stratégie de tests et le pipeline d'intégration continue seront mis en place progressivement.

Les vérifications prévues comprennent :

- Validation de la compilation TypeScript.
- Tests du frontend.
- Tests unitaires du backend.
- Tests d'intégration.
- Vérification des fichiers Docker.
- Construction des images Docker.
- Vérification de la qualité du code.

La protection de la branche principale et les contrôles automatiques des Pull Requests restent à configurer.

## Avancement

| Étape | Statut |
| --- | --- |
| Analyse des besoins et des rôles | En cours |
| MCD et MLD | Réalisés, à valider |
| Cahier des charges et user stories | En cours |
| Maquettes Figma | Premiers écrans réalisés |
| MPD et script SQL | À finaliser |
| Initialisation Spring Boot | Réalisée |
| Configuration PostgreSQL | Réalisée |
| Infrastructure Docker | Réalisée |
| Environnement de développement | Opérationnel |
| Compilation automatique TypeScript | Opérationnelle |
| Router frontend | Première version fonctionnelle |
| Framework CSS maison | En cours |
| Intégration de la maquette | À poursuivre |
| Développement de l'API REST | À poursuivre |
| Tests et CI/CD | À configurer |
| Déploiement | À définir |

Ces statuts seront mis à jour au fil du projet.

## Équipe

Projet réalisé en binôme :

- **Jean-Christophe GERACE** — Bachelor 3 Logiciel (**B3 Log**) ; conception et développement.
- **Loriana DIANO** — Bachelor 3 Développement web (**B3 Web**) ; conception et développement.

**Établissement :** La Plateforme_ Marseille
**Année :** 2026–2027

## Cadre du projet

Projet pédagogique réalisé dans le cadre de la formation à **La Plateforme_**.

Le périmètre et les contraintes techniques sont définis dans les documents *IntraVerse — Introduction* et *IntraVerse — Étape 1 : Conception, CDC & Design System*.
