# Conception de la base de données

Cette section regroupe les travaux de modélisation
et de structuration de la base de données d'IntraVerse,
selon la méthode Merise.

## Modèle Conceptuel de Données (MCD)

Le MCD représente les entités, leurs attributs,
leurs associations et leurs cardinalités,
indépendamment du système de gestion de base de données.

Le MCD global est en cours de réalisation.
Les modèles conceptuels des huit modules fonctionnels
sont disponibles.

- [Consulter le MCD](./MCD/)
- [Consulter les MCD par module](./MCD/Modules/)

## Modèle Logique de Données (MLD)

Le MLD traduit le modèle conceptuel en un modèle
relationnel en définissant les tables, les clés
primaires et les clés étrangères.

Le MLD global est en cours de réalisation.
Les modèles logiques des huit modules fonctionnels
sont disponibles.

- [Consulter le MLD](./MLD/)
- [Consulter les MLD par module](./MLD/Modules/)

## Modèle Physique de Données (MPD)

Le MPD précise les types de données, les contraintes
d'intégrité et les caractéristiques techniques
nécessaires à l'implémentation de la base de données
PostgreSQL.

Cette étape reste à finaliser.

- [Consulter le MPD](./MPD/)

## Documentation des modules

La base de données est organisée autour de huit
modules fonctionnels.

| Module | Intitulé |
| --- | --- |
| 01 | Utilisateurs et rôles |
| 02 | Organisation scolaire |
| 03 | Projets et groupes |
| 04 | Rendus et évaluations |
| 05 | Présences et absences |
| 06 | Support et tickets |
| 07 | Calendriers |
| 08 | Journaux d'activité |

- [Consulter la documentation des modules](./Modules/)

---

## Navigation

- [Décisions du projet](../../04-Decisions/)
- [Retour à la conception](../README.md)
- [Retour à la documentation](../../README.md)
