# Module 01 — Users & Roles

Version 0.6.0 — 16/12/2026 — Équipe Loriana - Jicé

**Légende des codes**
- **RM-xx** : règle métier (domaine).
- **CL-xx** : contrainte logique (MLD), traduite dans la base par une contrainte SQL ou un trigger.
- **PK / FK** : clé primaire / clé étrangère.
- **NN** : valeur obligatoire (NOT NULL). **UNIQUE** : valeur unique. **[IN : …]** : liste de valeurs autorisées. **[DEF : …]** : valeur par défaut.

---

## 1. Objet du module

Ce module décrit les personnes qui se connectent à l'intranet et le rôle qu'elles y tiennent.

Chaque personne possède un compte utilisateur unique, identifié par son adresse email. Selon sa place dans l'école, elle est étudiant, formateur ou membre du staff. Une même personne peut cumuler plusieurs rôles : un formateur ayant des responsbilités administratives est à la fois formateur et staff.

Les autres modules (cursus, projets, absences, tickets…) font référence aux rôles, jamais directement au compte : une inscription vise un étudiant, une évaluation un formateur, la validation d'une absence un membre du staff.

**Règles métier**
- **RM-01** : un utilisateur possède une identité unique, associée à son adresse email.
- **RM-02** : un utilisateur est étudiant, formateur et/ou staff. Il possède au moins un de ces rôles et peut les cumuler.
- **RM-03** : chaque membre du staff a un et un seul niveau d'administration : STD (par défaut), PEDAGO, MANAGE ou SUPADMIN. Les niveaux ne se cumulent pas. Une même action peut être autorisée à plusieurs niveaux.
- **RM-04** : le code étudiant est obligatoire et unique. Les codes formateur et staff sont facultatifs, et uniques lorsqu'ils sont renseignés.

---

## 2. MCD

![MCD Merise Module 01 Users-Roles](MCD-Merise_Module01_Users-Roles.png)

`app_users` est l'entité générale. `students`, `teachers` et `staff` en sont des **spécialisations** : elles héritent de son identifiant et n'ajoutent que ce qui est propre au rôle.

La spécialisation est :
- **totale** : tout utilisateur a au moins un rôle (RM-02) ;
- **inclusive** : un utilisateur peut avoir plusieurs rôles.

### Dictionnaire des données

**Utilisateur** (`app_users`) — chaque utilisateur a un compte pour accéder à l'intranet.

| Libellé | Nom anglais | Signification |
|---|---|---|
| Identifiant | id | Identifiant unique de l'utilisateur. Ses rôles le partagent. |
| Adresse électronique | email | Adresse email de l'école. Unique, écrite en minuscules. |
| Mot de passe hashé | password_hash | Empreinte du mot de passe. Le mot de passe lui-même n'est jamais conservé. |
| Prénom | first_name | Prénom usuel. |
| Nom de famille | last_name | Nom de famille. |
| Date de naissance | birth_date | Facultative. |
| Lieu de naissance | birth_place | Facultatif. |
| Numéro de téléphone | phone_number | Facultatif. |
| Adresse postale | address | Numéro et nom de rue. Facultative. |
| Code postal | postal_code | Facultatif. |
| Ville | city | Ville d'habitation. Facultative. |
| Date de création | created_at | Date et heure de création du compte. |
| Date de mise à jour | updated_at | Date et heure de la dernière modification du profil. Vide tant que le profil n'a pas été modifié. |

**Étudiant** (`students`) — utilisateur inscrit à une formation comme apprenant.

| Libellé | Nom anglais | Signification |
|---|---|---|
| Identifiant | id | Identifiant de l'utilisateur, hérité de app_users. |
| Code étudiant | student_code | Numéro d'immatriculation à l'école. Obligatoire et unique. |

**Formateur** (`teachers`) — utilisateur qui encadre et évalue des étudiants.

| Libellé | Nom anglais | Signification |
|---|---|---|
| Identifiant | id | Identifiant de l'utilisateur, hérité de app_users. |
| Code formateur | teacher_code | Code interne du formateur. Facultatif, unique s'il est renseigné. |

**Staff** (`staff`) — utilisateur employé d'un service support.

