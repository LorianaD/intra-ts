<h1><b>INTRAVERSE</b></h1>

---

MODÈLE PHYSIQUE DES DONNÉES (MPD) — NIVEAU 1
---

**Equipe projet : *Loriana-Jicé***

> **Document :** <u>Intraverse MPD PostgreSQL v0.1 (niveau 1 "Cursus")</u>  
> **Méthodologie :** Merise  
> **Rédacteur :** Jean-Christophe Gerace   
> **Dernière révision :** 06/12/2026  
> **Document source :** Intraverse MLD v0.5.2 (`MLD_niv2_0.5.2.md`)  
> **Script associé :** `db/migration/V1.0__level1_tables.sql`  
> **Statut :** brouillon pour validation  
<br>

---

<br>

<u>**Comment lire le document ?**</u>

Le MLD dit **quoi** stocker et **quelles règles** respecter. Le MPD dit **comment** PostgreSQL le réalise : les types de données, la syntaxe des contraintes, les index et l'organisation des scripts.

Ce document explique les choix techniques et les justifie. Il accompagne le script SQL, qui reste la référence : chaque bloc du script est commenté et renvoie à la contrainte qu'il réalise.

<u>**Légende des codes**</u>

| Code | Signification |
|---|---|
| `RM-xx` | Règle métier (Domaine v0.2) |
| `C-xx` | Contrainte conceptuelle (MCD v0.5.2) |
| `CL-xx` | Contrainte logique (MLD v0.5.2), même numéro que la contrainte du MCD |
| `Q-xx` | Question ouverte, à trancher par l'équipe |

<br>

# 1. Le SGBD : PostgreSQL 18

---

PostgreSQL est un SGBD relationnel libre, gratuit et très utilisé en entreprise. Choisi parce qu'il sait garantir **dans la base** presque toutes nos contraintes, là où d'autres SGBD obligent à les coder dans l'application :

 * les **index uniques partiels** (unicité sur une partie des lignes seulement) ;
 * les **contraintes d'exclusion** (interdire que deux périodes se chevauchent) ;
 * les **colonnes générées** (une valeur calculée par la base, jamais saisie) ;
 * les **triggers différés**, vérifiés à la fin de la transaction.

Il fonctionne aussi très bien avec la suite du projet : image Docker officielle (`postgres:18`), pilote JDBC pour Spring Boot, et Flyway pour les migrations.

**Version.** On vise PostgreSQL 18, la version majeure actuelle. Le script n'utilise que des fonctions disponibles depuis la version 16 : il fonctionne aussi sur une installation un peu plus ancienne.

<br>

# 2. L'organisation des scripts : les migrations Flyway

---

## Le principe

Une **migration** est un script SQL numéroté qui fait évoluer la base d'une version à la suivante. Flyway les exécute dans l'ordre et note dans une table (`flyway_schema_history`) celles qui sont déjà appliquées. Ainsi, chaque base (mon poste, celui de Loriana, le serveur de test, la production) arrive exactement au même état, en rejouant les mêmes scripts.

## Le découpage

Le premier chiffre est le **niveau** du projet, le second la **fonctionnalité** dans ce niveau :

```
db/migration/
├── V1.0__level1_tables.sql      niveau 1 : tables et contraintes déclaratives
├── V1.1__level1_triggers.sql    niveau 1 : triggers
├── V2.0__level2_tables.sql      niveau 2 : tables et contraintes déclaratives
├── V2.1__level2_triggers.sql    niveau 2 : triggers
└── R__views.sql                 vues
```

 * `V` = migration **versionnée** : jouée une seule fois.
 * `R` = migration **répétable** : rejouée chaque fois que le fichier change. C'est adapté aux vues, que l'on recrée entièrement avec `CREATE OR REPLACE VIEW`.
 * Le double tiret bas `__` sépare la version de la description.

Le dossier `db/migration` est celui que Spring Boot lit par défaut : le back-end appliquera les migrations tout seul au démarrage.

## La règle d'or

**Une migration appliquée ne se modifie plus.** Flyway garde une somme de contrôle de chaque fichier : s'il change, Flyway refuse de démarrer. Pour corriger, on écrit une nouvelle migration (`V1.2__...`). Tant que la base n'est partagée avec personne, on peut encore tout effacer et rejouer.

