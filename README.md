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
- [Environnement de test PostgreSQL](#environnement-de-test-postgresql)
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
    ├── .github/
    │   └── workflows/
    │       ├── ci.yml
    │       ├── backend-ci.yml
    │       ├── db-ci.yml
    │       └── frontend-ci.yml
    ├── .vscode/
    │   └── settings.json
    ├── backend/
    │   ├── src/
    │   │   ├── main/
    │   │   └── test/
    │   ├── pom.xml
    │   ├── mvnw
    │   ├── mvnw.cmd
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
    ├── compose.test.yaml
    └── README.md

Le dossier `dist/` contient les fichiers JavaScript générés lors de la compilation TypeScript.

### Services Docker

| Service | Responsabilité |
| --- | --- |
| `frontend` | Servir les fichiers de l'application avec Nginx |
| `frontend-watch` | Compiler automatiquement le TypeScript en développement |
| `backend` | Exécuter l'application Spring Boot |
| `db` | Héberger la base de données PostgreSQL de l’application |
| `db-test` | Héberger la base PostgreSQL isolée destinée aux tests |

Le service `frontend-watch` est uniquement disponible dans l'environnement de développement. Le service `db-test` est défini séparément dans `compose.test.yaml`.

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

Les dépendances sont installées. La migration Flyway V1 du module 01 (utilisateurs et rôles) est intégrée à la branche principale. La migration V2 du module 02 (organisation scolaire) est encore en cours de développement sur une branche dédiée et n'est pas intégrée à main. Le reste de la configuration fonctionnelle évolue avec le développement.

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

Créer un fichier `.env` à partir du fichier `.env.example` à la racine du dépôt. Si un fichier `.env` existe déjà, le compléter sans l’écraser.

**Windows — CMD / Cmder :**

```bat
copy .env.example .env
```

**Windows — PowerShell :**

```powershell
Copy-Item .env.example .env
```

**macOS / Linux :**

```bash
cp .env.example .env
```

Modifier le mot de passe PostgreSQL dans le fichier `.env`.

    POSTGRES_DB=intraverse
    POSTGRES_USER=intraverse
    POSTGRES_PASSWORD=change_me
    POSTGRES_PORT=5433

    BACKEND_PORT=8080
    FRONTEND_PORT=3000

La valeur `change_me` est un exemple et doit être remplacée.

Si le service pgAdmin est disponible dans la version de `compose.dev.yaml` utilisée et que les variables suivantes ne figurent pas encore dans les fichiers d'environnement, les ajouter avec un mot de passe local personnalisé :

```dotenv
PGADMIN_EMAIL=admin@intraverse.local
PGADMIN_PASSWORD=change_me
PGADMIN_PORT=5050
```

Le mot de passe pgAdmin doit également être remplacé. Ne jamais copier les identifiants réels dans le fichier `.env.example`. pgAdmin est facultatif pour les tests PostgreSQL.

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

### Démarrer PostgreSQL seul

Depuis la racine du dépôt, après avoir configuré le fichier `.env` :

```bash
docker compose up -d db
docker compose ps db
```

Consulter les logs :

```bash
docker compose logs -f db
```

Ouvrir une session SQL dans le conteneur (adapter les valeurs si elles ont été modifiées dans `.env`) :

```bash
docker compose exec db psql -U intraverse -d intraverse
```

Quelques commandes PostgreSQL utiles dans `psql` :

| Commande | Description |
| --- | --- |
| `\l` | Lister les bases de données |
| `\dt` | Lister les tables visibles |
| `\d nom_table` | Décrire une table |
| `SELECT version();` | Afficher la version de PostgreSQL |
| `SELECT * FROM flyway_schema_history ORDER BY installed_rank;` | Consulter les migrations après leur exécution |
| `\q` | Quitter psql |

### Administration graphique avec pgAdmin (si disponible)

Le service pgAdmin, lorsqu'il est intégré à `compose.dev.yaml`, est accessible à l'adresse http://localhost:5050 après avoir configuré ses variables dans `.env`.

```bash
docker compose -f compose.yaml -f compose.dev.yaml up -d pgadmin
```

Pour enregistrer PostgreSQL dans pgAdmin, utiliser le nom du service Docker `db`, le port interne `5432`, la base et les identifiants renseignés dans `.env`. Le port `5433` est réservé à la connexion depuis la machine hôte, pas entre les conteneurs.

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

## Environnement de test PostgreSQL

Le fichier `compose.test.yaml` définit un environnement indépendant de la base de développement. Les données de test sont stockées temporairement en mémoire et ne sont pas conservées après l'arrêt du conteneur.

| Paramètre | Valeur |
| --- | --- |
| Service Docker | `db-test` |
| Conteneur | `intraverse-db-test` |
| Base de données | `intraverse_test` |
| Utilisateur | `intraverse_test` |
| Mot de passe de test | `intraverse_test` |
| Adresse hôte | `127.0.0.1:5434` |
| Port interne | `5432` |

Ces identifiants sont réservés au conteneur local de test et ne doivent pas être utilisés dans un environnement réel. Le fichier `.env` de développement n'est pas nécessaire pour cette configuration autonome.

### Démarrer et vérifier la base de test

Depuis la racine du projet :

```bash
docker compose -f compose.test.yaml up -d --wait
docker compose -f compose.test.yaml ps
```

Ouvrir une session SQL dans le conteneur de test :

```bash
docker compose -f compose.test.yaml exec db-test psql -U intraverse_test -d intraverse_test
```

### Exécuter le test des migrations Flyway

Pour exécuter Maven directement sur la machine hôte, installer un JDK Java 25. Maven Wrapper est fourni par le dépôt.

**Windows — CMD / Cmder :**

```bat
cd backend
mvnw.cmd clean -Dtest=DatabaseMigrationIT test
cd ..
```

**Windows — PowerShell :**

```powershell
cd backend
.\mvnw.cmd clean -Dtest=DatabaseMigrationIT test
cd ..
```

**macOS / Linux :**

```bash
cd backend
./mvnw clean -Dtest=DatabaseMigrationIT test
cd ..
```

Si le script Unix n'est pas exécutable, lancer `chmod +x mvnw` depuis le dossier backend.

La commande Maven commence par `clean` pour supprimer les fichiers générés lors de compilations précédentes, notamment les anciennes migrations éventuellement conservées dans `target/` après un changement de branche. Le test applique et valide les migrations présentes dans les sources de la branche courante sur PostgreSQL et vérifie qu'aucune migration ne reste en attente. Il ne valide pas encore les règles métier ni les opérations des repositories.

### Arrêter la base de test

Depuis la racine du dépôt :

```bash
docker compose -f compose.test.yaml down
```

Cette commande arrête et supprime le conteneur de test et son réseau. Les données temporaires sont perdues. La base de développement reste indépendante.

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
| Démarrer PostgreSQL seul | `docker compose up -d db` |
| Accéder à PostgreSQL | `docker compose exec db psql -U intraverse -d intraverse` |
| Démarrer la base de test | `docker compose -f compose.test.yaml up -d --wait` |
| Vérifier la base de test | `docker compose -f compose.test.yaml ps` |
| Logs PostgreSQL test | `docker compose -f compose.test.yaml logs -f db-test` |
| Arrêter la base de test | `docker compose -f compose.test.yaml down` |

Pour reconstruire uniquement le backend, utiliser `docker compose -f compose.yaml -f compose.dev.yaml up -d --build backend`. Les commandes Docker sont à lancer depuis la racine du dépôt.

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
- [Conception de la base de données](docs/02-Conception/database/README.md)
- [MCD](docs/02-Conception/database/MCD/README.md)
- [MLD](docs/02-Conception/database/MLD/README.md)
- [MPD](docs/02-Conception/database/MPD/README.md)
- [Documentation des modules](docs/02-Conception/database/Modules/README.md)
- [Maquettes](docs/03-Maquettes/README.md)
- [Décisions architecturales (ADR)](docs/04-Decisions/README.md)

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
| `ci/*` | Intégration continue et automatisation des tests |
| `chore/*` | Maintenance et configuration |

Les modifications doivent être intégrées à la branche principale via des Pull Requests après vérification.

Avant de créer une branche, vérifier que les modifications locales sont sauvegardées, puis synchroniser la branche principale :

```bash
git status
git switch main
git pull origin main
git switch -c feature/nom-fonctionnalite
```

Avant la fusion, examiner les fichiers modifiés et vérifier les contrôles CI. Toute suppression ou réorganisation de fichiers partagés doit préserver les liens de documentation existants.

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

L'intégration continue repose sur GitHub Actions. Le workflow principal est déclenché lors des pushes et Pull Requests ciblant `main`, ainsi que manuellement.

| Workflow | Responsabilité |
| --- | --- |
| `ci.yml` | Orchestration des workflows frontend, backend et base de données |
| `frontend-ci.yml` | Vérification de la compilation frontend |
| `backend-ci.yml` | Nettoyage des fichiers générés et compilation Java avec Maven |
| `db-ci.yml` | Vérification de PostgreSQL et tests des migrations Flyway |

Les trois workflows réutilisables sont indépendants et s'exécutent en parallèle. Ils séparent les responsabilités du frontend, du backend et de la base de données.

Les trois contrôles ont réussi sur la Pull Request #113 du 17 décembre 2026. La séparation des workflows est validée sur GitHub Actions. Le contrôle Database Check devra être ajouté aux vérifications obligatoires de main, en complément des contrôles frontend et backend existants.

### Vérifications PostgreSQL

- Démarrage du conteneur de test et contrôle de son état de santé.
- Vérification de la connexion SQL.
- Nettoyage Maven des fichiers générés précédemment.
- Exécution du test `DatabaseMigrationIT`.
- Validation des migrations Flyway.
- Nettoyage de l'environnement de test.

Le contrôle Database CI a réussi lors de la Pull Request #113. Le test charge les migrations de la branche courante depuis `src/main/resources/db/migration/`. La migration V1 est intégrée à main ; la migration V2 reste à intégrer dans une prochaine Pull Request.

Les migrations SQL de l'application sont conservées dans `backend/src/main/resources/db/migration/`. La classe Java exécutant le test d'intégration se trouve dans `backend/src/test/java/com/intraverse/backend/database/`. Les futurs scripts SQL de test des contraintes pourront être organisés dans `backend/src/test/resources/db/tests/`.

Les commandes de reproduction sont disponibles dans la section [Environnement de test PostgreSQL](#environnement-de-test-postgresql).

### Évolutions prévues

- Tests unitaires et tests du frontend.
- Tests des repositories, services et controllers.
- Tests SQL des contraintes par module et rapports de tests.
- Tests fonctionnels et d'intégration supplémentaires.
- Vérification de la qualité du code.
- Construction et publication automatisées des images Docker.
- Déploiement continu, à définir.

Les contrôles CI ne constituent pas encore un pipeline de déploiement continu.

## Avancement

| Étape | Statut |
| --- | --- |
| Analyse des besoins et des rôles | En cours |
| MCD et MLD par module | Schémas disponibles, à valider |
| MCD et MLD globaux | En cours de réalisation |
| Cahier des charges et user stories | En cours |
| Maquettes Figma | Premiers écrans réalisés |
| MPD et scripts SQL | MPD à finaliser ; V1 intégrée à main, V2 en cours de développement |
| Initialisation Spring Boot | Réalisée |
| Configuration PostgreSQL | Réalisée |
| Infrastructure Docker | Réalisée |
| Environnement de développement | Opérationnel |
| Compilation automatique TypeScript | Opérationnelle |
| Router frontend | Première version fonctionnelle |
| Framework CSS maison | En cours |
| Intégration de la maquette | À poursuivre |
| Développement de l'API REST | À poursuivre |
| Intégration continue | Trois workflows indépendants validés sur la PR #113 |
| Tests des migrations PostgreSQL | Database CI opérationnelle sur la PR #113 |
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
