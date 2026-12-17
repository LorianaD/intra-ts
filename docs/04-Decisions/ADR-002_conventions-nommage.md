# ADR-002 — Conventions de nommage de la base et du code

Statut : Accepté — 15/12/2026 — Issue #37 — Tous les modules

## Contexte

La base est construite à deux, module par module. Sans règle commune, chaque module nommerait ses tables et ses clés à sa façon, et les jointures, le mapping Java et la relecture deviendraient pénibles.

## Options étudiées

- **A — Clé primaire nommée d'après la table** (`student_id` dans `students`). La clé se lit de la même façon partout, mais le nom se répète (`students.student_id`).
- **B — Clé primaire toujours `id`, clé étrangère `<entité>_id`** (`cohort_id`, `student_id`). Convention répandue (Symfony, Spring Data, Rails), familière à l'équipe.

## Décision

Option B, avec les règles suivantes :

- tables en anglais, au **pluriel**, en `snake_case` : `app_users`, `students`, `school_programs` ;
- clé primaire : `id` ;
- clé étrangère : `<entité au singulier>_id` : `student_id`, `cohort_id` ;
- classes Java au **singulier**, en `PascalCase` : `AppUser`, `Student` ; attributs en `camelCase` : `firstName` ;
- valeurs des listes en MAJUSCULES : `STD`, `PEDAGO`.

## Conséquences

- Exception voulue : dans les tables de rôle (ADR-001), la clé étrangère vers `app_users` s'appelle `id`, car elle est aussi la clé primaire.
- Le dictionnaire des données de chaque module donne la correspondance colonne SQL / attribut Java.
