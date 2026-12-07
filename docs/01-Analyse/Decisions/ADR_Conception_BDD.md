<h1><b>INTRAVERSE</b></h1>

---

DÉCISIONS DE CONCEPTION DE LA BASE DE DONNÉES (ADR)
---

**Equipe projet : *Loriana-Jicé***

> **Document :** <u>ADR Conception BDD</u>  
> **Auteur :** Jean-Christophe Gerace  
> **Rédaction assistée :** Claude (mentor / rédacteur)  
> **Dernière révision :** 05/12/2026  
> **Documents liés :** Intraverse Domaine v0.2, Intraverse MCD v0.5.1  
<br>

---

<br>

<u>**Comment lire le document ?**</u>

Un **ADR** (*Architecture Decision Record*) garde la trace d'une décision de conception : pourquoi la question s'est posée, quelles options ont été étudiées, ce qui a été choisi, et ce que cela implique.

Le domaine et le MCD décrivent **l'état actuel** du modèle. Ce document explique **comment on y est arrivé**. Il évite de surcharger les documents de référence avec l'historique des versions.

Chaque décision tient en quatre rubriques : **Contexte**, **Options**, **Décision**, **Conséquences**.

<u>**Légende des codes**</u>

| Code | Signification |
|---|---|
| `US-ETU-xxx` | User Story **Étudiant**, 001 à 011 — *User Stories - Student.pdf* |
| `US-FORM-xxx` | User Story **Formateur**, 001 à 011 — *User Stories - Teacher.pdf* |
| `US-ADM-xxx` | User Story **Administrateur / Staff**, 001 à 010 — *User Stories - Admin.pdf* |
| `CDC` | Cahier des charges : *Intraverse - Introduction* et *Intraverse - Étape 1* |
| `RM-xx` | Règle métier (Domaine v0.2) |

**Historique des versions du modèle :** MCD v0.3 et v0.3.1 et MLD v0.3.1 (novembre 2026), MCD v0.4.0 et v0.5.0 (4 et 5 décembre 2026, versions de travail), puis **MCD v0.5.1 et Domaine v0.2, version de référence** (5 décembre 2026). Les règles métier ont été renumérotées à cette occasion.

<br>

# Organisation des documents

---

### ADR-01 — Les règles métier vivent dans le domaine

**Contexte.** Jusqu'à la v0.3.1, les règles métier étaient écrites dans le MCD, puis complétées dans le MLD. Une même règle pouvait exister en deux versions.

**Options.** Garder les règles dans le MCD ; les placer dans un document de domaine.

**Décision.** Le document de domaine est la **source unique** des règles. Le MCD, le MLD et le code les citent par leur numéro.

**Conséquences.** Une règle se modifie à un seul endroit. La traçabilité se lit de bout en bout : user story → règle métier → contrainte du MCD → contrainte du MLD → SQL ou code.

<br>

# Niveau 1 — Cursus

---

### ADR-02 — Les rôles sont une spécialisation inclusive

**Contexte.** Un utilisateur peut être à la fois formateur et membre du staff.

**Options.** Un rôle unique par utilisateur ; une spécialisation exclusive ; une spécialisation inclusive.

**Décision.** Spécialisation **totale et inclusive** : `student`, `teacher` et `staff` partagent l'identifiant de `appuser` ; un utilisateur a au moins un rôle et peut les cumuler.

**Conséquences.** Le cumul est possible sans dupliquer la personne. La règle « au moins un rôle » portera sur plusieurs tables : elle demandera un contrôle à la fin de la transaction.

### ADR-03 — L'administrateur est un attribut du staff

**Contexte.** Les user stories Admin exigent un rôle « authentifié et autorisé ». Le staff regroupe tout le personnel, sans niveau de droit.

**Options.** Une quatrième spécialisation `admin` ; un attribut `admin` sur `staff` ;.

**Décision.** L'attribut **`staff.admin`** avec une liste de niveaux sur staff.

**Conséquences.** Un seul attribut, extensible par ajout de valeurs. Les niveaux sont hiérarchiques ; des permissions combinables; des droits plus fins (entité de permissions) sont en *Roadmap*.

### ADR-04 — Les codes formateur et staff sont facultatifs

**Contexte.** L'école n'a pas confirmé que formateurs et staff ont un code d'immatriculation, ni que les codes sont uniques à l'échelle de l'école.

**Options.** Codes obligatoires ; codes facultatifs.

**Décision.** Le code étudiant est obligatoire. Les codes formateur et staff sont **facultatifs**, uniques lorsqu'ils sont renseignés.

**Conséquences.** On peut créer un formateur sans code. L'unicité globale, toutes catégories confondues, reste à étudier si l'école la demande.

### ADR-05 — L'année scolaire est calculée, par la base

**Contexte.** Le CDC demande la « gestion des promotions et des années scolaires » (US-ADM-010). La v0.4.0 proposait une entité `school_year`.

**Options.** Une entité année scolaire ; un attribut saisi sur la promotion ; un calcul à partir des dates de la promotion.

