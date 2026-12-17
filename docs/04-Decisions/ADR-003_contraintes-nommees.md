# ADR-003 — Nommer explicitement toutes les contraintes SQL

Statut : Accepté — 15/12/2026 — Issue #37 — Tous les modules

## Contexte

Quand une donnée viole une règle, PostgreSQL renvoie le nom de la contrainte en cause. Si on ne la nomme pas, il en invente un (`students_student_code_key`), différent selon le type de contrainte et difficile à relier à une règle métier.

Le backend doit pouvoir traduire chaque refus de la base en un message clair pour l'utilisateur (catalogue des codes d'erreur).

## Options étudiées

- **A — Laisser PostgreSQL nommer les contraintes.** Moins à écrire, mais des noms imprévisibles et non documentés.
- **B — Nommer chaque contrainte selon une règle fixe.** Un peu plus long à écrire ; le nom dit à lui seul la table et la règle.

## Décision

Option B. Toute contrainte est déclarée avec `CONSTRAINT <nom>` :

- `pk_<table>` : clé primaire ;
- `fk_<table>_<table cible>` : clé étrangère ;
- `uk_<table>_<colonne>` : unicité ;
- `ck_<table>_<règle>` : condition (CHECK) ;
- `ex_<table>_<règle>` : exclusion ;
- `ux_<table>_<règle>` : index unique partiel.

Les triggers qui refusent une opération renvoient eux aussi un nom de contrainte (`RAISE … USING CONSTRAINT`).

## Conséquences

- Le backend associe chaque nom de contrainte à un code d'erreur et à un message.
- Le catalogue des codes d'erreur et la liste des contraintes doivent utiliser les mêmes noms que les scripts SQL.
- Les tests de migration vérifient qu'un cas invalide est refusé par la contrainte attendue, nommément.
