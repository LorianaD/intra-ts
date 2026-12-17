# ADR-001 — Spécialisation des utilisateurs en trois tables de rôle

Statut : Accepté — 15/12/2026 — Issue #37 — Module 01 « Users & Roles »

## Contexte

Une personne de l'école peut être étudiant, formateur ou membre du staff, et parfois plusieurs à la fois (RM-02). Chaque rôle a ses propres informations : un code étudiant obligatoire, un code formateur facultatif, un niveau d'administration pour le staff.

Les autres modules doivent pouvoir désigner précisément un rôle : une inscription concerne un étudiant, une évaluation un formateur, la validation d'une absence un membre du staff.

## Options étudiées

- **A — Une table `users` + une table `roles` (et une table de liaison).** Simple et souple pour ajouter un rôle. Mais les informations propres à un rôle n'ont pas de place naturelle, et une clé étrangère `student_id` pourrait pointer vers un utilisateur qui n'est pas étudiant : la base ne le vérifie pas.
- **B — Une table `app_users` + trois tables de rôle `students`, `teachers`, `staff`.** Chaque rôle a ses propres colonnes. Une clé étrangère vers `students` garantit, par la structure, que la personne visée est bien un étudiant.

## Décision

Option B. `app_users` porte l'identité commune ; `students`, `teachers` et `staff` sont des spécialisations dont la clé primaire `id` est aussi une clé étrangère vers `app_users.id`.

La spécialisation est **totale** (tout utilisateur a au moins un rôle) et **inclusive** (un utilisateur peut cumuler plusieurs rôles).

## Conséquences

- Les autres modules référencent `students`, `teachers` ou `staff`, jamais directement `app_users`.
- Créer une personne se fait en deux temps : l'utilisateur, puis son ou ses rôles.
- La règle « au moins un rôle » (CL-01) demande un trigger différé, vérifié en fin de transaction. Il est prévu dans une migration suivante.
- En Java, chaque rôle est une entité reliée à `AppUser` par `@OneToOne` + `@MapsId`.