📚 **Notes pédagogiques :** *Contrôle de version*
>L'idée de Flyway : chaque modification de la base est un script SQL numéroté, rangé dans Git. Flyway les joue dans l'ordre et note dans la base ceux qu'il a déjà joués.  
> Flyway calcule une empreinte (checksum) de chaque fichier. Si tu modifies V1.0 après coup, il le détecte et refuse de continuer. Une erreur dans V1.0 se corrige donc par un V1.2 qui contient un ALTER TABLE. C'est l'endroit où tes noms de contraintes servent : ALTER TABLE appuser DROP CONSTRAINT ck_appuser_email_format.  
> Seule exception pratique : tant que la migration n'a été jouée que sur ta propre base, tu peux la modifier et recréer ta base.
>
> **Comment on le lance ? :** Il y a trois façons, et on utilisera les trois au fil du projet :
> * En ligne de commande ou avec l'image Docker flyway/flyway : c'est ce qu'on fera dans la GitHub Action.
> * Avec Spring Boot : il suffit d'ajouter la dépendance.
> * Au démarrage, l'application joue toute seule les migrations de src/main/resources/db/migration. La base est donc toujours à jour avant que le code Java ne la touche.
>   


## Le jeu de données fictif reste à part

Le *seed* (Camille, Thomas, les promotions B1 à B3...) ne doit **pas** être une migration : sinon la production recevrait de faux étudiants.  
Il sera rangé dans un dossier séparé, chargé seulement en développement et en test.

<br>

# 3. Les types de données

---

## Les identifiants : `IDENTITY`

```sql
appuser_id  INTEGER  GENERATED ALWAYS AS IDENTITY
```

La base attribue elle-même un numéro à chaque nouvelle ligne. C'est la forme **standard** du SQL.  
C'est mieux que :

 * `SERIAL`, c'est l'ancienne écriture dans PostgreSQL, qui fait la même chose de façon moins propre ;
 * `UUID`, un identifiant aléatoire de 36 caractères, utile seulement quand des identifiants sont créés hors de la base (plusieurs serveurs, application mobile hors ligne). Ce n'est pas notre cas, et un entier se lit et se teste plus facilement.

`ALWAYS` interdit de choisir soi-même l'identifiant : un `INSERT` qui en fournit un est refusé. C'est une protection, mais il faut en tenir compte dans le seed (voir Q-04).

Les tables de rôles (`student`, `teacher`, `staff`) n'ont **pas** d'`IDENTITY` : leur identifiant est celui de l'utilisateur, recopié. C'est le principe de spécialisation proposé.

## Les textes : `VARCHAR(n)` ou `TEXT`

 * `VARCHAR(n)` pour les champs courts dont on connaît la taille raisonnable : noms, codes, email (254 caractères, la limite des adresses email).
 * `TEXT` pour les champs libres : description, commentaires.

Sous PostgreSQL, les deux ont les mêmes performances. La limite de `VARCHAR` sert surtout de garde-fou et documente la donnée attendue.

## Les dates : `DATE` ou `TIMESTAMPTZ`

Il existe deux types qui ont chacun leur fonction :  

 * **`DATE`** quand une personne saisit une date métier : début de contrat, fin de promotion, date d'inscription.
 * **`TIMESTAMPTZ`** (date, heure et fuseau horaire) quand le système enregistre un événement : création d'un compte. Au niveau 2, ce sera le dépôt, la soumission, la publication.

`TIMESTAMPTZ` stocke l'instant exact, quel que soit le fuseau du serveur ou de l'utilisateur.

## Les nombres

`SMALLINT` (jusqu'à 32 767) suffit pour les durées, les années de promotion et le niveau du titre. Au niveau 2, la note sera un `NUMERIC(4,2)` : un nombre exact (pas d'arrondi flottant).

<br>

# 4. Les listes de valeurs `[IN : ...]`

---

Dans le MLD, le marqueur `[IN : ...]` désigne une liste fermée de valeurs autorisées.  
PostgreSQL offre trois façons de la réaliser :

 * un **`CHECK ... IN`** : `CHECK (admin IN ('STD', 'PEDAGO', 'MANAGE', 'SUPADMIN'))` ;
 * un type **`ENUM`** : `CREATE TYPE admin_level AS ENUM (...)` ;
 * une **table de référence** et une clé étrangère.

J'ai retenu le **`CHECK`**. Il se lit directement dans la définition de la table, et il se modifie par une simple migration (supprimer la contrainte, la recréer avec la nouvelle liste). Un `ENUM` ne permet pas de retirer une valeur. Une table de référence se justifiera le jour où la liste devra être gérée par un administrateur depuis l'interface : c'est une piste pour la Roadmap.

