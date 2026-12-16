# ADR-004 — Listes de valeurs par CHECK plutôt que par ENUM PostgreSQL

Statut : Accepté — 15/12/2026 — Issue #37 — Tous les modules

## Contexte

Plusieurs colonnes n'acceptent qu'une liste fermée de valeurs, par exemple le niveau d'administration du staff (`STD`, `PEDAGO`, `MANAGE`, `SUPADMIN`). En Java, ces valeurs sont représentées par une enum.

## Options étudiées

- **A — Type `ENUM` PostgreSQL** (`CREATE TYPE admin_level AS ENUM (...)`). Typage fort, mais retirer ou renommer une valeur est compliqué, et Hibernate demande une configuration particulière pour lire ce type.
- **B — Colonne `VARCHAR` + `CHECK (colonne IN (...))`.** La liste se modifie par une simple migration. Hibernate lit la colonne comme du texte, et `@Enumerated(EnumType.STRING)` fait le lien avec l'enum Java.

## Décision

Option B. Chaque liste de valeurs est une colonne `VARCHAR` contrôlée par une contrainte `ck_<table>_<colonne>`, avec des valeurs en MAJUSCULES identiques aux constantes de l'enum Java.

## Conséquences

- Ajouter une valeur demande de modifier à la fois la contrainte (nouvelle migration) et l'enum Java.
- Dans le MLD, ces listes sont notées `[IN : …]`.