**Décision.** L'année scolaire est **calculée** : année de la date de début, puis année de la date de fin (« 2026-2027 », ou « 2027-2027 » pour une promotion qui commence et finit la même année civile). Au MPD, elle sera une **colonne générée** par PostgreSQL ; le code Java la lit sans l'écrire.

**Conséquences.** Aucune redondance, donc aucune incohérence possible : la valeur suit toujours les dates. Elle est visible dans `schema.sql` et peut servir de filtre. Il n'y a pas d'écran de création d'année : la « gestion » des années se fait par ce calcul, ce qui est un choix assumé face au CDC. Un filtre sur « 2026-2027 » ne remonte pas une promotion « 2027-2027 ».

### ADR-06 — Le rang dans le cursus : `year_num`, vide si sans objet

**Contexte.** Le staff veut pouvoir réunir, par exemple, toutes les 2e années de l'école. Cette information ne se déduit pas des dates.

**Options.** Pas d'attribut ; `year_num` avec 0 pour « sans objet » ; `year_num` vide pour « sans objet ».

**Décision.** `cohort.year_num`, **vide** quand le rang n'a pas de sens. Le plafond suit la durée du cursus en années (arrondie au-dessus pour une durée en mois : 18 mois donnent une 1re et une 2e année).

**Conséquences.** Le vide dit « sans objet » par lui-même, alors qu'un 0 aurait été une convention à connaître. Le plafond dépend d'une autre entité (le cursus) : il demandera un contrôle entre deux tables.

### ADR-07 — Le mode du cursus : une liste de valeurs, ou vide

**Contexte.** Un cursus peut accueillir des alternants, des étudiants à plein temps, ou les deux (US-ADM-002). La v0.5.0 proposait deux booléens `work_study` et `full_time`.

**Options.** Deux booléens, dont au moins un vrai ; une liste à deux valeurs avec vide pour « les deux » ; une liste à trois valeurs, avec vide possible.

**Décision.** `study_mode` : `WORK_STUDY_ONLY`, `FULL_TIME_ONLY`, `MIXED`, ou **vide** pour « pas encore décidé ».

**Conséquences.** Une seule colonne, sans contrainte entre deux booléens. Chaque valeur dit ce qu'elle veut dire ; le vide garde son vrai sens (information pas encore connue) et permet d'enregistrer un cursus avant de trancher. Aucune règle ne lie pour l'instant le mode du cursus et le contrat de l'étudiant.

### ADR-08 — Le campus reste un texte

**Contexte.** Le campus de Marseille est le seul aujourd'hui. Un attribut à valeur unique n'apporte pas d'information.

**Options.** Retirer l'attribut ; le garder en texte avec une valeur par défaut ; en faire une entité.

**Décision.** `appuser.campus` reste un **texte**, « Marseille » par défaut.

**Conséquences.** Rien à saisir aujourd'hui. Si l'école ouvre un autre campus, il pourra devenir une entité (et une clé étrangère).

<br>

# Niveau 2 — Évaluation et suivi

---

### ADR-09 — Projet de la bibliothèque et projet affecté

**Contexte.** Un même sujet est donné à plusieurs promotions, d'une année à l'autre. Le contenu d'un sujet (énoncé, cahier des charges, documentation) est volumineux.

**Options.** Un projet unique avec ses dates ; un sujet réutilisable et des affectations datées. Stocker le contenu dans la base ; stocker un lien.

**Décision.** Deux entités : `project_lib` (le sujet) et `unit_project` (son affectation à une unité, avec dates et formateur responsable). Le sujet garde un titre, un énoncé, des consignes et un **lien** vers son dossier de ressources. Un même sujet peut être affecté plusieurs fois, y compris à la même unité.

**Conséquences.** Les sujets sont réutilisés sans copie. IntraVerse n'a pas à devenir un gestionnaire de fichiers.

### ADR-10 — Dépôts successifs et soumission unique

**Contexte.** Le CDC demande : « comment conserver la trace d'un rendu si l'étudiant soumet une mise à jour avant l'échéance ? ». Le MCD v0.3 ne prévoyait qu'une soumission unique.

**Options.** Une soumission modifiable ; plusieurs soumissions ; des dépôts successifs puis une soumission finale.

**Décision.** Le groupe fait des **dépôts** (`deposit`, versions numérotées, jamais modifiées ni supprimées) puis **une seule soumission** (`submitted_for_eval`), qui retient le dernier dépôt.

**Conséquences.** L'historique est complet et la soumission est sans ambiguïté. Deux dépôts simultanés du même numéro de version seront refusés par la base.

### ADR-11 — Un rendu en retard est accepté

**Contexte.** Faut-il refuser un dépôt ou une soumission après l'échéance ?

**Options.** Refuser ; accepter et marquer « en retard ».

