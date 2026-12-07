<h1><b>INTRAVERSE</b></h1>

---

MODÈLE LOGIQUE DES DONNÉES (MLD)
---

**Equipe projet : *Loriana-Jicé***

> **Document :** <u>Intraverse MLD Merise v0.5.2 (niveaux 1 et 2)</u>  
> **Méthodologie :** Merise  
> **Auteur :** Jean-Christophe Gerace  
> **Dernière révision :** 05/12/2026  
> **Document source :** Intraverse MCD v0.5.2 (`MCD_niv2_0.5.2.md` et ses schémas draw.io)  
> **Règles métier :** Intraverse Domaine v0.2  
> **Statut :** brouillon pour validation  
<br>

---

<br>

<u>**Comment lire le document ?**</u>

Le MLD traduit le MCD en **tables**, **colonnes**, **clés primaires** et **clés étrangères**. Il reste indépendant du SGBD : les types de données, les index et la syntaxe SQL relèvent du MPD (étape suivante, PostgreSQL).

 ■ Chaque table est décrite par son arborescence de colonnes, avec les marqueurs ci-dessous.  
 ■ Chaque contrainte du MCD (`C-xx`) devient une contrainte logique (`CL-xx`, même numéro) qui précise **par quel mécanisme** elle sera garantie.  
 ■ Principe retenu : ce qui touche à l'**intégrité des données** est protégé au plus près des données (clé, `CHECK`, index, trigger). L'application ne garde que ce que la base ne peut pas connaître : l'utilisateur connecté et ses droits.

<u>**Légende des codes**</u>

| Code | Signification |
|---|---|
| `US-ETU-xxx` | User Story **Étudiant**, 001 à 011 — *User Stories - Student.pdf* |
| `US-FORM-xxx` | User Story **Formateur**, 001 à 011 — *User Stories - Teacher.pdf* |
| `US-ADM-xxx` | User Story **Administrateur / Staff**, 001 à 010 — *User Stories - Admin.pdf* |
| `RM-xx` | Règle métier (Domaine v0.2) |
| `C-xx` | Contrainte conceptuelle (MCD v0.5.2) |
| `CL-xx` | Contrainte logique (ce document), même numéro que la contrainte du MCD |

<u>**Marqueurs des colonnes**</u>

```
[PK]            clé primaire
[PK(a,b)]       clé primaire composée des champs a et b
[FK → t.c]      clé étrangère vers la colonne c de la table t
[NN]            obligatoire (NOT NULL)
[UK]            unique
[CK : ...]      contrainte de domaine (CHECK)
[DEF : ...]     valeur par défaut
[CALC]          colonne calculée par la base, jamais saisie
[IN]            choix multiple type enum ou autre flag
```

<br>

# Règles de passage du MCD au MLD

---

 * **Entité → table.** L'identifiant devient la clé primaire.
 * **Association (0,N)—(1,1) → clé étrangère** dans la table du côté (1,1). Pas de table.
 * **Association (0,N)—(0,1) → clé étrangère facultative** du côté (0,1).
 * **Association N,N → table de liaison**, dont la clé primaire est composée des deux clés étrangères. Les propriétés de l'association deviennent des colonnes.
 * **Spécialisation → une table par rôle**, dont la clé primaire est aussi la clé étrangère vers la table mère.

Les noms des tables de liaison décrivent ce qu'elles relient. Correspondance avec les associations du MCD :

| Association (MCD) | Table (MLD) |
|---|---|
| `Contains` (titre ↔ compétence) | `graduation_skill` |
| `IsAssignedTo [assigned_at]` | `teacher_cohort` |
| `Gathers` (unité ↔ promotion) | `unit_cohort` |
| `Covers` (projet ↔ compétence) | `project_lib_skill` |
| `Includes` (groupe ↔ étudiant) | `group_student` |
| `Evaluates [grade]` | `evaluation` |

