# ADR-005 — Une migration Flyway par module

Statut : Accepté — 14/12/2026 — Issue #37 — Tous les modules

## Contexte

Le schéma de la base est créé et modifié par des scripts Flyway, exécutés au démarrage du backend. Le travail est réparti par module (Users & Roles, School Organisation…), chacun développé sur sa propre branche.

## Options étudiées

- **A — Une migration par niveau de conception** (toutes les tables d'un niveau, puis tous ses triggers). Cohérent avec la conception, mais un même fichier serait modifié par les deux membres de l'équipe.
- **B — Une migration par module.** Chaque module livre son script, sur sa branche, dans sa Pull Request.

## Décision

Option B. Chaque module a sa migration, nommée `V<n>__<module>.sql` (ex. `V1__users_roles.sql`), dans `backend/src/main/resources/db/migration/`. Le numéro suit l'ordre des dépendances : un module qui référence une table d'un autre module passe après lui.

## Conséquences

- Une fois appliquée, une migration n'est plus jamais modifiée : toute correction passe par une nouvelle migration (règle de Flyway, vérifiée par une somme de contrôle).
- Les numéros de version se réservent à deux, avant de créer le fichier, pour éviter que deux branches utilisent le même.
- Les éléments qui ne peuvent exister qu'après plusieurs modules (triggers croisés, vues) feront l'objet de migrations ultérieures.