| Libellé | Nom anglais | Signification |
|---|---|---|
| Identifiant | id | Identifiant de l'utilisateur, hérité de app_users. |
| Code staff | staff_code | Code interne de l'employé. Facultatif, unique s'il est renseigné. |
| Niveau d'administration | admin_level | Niveau unique de l'employé : STD (par défaut, sans droit d'administration), PEDAGO, MANAGE ou SUPADMIN. |

---

## 3. MLD

![MLD Merise Module 01 Users-Roles](MLD-Merise_Module01_Users-Roles.png)

La spécialisation se traduit par une **clé primaire partagée** : l'`id` de chaque table de rôle est à la fois sa clé primaire et une clé étrangère vers `app_users.id`. Un rôle ne peut donc pas exister sans son utilisateur, et il porte le même numéro que lui.

```
app_users
├── id             PK
├── email          NN, UNIQUE, [CK : en minuscules, format x@y.z]
├── password_hash  NN
├── first_name     NN
├── last_name      NN
├── birth_date
├── birth_place
├── phone_number
├── address
├── postal_code
├── city
├── created_at     NN, [DEF : date et heure courantes]
└── updated_at

students
├── id             PK, FK → app_users.id
└── student_code   NN, UNIQUE

teachers
├── id             PK, FK → app_users.id
└── teacher_code   UNIQUE

staff
├── id             PK, FK → app_users.id
├── staff_code     UNIQUE
└── admin_level    NN, [IN : STD, PEDAGO, MANAGE, SUPADMIN], [DEF : STD]
```

**Contraintes logiques**
- **CL-01** (RM-02) : tout utilisateur a au moins un rôle.
- **CL-02** (RM-03) : le niveau d'administration n'existe que dans `staff`, avec une seule valeur parmi la liste.
- **CL-03** (RM-04) : `student_code` obligatoire et unique ; `teacher_code` et `staff_code` uniques lorsqu'ils sont renseignés.

---

## 4. MPD (PostgreSQL)

Script : [V1__users_roles.sql](../../../backend/src/main/resources/db/migration/V1__users_roles.sql), exécuté par Flyway au démarrage du backend.

### Choix d'implémentation

**Identifiant généré par la base.** `app_users.id` est un `INTEGER GENERATED ALWAYS AS IDENTITY` : PostgreSQL attribue le numéro et refuse qu'on le choisisse à sa place. Les tables de rôle n'ont pas d'identité propre : elles reprennent l'`id` de l'utilisateur.

**Liste de valeurs par CHECK.** `admin_level` est un `VARCHAR(20)` contrôlé par `CHECK (admin_level IN (...))`, plutôt qu'un type `ENUM` PostgreSQL. Ajouter une valeur à un CHECK se fait par une simple migration, et Hibernate lit la colonne comme du texte, ce qui la relie sans difficulté à l'enum Java `AdminLevel`.

**Email en minuscules.** Une contrainte vérifie que l'email est écrit en minuscules : ainsi « Camille@x.fr » et « camille@x.fr » ne peuvent pas coexister. Le contrôle de format reste volontairement simple (x@y.z) ; la validation fine est faite par l'application.

**Dates avec fuseau horaire.** `created_at` et `updated_at` sont des `TIMESTAMPTZ` : ils enregistrent un instant précis, quel que soit le fuseau du serveur. `created_at` est rempli par la base (`DEFAULT now()`). `updated_at` est rempli par l'application à chaque modification du profil.

**Pas de suppression en cascade.** Les clés étrangères des rôles sont en `ON DELETE RESTRICT` : on ne peut pas supprimer un utilisateur qui a encore un rôle. Supprimer une personne doit rester un acte volontaire, rôle par rôle.

**Codes facultatifs mais uniques.** En PostgreSQL, une contrainte `UNIQUE` accepte plusieurs valeurs vides (NULL). `teacher_code` et `staff_code` peuvent donc rester vides pour plusieurs personnes, mais deux codes renseignés ne peuvent pas être identiques.

### Contraintes nommées

Chaque contrainte porte un nom explicite. Quand une contrainte est violée, PostgreSQL renvoie ce nom : le backend sait alors exactement quelle règle est en cause et peut afficher le bon message.

| Contrainte | Table | Règle |
|---|---|---|
| pk_app_users | app_users | Clé primaire |
| uk_app_users_email | app_users | RM-01 : email unique |
| ck_app_users_email_lower | app_users | Email en minuscules |
| ck_app_users_email_format | app_users | Format x@y.z |
| pk_students, pk_teachers, pk_staff | rôles | Clé primaire |
| fk_students_app_users, fk_teachers_app_users, fk_staff_app_users | rôles | Spécialisation : le rôle appartient à un utilisateur |
| uk_students_student_code, uk_teachers_teacher_code, uk_staff_staff_code | rôles | CL-03 |
| ck_staff_admin_level | staff | CL-02 |

### Hors périmètre de cette migration

**CL-01** (au moins un rôle) ne peut pas être garanti par une contrainte simple. On crée d'abord l'utilisateur, puis son rôle : entre les deux, l'utilisateur n'a aucun rôle. Il faudra un **trigger différé**, vérifié à la fin de la transaction, quand les deux lignes existent. Il fera l'objet d'une migration suivante.

### Correspondance Java (ORM)

| Table | Classe Java | Particularités |
|---|---|---|
| app_users | AppUser | `createdAt` et `updatedAt` en `OffsetDateTime`, `birthDate` en `LocalDate` |
| students | Student | `@OneToOne` + `@MapsId` vers AppUser |
| teachers | Teacher | `@OneToOne` + `@MapsId` vers AppUser |
| staff | Staff | `@OneToOne` + `@MapsId` vers AppUser ; `adminLevel` en enum `AdminLevel` (`@Enumerated(EnumType.STRING)`) |

---

## 5. Tests de la migration

Les tests sont lancés sur une base vide, après exécution du script. Chaque contrainte a un cas valide et un cas invalide.

**Cas valides** (acceptés) :
- créer deux utilisateurs, Camille et Thomas ;
- faire de Camille une étudiante (`ETU001`) et une formatrice : le cumul des rôles est accepté ;
- faire de Thomas un formateur et un membre du staff sans préciser de niveau : il reçoit `STD`.

**Cas invalides** (refusés, avec la contrainte attendue) :

| Essai | Contrainte qui refuse |
|---|---|
| Créer un utilisateur avec « Camille@x.fr » | ck_app_users_email_lower |
| Créer un second utilisateur « camille@x.fr » | uk_app_users_email |
| Créer un utilisateur avec « pasunemail » | ck_app_users_email_format |
| Donner le code `ETU001` à un second étudiant | uk_students_student_code |
| Créer un étudiant pour un utilisateur inexistant | fk_students_app_users |
| Donner le niveau `ROOT` à un membre du staff | ck_staff_admin_level |
| Rendre Thomas formateur une seconde fois | pk_teachers |
| Supprimer Camille alors qu'elle est étudiante | fk_students_app_users |

Résultat : tous les cas valides sont acceptés et tous les cas invalides sont refusés par la contrainte attendue.