Deux noms changent par rapport au MCD :

 * l'entité `group` devient la table **`project_group`**, car `GROUP` est un mot réservé du SQL ;
 * l'association `IsDepositedBy` devient la colonne **`deposited_by`**, et `EvaluatedBy` la colonne **`evaluated_by`** : le nom dit qui a agi.

<br>

# **1. Niveau 1 — Cursus**

## Utilisateurs et rôles

```
appuser
├── appuser_id       [PK]
├── first_name       [NN]
├── last_name        [NN]
├── email            [NN] [UK] [CK : minuscules, format email]
├── password_hash    [NN]
├── campus           [NN] [DEF : 'Marseille']
└── created_at       [NN] [DEF : NOW]
```

La spécialisation donne trois tables filles. Leur clé primaire est **aussi** une clé étrangère vers `appuser` : un rôle ne peut pas exister sans son utilisateur.

```
student
├── student_id       [PK] [FK → appuser.appuser_id]
└── student_code     [NN] [UK]

teacher
├── teacher_id       [PK] [FK → appuser.appuser_id]
└── teacher_code     [UK]

staff
├── staff_id         [PK] [FK → appuser.appuser_id]
├── staff_code       [UK]
└── admin            [NN] [IN:{ STD, PEDAGO, MANAGE, SUPADMIN }] [DEF: STD]
```

`teacher_code` et `staff_code` sont facultatifs. Une contrainte d'unicité accepte plusieurs valeurs vides : seuls les codes renseignés doivent être uniques (CL-03).
Les valeurs IN:{ STD, PEDAGO, MANAGE, SUPADMIN } pemettent d'introduire des permissions granualires, cumulables.

## Alternance

```
apprentice_contract
├── contract_id      [PK]
├── student_id       [NN] [FK → student.student_id]
├── contract_immat   [NN]
├── start_at         [NN]
├── finish_at        [NN] [CK : > start_at]
└── terminated_at         [CK : >= start_at]
```

Un contrat est **actif** tant que `terminated_at` est vide (CL-04).

## Titres et compétences

```
graduation
├── graduation_id    [PK]
├── rncp_code        [UK]
├── custom_code      [UK]
├── label            [NN]
├── description
├── avail_since
├── avail_until      [CK : >= avail_since]
├── integrated_at
├── level
└── [CK : un et un seul des deux codes (rncp_code XOR custom_code) est renseigné]

skill
├── skill_id         [PK]
├── code             [NN] [UK]
├── label            [NN]
└── description

graduation_skill
├── graduation_id    [FK → graduation.graduation_id]
├── skill_id         [FK → skill.skill_id]
└── [PK (graduation_id, skill_id)]
```

## Cursus et promotions

```
school_program
├── program_id       [PK]
├── graduation_id    [NN] [FK → graduation.graduation_id]
├── label            [NN]
├── description
├── duration_value   [NN] [CK : > 0]
├── duration_unit    [NN] [IN : DAY, WEEK, MONTH, YEAR]
├── study_mode            [IN : WORK_STUDY_ONLY, FULL_TIME_ONLY, MIXED]
├── created_at       [NN] [DEF : date du jour]
└── closed_at             [CK : >= created_at]

cohort
├── cohort_id        [PK]
├── program_id       [NN] [FK → school_program.program_id]
├── name             [NN]
├── label            [NN]
├── year_num              [CK : >= 1]
├── start_at         [NN]
├── end_at           [NN] [CK : > start_at]
└── school_year      [CALC] et écrit : année(start_at) + '-' + année(end_at)
```

 ■ `study_mode` vide veut dire "pas encore décidé".  
 ■ `school_year` est une colonne **calculée par la base** à partir des dates (RM-14). Personne ne peut l'écrire. Le MPD la réalisera par une colonne générée PostgreSQL.  
 ■ Le plafond de `year_num` dépend de la durée du cursus, donc d'une autre table : un `CHECK` ne suffit pas (CL-08).

## Inscriptions et affectations

