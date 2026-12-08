# IntraVerse — Database Design

## Version 2.0

La conception de la base de données est organisée par modules
fonctionnels afin de faciliter sa compréhension, sa maintenance
et son évolution.

Chaque module comprend quatre étapes :

- MCD : Modèle Conceptuel de Données
- MLD : Modèle Logique de Données
- MPD : Modèle Physique de Données
- SQL : Script de création des tables

## Documentation

| Dossier | Description |
|---|---|
| [MCD](./MCD/) | Entités, associations et cardinalités |
| [MLD](./MLD/) | Tables, clés primaires et clés étrangères |
| [MPD](./MPD/) | Types de données et contraintes |
| [SQL](./SQL/) | Script de création de la base PostgreSQL |

## État d'avancement

Dernière mise à jour : 08/12/2026

| Module | MCD | MLD | MPD | SQL |
|---|:---:|:---:|:---:|:---:|
| 01 - Users & Roles | ✅ | ✅ | ✅ | ✅ |
| 02 - School Organization | ✅ | ✅ | ✅ | ✅ |
| 03 - Certifications & Skills | ✅ | ✅ | ✅ | ✅ |
| 04 - Projects & Groups | ✅ | ✅ | ✅ | ✅ |
| 05 - Submissions & Evaluations | ✅ | ✅ | ✅ | ✅ |
| 06 - Project Reports | ✅ | ✅ | ✅ | ✅ |
| 07 - Attendance & Absences | ✅ | ✅ | ✅ | ✅ |
| 08 - Logs | ✅ | ✅ | ✅ | ✅ |
| 09 - Support & Tickets | ✅ | ✅ | ✅ | ✅ |
| 10 - Calendars & Sessions | ✅ | ✅ | ✅ | ✅ |

### Légende

- ✅ Réalisé
- 🟠 En cours
- ⬜ À faire

## Progression

- Modules réalisés : 10 / 10
- Tables modélisées : 37
- Progression des modules : 100 %

## Validation technique

Les scripts SQL sont en cours de rédaction et n'ont pas encore été testés dans PostgreSQL.

Les schémas globaux de la version 2 seront réalisés après la finalisation des différents modules.

## Principes de conception

- Organisation par modules fonctionnels.
- Nommage simple et cohérent en anglais.
- Limitation de la redondance des données.
- Utilisation de contraintes SQL pour garantir l'intégrité.
- Gestion des règles métier dans le backend lorsque nécessaire.
- Évolution progressive du modèle pendant le développement.