**Convention :** toutes les valeurs des listes sont écrites en **majuscules** (`ACTIVE`, `MONTH`, `SUPADMIN`...). Ce sont des codes techniques, pas des libellés affichés à l'écran : la majuscule les distingue au premier coup d'œil. Elles correspondront aussi directement aux `enum` Java du back-end, qui s'écrivent en majuscules.

Selon les cas, le `CHECK` se combine avec d'autres options :

**Valeur obligatoire avec une valeur par défaut** (`staff.admin`, `enrollment.status`) :

```sql
admin  VARCHAR(10)  NOT NULL DEFAULT 'STD',
CONSTRAINT ck_staff_admin CHECK (admin IN ('STD', 'PEDAGO', 'MANAGE', 'SUPADMIN'))
```
Si l'on ne précise rien, la base met `STD`. Si l'on précise une valeur hors liste, elle refuse.

**Valeur facultative** (`school_program.study_mode`) :

```sql
study_mode  VARCHAR(15),
CONSTRAINT ck_school_program_study_mode
    CHECK (study_mode IN ('WORK_STUDY_ONLY', 'FULL_TIME_ONLY', 'MIXED'))
```

Ici, vide veut dire "pas encore décidé" et surtout ça laisse de la souplesse pour des cas auxquels on n'a pas pensé et qu'on ajoutera éventuellement. Il n'y a rien à ajouter : un `CHECK` n'est violé que si sa condition est **fausse**. Avec une valeur vide (`NULL`), la condition n'est ni vraie ni fausse (elle est "inconnue"), donc la ligne est acceptée. C'est la logique à trois valeurs du SQL, à bien connaître.

<br>

# 5. Les contraintes déclaratives du niveau 1

---

Une *contrainte déclarative* se décrit en une ligne dans la table, sans écrire de code. Elle est simple, rapide et la base la vérifie à chaque écriture, d'où qu'elle vienne.

## Des noms explicites

Chaque contrainte porte un nom qui dit ce qu'elle protège : `pk_` (clé primaire), `fk_` (clé étrangère), `uk_` (unique), `ck_` (CHECK), `ex_` (exclusion), `ux_` (index unique partiel).  
Quand une écriture est refusée, le message d'erreur cite ce nom. C'est précieux pour comprendre l'erreur, et pour les tests, qui vérifieront que la bonne contrainte a refusé la donnée.

📚 **Note pédagogique :** *Ce que le nom change concrètement*
> Sans nom, PostgreSQL en invente un : `appuser_pkey, appuser_email_key, appuser_email_check,` puis `appuser_email_check1` pour le deuxième CHECK. On ne sait donc pas lequel des deux CHECK a refusé la donnée.  
>  Avec un nom, 4 choses changent :  
> - Le message d'erreur est clair. On lit `violates check constraint ck_appuser_email_lower`et on sait tout de suite que la majuscule est en cause.  
> - Les tests sont précis. Un test de CL ne vérifie pas seulement l'échec. Il vérifie la cause de cette contrainte en échec.   
> - Le back-end peut traduire l'erreur. Spring lève une `DataIntegrityViolationException` qui contient le nom de la contrainte. On pourra traduire uk_appuser_email en "*Cet email est déjà utilisé*".  
> En entreprise, c'est la norme dans les équipes qui gèrent leurs schémas par migrations. Les préfixes varient (uq_ ou uk_, chk_ ou ck_, ix_ pour les index).
> Les migrations sont prévisibles. Utile pour modifier une règle dans une migration vers une V2 si on utilise Flyway V2, en la nommant.

## Unicité et valeurs vides (CL-03)

```sql
teacher_code  VARCHAR(20),
CONSTRAINT uk_teacher_code UNIQUE (teacher_code)
```

Une contrainte `UNIQUE` accepte plusieurs valeurs vides, car deux `NULL` ne sont pas considérés comme égaux. C'est exactement la règle voulue : les codes formateur et staff sont facultatifs, mais uniques quand ils sont renseignés.

## Un et un seul code pour un titre (CL-05)

```sql
CONSTRAINT ck_graduation_one_code CHECK (num_nonnulls(rncp_code, custom_code) = 1)
```

La fonction `num_nonnulls` (bien pratique) compte les valeurs renseignées. Le résultat doit valoir 1 : ni aucun code, ni les deux.

## Statut et date de fin toujours cohérents

```sql
CONSTRAINT ck_enrollment_status_end CHECK ((status = 'ACTIVE') = (end_at IS NULL))
```

On compare deux vrais-ou-faux : "le statut est actif" et "la date de fin est vide". La contrainte exige qu'ils soient égaux. Une inscription active n'a donc jamais de date de fin, et une inscription terminée en a toujours une.

