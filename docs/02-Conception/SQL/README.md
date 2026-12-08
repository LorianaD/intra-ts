# SQL — Database Schema

## Informations

- Projet : IntraVerse
- Base de données : PostgreSQL 18
- Version : 2.0

## Fichiers

| Fichier | Description |
|---|---|
| [schema.sql](./schema.sql) | Script de création des tables et des contraintes |

## Organisation du script

Le script SQL est organisé par modules fonctionnels,
dans l'ordre de dépendance des tables.

## Contraintes utilisées

| Contrainte | Description |
|---|---|
| PRIMARY KEY | Identifiant unique |
| FOREIGN KEY | Référence vers une autre table |
| NOT NULL | Valeur obligatoire |
| UNIQUE | Unicité des données |
| CHECK | Vérification d'une condition |
| DEFAULT | Valeur par défaut |
| IDENTITY | Génération automatique des identifiants |

## État actuel

Le script est en cours de rédaction.

Les modules 01 à 08 ont été modélisés et traduits en SQL.

La clé étrangère reliant attendances à sessions sera ajoutée lors de la réalisation du module 10.

Les journaux techniques du serveur feront l'objet d'une modélisation documentaire séparée.

## Progression

[Consulter l'état d'avancement](../README.md)