```
enrollment
├── enrollment_id    [PK]
├── student_id       [NN] [FK → student.student_id]
├── cohort_id        [NN] [FK → cohort.cohort_id]
├── enrolled_at      [NN]
├── end_at                [CK : > enrolled_at]
├── comments
├── status           [NN] [CK : ACTIVE, COMPLETED, WITHDRAWN, ARCHIVED] [DEF: ACTIVE]
└── [CK : status = ACTIVE  si et seulement si  end_at est vide]

teacher_cohort
├── teacher_id       [FK → teacher.teacher_id]
├── cohort_id        [FK → cohort.cohort_id]
├── assigned_at      [NN] [DEF : date du jour]
└── [PK (teacher_id, cohort_id)]
```

Le `CHECK` qui lie `status` et `end_at` évite qu'ils se contredisent : une inscription "active" n'a pas de date de fin, une inscription terminée en a une.

<br>

## Contraintes logiques du niveau 1

| ID | Contrainte | Mécanisme |
|---|---|---|
| CL-01 | Tout utilisateur a au moins un rôle. | Trigger **différé** sur `appuser`, `student`, `teacher` et `staff`, vérifié en fin de transaction (on crée l'utilisateur, puis son rôle). |
| CL-02 | Seul un membre du staff peut être administrateur. | Structure : `admin` n'existe que dans `staff`. |
| CL-03 | Codes de rôle uniques ; code étudiant obligatoire. | `[UK]` sur les trois codes, `[NN]` sur `student_code`. |
| CL-04 | Au plus un contrat actif par étudiant. | Index unique **partiel** sur `apprentice_contract (student_id)` quand `terminated_at` est vide. |
| CL-05 | Un titre a exactement un code (RNCP ou école). | `CHECK` sur `graduation`. |
| CL-06 | Un titre a au moins une compétence ; code de compétence unique. | Trigger différé sur `graduation` et `graduation_skill` ; `[UK]` sur `skill.code`. |
| CL-07 | Un cursus fermé n'accepte plus de promotion. | Trigger à l'insertion dans `cohort`, qui lit `school_program.closed_at`. |
| CL-08 | `year_num` respecte la durée du cursus. | `CHECK (year_num >= 1)` + trigger sur `cohort` : plafond = `duration_value` (années), ou `duration_value / 12` arrondi au-dessus (mois) ; `year_num` vide pour les semaines et les jours. |
| CL-09 | Une promotion commence avant de finir. | `CHECK (end_at > start_at)`. |
| CL-10 | Une seule inscription active ; pas de périodes qui se chevauchent. | contrainte d'**exclusion** sur (`student_id`, période `[enrolled_at, end_at[`). |
| CL-11 | Une inscription n'est jamais supprimée. | Clés étrangères en `RESTRICT` + trigger qui refuse le `DELETE` sur `enrollment`. |
| CL-12 | Un formateur n'est affecté qu'une fois à une promotion. | Clé primaire composée de `teacher_cohort`. |

<br><br>

---

# **2. Niveau 2 — Évaluation et suivi**

## Unités et projets

```
unit
├── unit_id          [PK]
├── label            [NN]
├── created_at       [NN]
└── closed_at             [CK : >= created_at]

unit_cohort
├── unit_id          [FK → unit.unit_id]
├── cohort_id        [FK → cohort.cohort_id]
└── [PK (unit_id, cohort_id)]

project_lib
├── project_id       [PK]
├── title            [NN]
├── subject
├── instructions
└── resource_url

project_lib_skill
├── project_id       [FK → project_lib.project_id]
├── skill_id         [FK → skill.skill_id]
└── [PK (project_id, skill_id)]

unit_project
├── unit_project_id  [PK]
├── unit_id          [NN] [FK → unit.unit_id]
├── project_id       [NN] [FK → project_lib.project_id]
├── teacher_id       [NN] [FK → teacher.teacher_id]
├── open_at          [NN]
├── deadline         [NN] [CK : > open_at]
└── closed_at
```

`unit_project` reçoit trois clés étrangères : ses trois associations (1,1) vers l'unité, le projet et le formateur responsable. Aucune unicité sur (`unit_id`, `project_id`) : un projet peut être affecté plusieurs fois à la même unité (RM-22).

## Groupes

```
project_group
├── group_id         [PK]
├── unit_project_id  [NN] [FK → unit_project.unit_project_id]
├── label            [NN]
├── created_at       [NN]
└── [UK (group_id, unit_project_id)]

group_student
├── group_id         [NN]
├── unit_project_id  [NN]
├── student_id       [NN] [FK → student.student_id]
├── [PK (group_id, student_id)]
├── [FK (group_id, unit_project_id) → project_group (group_id, unit_project_id)]
└── [UK (unit_project_id, student_id)]
```

**L'astuce de la clé composée.** Avec la seule clé `(group_id, student_id)`, rien n'empêcherait d'inscrire un étudiant dans deux groupes du **même projet**. On recopie donc `unit_project_id` dans `group_student` :

 * la clé étrangère **composée** garantit que cette copie est toujours celle du groupe ;
 * la clé unique `(unit_project_id, student_id)` interdit alors à un étudiant d'apparaître deux fois dans un même projet.

C'est une entorse volontaire et contrôlée à la 3e forme normale : la clé composée rend toute divergence impossible. La clé unique `(group_id, unit_project_id)` de `project_group` existe seulement pour servir de cible à cette clé étrangère.

## Dépôts et soumission

```
deposit
├── deposit_id       [PK]
├── group_id         [NN] [FK → project_group.group_id]
├── deposited_by     [NN]
├── version_num      [NN] [CK : >= 1]  auto-incrémentée
├── deposited_at     [NN]
├── repository_url
├── archive_path
├── comment
├── deposited_by 	[NN] [FK → student.student_id]
├── [UK (group_id, version_num)]
├── [UK (deposit_id, group_id)]
└── [CK : repository_url ou archive_path est renseigné]
```

 ■ La clé étrangère composée `(group_id, deposited_by)` vise la composition du groupe : **seul un membre du groupe peut déposer** (CL-25), sans trigger.  
 ■ `[UK (group_id, version_num)]` : pas deux versions n° 3 pour le même groupe. Si deux étudiants déposent au même instant, la base refuse le second.  
 ■ `archive_path` contient le chemin du fichier, stocké hors de la base.

```
submitted_for_eval
├── submission_id    [PK]
├── group_id         [NN] [UK] [FK → project_group.group_id]
├── deposit_id       [NN] [UK]
├── evaluated_by          [FK → teacher.teacher_id]
├── submitted_at     [NN]
├── evaluated_at
├── feedback
├── published_at
├── [FK (deposit_id, group_id) → deposit (deposit_id, group_id)]
├── [CK : evaluated_at renseigné  ⇒  evaluated_by renseigné]
└── [CK : published_at renseigné  ⇒  evaluated_at renseigné et published_at >= evaluated_at]
```

 ■ `[UK] group_id` : une seule soumission par groupe.  
 ■ La clé étrangère composée `(deposit_id, group_id)` garantit que le dépôt retenu appartient au groupe qui soumet.  
 ■ "En retard" n'est pas stocké : `submitted_at > unit_project.deadline` (RM-28).

## Évaluation

```
evaluation
├── submission_id    [FK → submitted_for_eval.submission_id]
├── skill_id         [FK → skill.skill_id]
├── grade            [NN] [CK : entre 0 et 20]
└── [PK (submission_id, skill_id)]
```

La clé primaire composée garantit une seule note par compétence et par soumission. La note n'est stockée qu'une fois, pour le groupe : chaque étudiant en hérite par calcul.

## Suivi de l'étudiant

```
follow_up_note
├── note_id          [PK]
├── student_id       [NN] [FK → student.student_id]
├── teacher_id       [NN] [FK → teacher.teacher_id]
├── written_at       [NN]
├── updated_at            [CK : >= written_at]
└── content          [NN]
```

## Vues (données calculées)

Ces vues ne stockent rien. Elles calculent à la demande ce que le domaine définit comme "calculé, jamais saisi".

```
v_student_skill_average (student_id, skill_id, nb_evaluations, average_grade)
    group_student → submitted_for_eval → evaluation
    seulement les évaluations publiées (published_at renseigné)
    moyenne simple des notes, par étudiant et par compétence          (RM-40)

v_submission_status (unit_project_id, group_id, status)
    À rendre, En cours, En retard, Soumis, Soumis en retard, Corrigé, Publié
    déduit des dépôts, de la soumission, de l'échéance et des dates d'évaluation
                                                                       (RM-28, domaine §6)

v_student_follow_up (student_id, unit_project_id, status, grades, published_at)
    état de suivi d'un étudiant : ses projets, l'état de ses rendus, ses notes publiées
                                                                       (RM-41)
```

<br>

## Contraintes logiques du niveau 2

| ID | Contrainte | Mécanisme |
|---|---|---|
| CL-20 | Une unité contient au moins une promotion ; une promotion appartient à au moins une unité. | Triggers différés sur `unit`, `cohort` et `unit_cohort`. |
| CL-21 | Un projet cible au moins une compétence. | Trigger différé sur `project_lib` et `project_lib_skill`. |
| CL-22 | Le responsable d'un projet affecté est affecté à une promotion de l'unité. | Trigger sur `unit_project` (insertion, modification) : il cherche le formateur dans `teacher_cohort` pour une promotion de `unit_cohort`. |
| CL-23 | Un étudiant, un seul groupe par projet ; un groupe a au moins un étudiant. | Clé étrangère composée + `[UK (unit_project_id, student_id)]` ; trigger différé pour le minimum d'un membre. |
| CL-24 | Composition figée après la soumission. | Trigger sur `group_student` : refus de toute écriture si le groupe a une soumission. |
| CL-25 | Dépôts jamais modifiés ni supprimés ; aucun dépôt après soumission ; l'auteur est membre du groupe. | Trigger sur `deposit` (refus de `UPDATE` et `DELETE`, refus d'`INSERT` après soumission) ; clé étrangère composée vers `group_student`. |
| CL-26 | Une soumission par groupe ; le dépôt retenu est celui du groupe. | `[UK] group_id` ; clé étrangère composée `(deposit_id, group_id)`. |
| CL-27 | Une note par compétence et par soumission ; seulement les compétences ciblées. | Clé primaire composée ; trigger sur `evaluation` qui vérifie la compétence dans `project_lib_skill` (soumission → groupe → projet affecté → projet). |
| CL-28 | Évaluation terminée = toutes les compétences notées et un évaluateur désigné. | `CHECK` sur `evaluated_by` ; trigger différé qui compte les notes quand `evaluated_at` est renseigné. |
| CL-29 | Publication seulement d'une évaluation terminée. | `CHECK` sur `published_at`. |
| CL-30 | Après publication, seul un administrateur PEDAGO corrige, et la correction est journalisée. | **Service** applicatif (la base ne connaît pas l'utilisateur connecté) + entrée dans les journaux système. |

**Restent au service applicatif** (la base ne sait pas qui est connecté) : l'accès d'un formateur aux seules données de ses promotions (RM-17), la lecture de ses évaluations publiées et de ses appréciations par l'étudiant (RM-33, RM-42), et CL-30.

<br>

# **3. Liste des tables**

---

 * **Niveau 1 (12 tables) :** `appuser`, `student`, `teacher`, `staff`, `apprentice_contract`, `graduation`, `skill`, `graduation_skill`, `school_program`, `cohort`, `enrollment`, `teacher_cohort`.
 * **Niveau 2 (11 tables) :** `unit`, `unit_cohort`, `project_lib`, `project_lib_skill`, `unit_project`, `project_group`, `group_student`, `deposit`, `submitted_for_eval`, `evaluation`, `follow_up_note`.
 * **Vues (3) :** `v_student_skill_average`, `v_submission_status`, `v_student_follow_up`.

<br>

---

**Fin du document — Intraverse MLD Merise v0.5.2**