## Un seul contrat actif : l'index unique partiel (CL-04)

```sql
CREATE UNIQUE INDEX ux_apprentice_contract_active
    ON apprentice_contract (student_id)
    WHERE terminated_at IS NULL;
```

L'unicité ne porte que sur les lignes où `terminated_at` est vide, c'est-à-dire les contrats actifs. Un étudiant peut avoir autant de contrats terminés qu'il veut, mais un seul actif.

## Pas d'inscriptions qui se chevauchent : la contrainte d'exclusion (CL-10)

**GiST :**  
Utilisation de GiST. C'est particulièrement puissant !  
GiST est un acronyme de **Generalized Search Tree**, c'est-à-dire *arbre de recherche généralisé*.  
Pour apprendre et comprendre, lire :  
https://docs.postgresql.fr/18/gist.html  
https://www.postgresql.org/docs/current/gist.html  

On peut écrire :
```sql
CREATE INDEX ON my_table USING GIST (my_inet_column inet_ops);
```
mais aussi :
```sql
-- enrollment

CONSTRAINT ex_enrollment_overlap EXCLUDE USING
    GIST (
    student_id  WITH =,
    daterange(enrolled_at, end_at, '[)')  WITH &&
    )
```

Exclure deux `student_id` identiques sur un même intervalle `daterange(début, fin, 'type d'intervalle')`.  
Une date de fin vide donne une période ouverte, jusqu'à l'infini.  

On peut la lire ainsi dans la table résultat : "deux lignes ne peuvent pas avoir le même `student_id` (=) ET des périodes qui se chevauchent (`&&`)".

 * Deux inscriptions actives sont deux périodes ouvertes : elles se chevauchent forcément, puisqu'on a dit `'ACTIVE' ==> end_at NULL`. Cette seule contrainte garantit donc aussi "une seule inscription active" (voir Q-02).
 * `daterange(début, fin, '[)')` construit une période qui inclut le début et exclut la fin. Une inscription qui finit le 1er septembre et une autre qui commence le 1er septembre ne se chevauchent donc pas.

L'extension `btree_gist`, activée en tête du script, permet de mélanger dans un même index le `=` sur un entier et le `&&` sur une période.

## La colonne générée `school_year` (RM-14)

```sql
-- cohort

school_year  VARCHAR(9)  GENERATED ALWAYS AS (
    EXTRACT(YEAR FROM start_at)::INTEGER::TEXT || '-' || EXTRACT(YEAR FROM end_at)::INTEGER::TEXT
) STORED
```
`||` : concaténation de textes en PostgreSQL.  

La base calcule l'année scolaire (par exemple `2026-2027`) à chaque écriture de la promotion. Toute tentative d'y écrire est refusée, pour éviter des données contradictoires avec les date de début et de fin. `STORED` veut dire que la valeur est enregistrée sur le disque : on peut la lire, la trier et l'indexer comme une colonne ordinaire.

## Ne rien supprimer en cascade : `ON DELETE RESTRICT`