**Décision.** **Accepter**. « En retard » est un état **calculé** (date de soumission postérieure à l'échéance), jamais enregistré.

**Conséquences.** Aucune contrainte de date sur les dépôts. Le cycle de vie du rendu gagne l'état « Soumis en retard ».

### ADR-12 — La note est collective, sans validation individuelle

**Contexte.** US-FORM-005 parle de « valider individuellement chaque compétence ». La règle de l'école est que tous les étudiants d'un groupe héritent de la note collective. La v0.4.0 envisageait une compétence « acquise » au-delà d'un seuil.

**Options.** Une validation individuelle par étudiant ; une note collective héritée, avec un seuil d'acquisition ; une note collective héritée, sans seuil.

**Décision.** Note **collective et héritée**, sur 20, par compétence ciblée. **Pas de validation individuelle, pas de seuil** : seul l'examen final certifie, et il n'est pas dans le MVP. La moyenne par compétence est calculée, comme information de progression.

**Conséquences.** Aucune entité de validation. US-FORM-005 et US-ETU-005 sont couvertes par l'**état de suivi** de l'étudiant (consultation des notes et moyennes) et devront être reformulées en ce sens.

### ADR-13 — Les nuances individuelles vont dans le commentaire collectif

**Contexte.** Le formateur veut nuancer son appréciation pour un étudiant du groupe. La v0.4.0 proposait une association dédiée (commentaire individuel).

**Options.** Une association commentaire par étudiant ; des nuances écrites dans le commentaire collectif.

**Décision.** Les nuances sont écrites dans le **commentaire collectif** (`feedback`). Le suivi individuel est porté par les appréciations (ADR-16).

**Conséquences.** Modèle plus simple. Une nuance écrite pour un étudiant est lue par tout son groupe.

### ADR-14 — La publication est une date

**Contexte.** Une évaluation ne doit être visible des étudiants qu'une fois publiée (US-ETU-005).

**Options.** Un booléen « publié » ; une date de publication.

**Décision.** `submitted_for_eval.published_at`. On ne publie qu'une évaluation terminée.

**Conséquences.** La date dit à la fois si l'évaluation est publiée et quand. Elle pourra alimenter le tableau de bord (« nouvelle évaluation »).

### ADR-15 — Une correction après publication est réservée à l'administrateur

**Contexte.** Une erreur de saisie peut être découverte après publication.

**Options.** Interdire toute correction ; l'autoriser au formateur ; l'autoriser à l'administrateur, avec trace dans une entité d'historique ; avec trace dans les journaux.

**Décision.** Seul un **administrateur** corrige. La correction est tracée dans les **journaux système** (qui, quand, valeur avant et après).

**Conséquences.** Pas d'entité supplémentaire. Les journaux structurés, déjà exigés par le CDC, servent de trace. Une entité d'historique est en *Roadmap*.

### ADR-16 — Le suivi de l'étudiant : un état calculé et des appréciations

**Contexte.** Le CDC demande pour le formateur un « espace de commentaires pour le suivi ». Le suivi mélange des informations déjà enregistrées (notes, projets) et des textes nouveaux.

**Options.** Un document de suivi saisi en entier ; un état calculé seul ; un état calculé et une entité d'appréciations.

**Décision.** Deux parties : l'**état de suivi**, calculé à partir des données existantes (une vue au MLD), et les **appréciations** (`follow_up_note`), textes datés écrits par un formateur sur un étudiant. L'étudiant lit ses appréciations ; elles peuvent être modifiées. Aucune règle sur qui peut les modifier pour l'instant.

**Conséquences.** Aucune donnée en double. Les règles de gestion des appréciations (droits de modification, historique) sont en *Roadmap*.

<br>

# Hors du modèle relationnel et Roadmap

---

### ADR-17 — Les journaux système sont hors du modèle relationnel

**Contexte.** Le CDC impose des logs structurés (horodatage, niveau, identifiant de requête, méthode, URL, statut, durée, IP, utilisateur) et suggère une base NoSQL.

**Options.** Une table PostgreSQL ; des fichiers JSON ; une base NoSQL.

**Décision.** Les journaux ne font **pas partie du MCD**. Leur stockage (fichiers JSON ou NoSQL) sera décidé avec l'architecture du back-end.

**Conséquences.** Le MCD reste centré sur le métier. La consultation des journaux (US-ADM-008) passera par un autre composant.

### ADR-18 — Le niveau 3 est reporté, sauf le socle obligatoire

**Contexte.** Le niveau 3 (cours, calendrier, présences, tickets, notifications) est large. Le temps du projet est court.

**Options.** Tout modéliser maintenant ; tout reporter ; reporter en gardant le socle du CDC.

**Décision.** Le niveau 3 est en *Roadmap*. Les **tickets** et une **assiduité minimale**, exigés par le CDC, seront modélisés en premier, sous une forme simple.

**Conséquences.** Le MLD et le MPD des niveaux 1 et 2 peuvent commencer tout de suite. Le niveau 3 minimal fera l'objet d'une migration séparée.

<br>

---

**Fin du document — ADR Conception BDD**