Toutes les clés étrangères sont en `RESTRICT` : on ne peut pas supprimer une ligne tant que d'autres lignes y font référence. Une cascade aurait pu effacer, par exemple, toutes les inscriptions d'un étudiant en supprimant son compte. Dans un intranet scolaire, l'historique compte : il vaut mieux mettre un refus explicite. C'est aussi la première protection de CL-11 (une inscription n'est jamais supprimée).

## Les index sur les clés étrangères

PostgreSQL crée un index pour chaque clé primaire et chaque contrainte `UNIQUE`, mais pas pour les clés étrangères.  
Bonne pratique : en ajouter un sur celles qui servent aux jointures (`cohort.program_id`, `enrollment.cohort_id`...). Sans eux, la recherche des promotions d'un cursus lirait toute la table.

<br>

# 6. Les clés étrangères composées (niveau 2, aperçu)

---

Le niveau 1 n'en contient pas, mais elles sont au cœur du niveau 2. Le principe : une clé étrangère peut porter sur **plusieurs colonnes à la fois**, à condition que la table visée ait une contrainte `UNIQUE` (ou une clé primaire) sur ces mêmes colonnes.

```sql
CONSTRAINT fk_group_student_group
    FOREIGN KEY (group_id, unit_project_id)
    REFERENCES project_group (group_id, unit_project_id)
```

Le couple (groupe, projet) recopié dans `group_student` doit exister tel quel dans `project_group`. La copie de `unit_project_id` ne peut donc jamais être fausse. On peut alors poser `UNIQUE (unit_project_id, student_id)` : un étudiant n'apparaît qu'une fois par projet, sans écrire de trigger. Le MPD du niveau 2 détaillera les trois cas (groupes, dépôts, soumission).

<br>

# 7. Ce que les triggers ajouteront (V1.1)

---

Certaines règles portent sur plusieurs lignes ou plusieurs tables : une contrainte déclarative ne peut pas les exprimer. Un **trigger** est une fonction que la base exécute automatiquement avant ou après une écriture, et qui peut la refuser.

 * **Triggers simples**, exécutés à chaque écriture : CL-07 (pas de nouvelle promotion dans un cursus fermé), CL-08 (plafond de `year_num` selon la durée du cursus), CL-11 (refus du `DELETE` sur `enrollment`).
 * **Triggers différés**, exécutés à la fin de la transaction : CL-01 (tout utilisateur a au moins un rôle) et CL-06 (tout titre a au moins une compétence). On ne peut pas créer l'utilisateur et son rôle en même temps : on crée l'un, puis l'autre. La vérification attend donc que les deux existent.

<br>

# 8. Les tests

---

**Principe retenu : un test par contrainte, avec un cas refusé et un cas accepté.** Le cas refusé prouve que la contrainte protège ; le cas accepté prouve qu'elle ne bloque pas les données normales.

PostgreSQL renvoie un code d'erreur normalisé (`SQLSTATE`), que les tests pourront vérifier en plus du nom de la contrainte :

```
23502  valeur obligatoire manquante (NOT NULL)
23503  clé étrangère
23505  unicité
23514  CHECK
23P01  exclusion
```

Les tests seront écrits, soit en SQL simple, soit avec pgTAP, une extension de tests pour PostgreSQL dont le format de sortie se lit facilement dans une GitHub Action. Sous condition de maîtrise (non étudié) de ceci sinon SQL simple.

**Vérifier V1.0 dès maintenant**, sur une base vide :

```bash
createdb intraverse_dev
psql -d intraverse_dev -v ON_ERROR_STOP=1 -1 -f db/migration/V1.0__level1_tables.sql
psql -d intraverse_dev -c '\dt'        # doit lister les 12 tables
```

L'option `-1` joue tout le script dans une seule transaction : à la première erreur, rien n'est créé. C'est ce que fait Flyway.

<br>

# 9. Correspondance des contraintes du niveau 1

À retrouver dans le document `MLD_niv2_0.5.2.md`, section « Contraintes logiques du niveau 1 ».  
<br>  

---

| CL | Réalisation PostgreSQL | Script |
|---|---|---|
| CL-01 | Trigger différé (au moins un rôle) | V1.1 |
| CL-02 | Colonne `admin` présente seulement dans `staff` + `ck_staff_admin` | V1.0 |
| CL-03 | `uk_student_code`, `uk_teacher_code`, `uk_staff_code` + `NOT NULL` sur `student_code` | V1.0 |
| CL-04 | `ux_apprentice_contract_active` (index unique partiel) | V1.0 |
| CL-05 | `ck_graduation_one_code` | V1.0 |
| CL-06 | `uk_skill_code` ; trigger différé (au moins une compétence) | V1.0 / V1.1 |
| CL-07 | Trigger sur `cohort` | V1.1 |
| CL-08 | `ck_cohort_year_num` ; trigger pour le plafond | V1.0 / V1.1 |
| CL-09 | `ck_cohort_dates` | V1.0 |
| CL-10 | `ex_enrollment_overlap` (exclusion) | V1.0 |
| CL-11 | Clés étrangères en `RESTRICT` ; trigger anti-`DELETE` | V1.0 / V1.1 |
| CL-12 | `pk_teacher_cohort` (clé composée) | V1.0 |

---

<br>

# 10. Questions ouvertes

---

 * **Q-01 — Niveau du titre.** `graduation.level` est un simple entier, sans contrôle. Faut-il limiter aux niveaux du cadre national (1 à 8) ? Proposition : non, pour ne pas ajouter de règle superflue au prototype.
   
 * **Q-02 — CL-10 dans le MLD.** Le MLD prévoit un index unique partiel ET une contrainte d'exclusion. L'exclusion suffit (deux inscriptions actives se chevauchent toujours). Proposition : simplifier la ligne CL-10 du MLD.

   
 * **Q-03 — Schéma.** Les tables sont créées dans le schéma par défaut (`public`). Un schéma dédié `intraverse` est possible, mais il ajoute de la configuration pour un bénéfice faible dans ce petit prototype.

<br>

---

**Fin du document — Intraverse MPD niveau 1 v0.1**
