<h1><b>INTRAVERSE</b></h1>

---

DOMAINE MÉTIER ET VISION DES DONNÉES
---

**Equipe projet : *Loriana-Jicé***

> **Document :** <u>IntraVerse Domaine</u>  
> **Version :** V1.0  
> **Approche :** Domain-Driven Design (langage ubiquitaire)  
> **Auteur :** Jean-Christophe Gerace  
> **Dernière révision :** 16/12/2026  
> **Statut :** référence  
<br>

---

<br>

<u>**Comment lire le document ?**</u>

Ce document décrit **ce que fait l'école** et **ce que la base de données doit permettre**. Il ne parle ni de tables, ni de code.

 ■ Il est la **source unique des règles métier** (`RM`). Le MCD, le MLD et le code y renvoient par leur numéro, sans les réécrire.  
 ■ Les règles sont numérotées par contexte : `RM-01` à `RM-19` pour le Cursus, `RM-20` à `RM-39` pour l'Évaluation, `RM-40` et suivantes pour le Suivi. Les trous laissent la place aux règles à venir.

<u>**Légende des codes**</u>

| Code | Signification |
|---|---|
| `US-ETU-xxx` | User Story **Étudiant** (persona Camille Martin), 001 à 011 — *User Stories - Student.pdf* |
| `US-FORM-xxx` | User Story **Formateur** (persona Thomas Bernard), 001 à 011 — *User Stories - Teacher.pdf* |
| `US-ADM-xxx` | User Story **Administrateur / Staff**, 001 à 010 — *User Stories - Admin.pdf* |
| `CDC` | Cahier des charges : *Intraverse - Introduction* et *Intraverse - Étape 1* |
| `RM-xx` | Règle métier (ce document) |

<br>

# 1. Vision

---

IntraVerse permet à une école de **former des étudiants à des compétences**, par des **projets évalués**, au sein de **promotions**. Tout le reste (planning, présences, tickets) sert ce cœur.

La base de données est le **socle de confiance** de l'application. Elle est construite sur cinq principes :

1. **Une règle, un seul endroit.** Les règles métier sont écrites ici. Le modèle les traduit, le code les applique, personne ne les réécrit.
2. **On stocke ce qui se saisit, on calcule le reste.** Une information qui se déduit d'autres données (l'année scolaire d'une promotion, un rendu en retard, une moyenne) n'est pas enregistrée une seconde fois. Deux copies d'une même vérité finissent toujours par se contredire.
3. **L'intégrité au plus près des données.** Ce que la base peut garantir seule (unicité, cohérence entre tables), elle le garantit. L'application ne garde que ce que la base ne peut pas savoir : qui est connecté.
4. **L'historique quand le métier le demande.** Les inscriptions successives d'un étudiant et les versions déposées d'un rendu sont conservées. Le reste ne l'est pas.
5. **La simplicité d'un prototype.** Une règle qui demande trop de mécanique pour un gain faible est reportée en *Roadmap*.

**Hypothèses du prototype :**
 * Le campus est unique : Marseille.
 * La certification d'une compétence relève de l'examen final, qui n'est pas dans le MVP. IntraVerse suit la progression, il ne certifie pas.
 * Le barème est la note sur 20. Il n'y a pas de coefficients.

<br>

# 2. Contextes métier

---

Le domaine est découpé en trois contextes, qui sont aussi les trois niveaux du MCD :

 * **Cursus** (niveau 1) : *qui est qui, et qui apprend quoi ?* Utilisateurs, rôles, titres, compétences, cursus, promotions, inscriptions, affectation des formateurs.
 * **Évaluation et suivi** (niveau 2) : *comment un travail est-il donné, rendu, noté, et comment suit-on l'étudiant ?* Unités, projets, groupes, dépôts, soumissions, évaluations, appréciations.
 * **Organisation** (niveau 3, *Roadmap*) : *comment se passe la vie quotidienne de l'école ?* Cours, salles, calendrier, présences, tickets, notifications.

```
   CURSUS  ──────▶  ÉVALUATION ET SUIVI  ──────▶  ORGANISATION
   (socle)          (cœur)                         (quotidien)
```

Pour le développement, ces contextes sont découpés en **modules**. Chaque module a sa propre migration de base de données et sa propre documentation :

 * **Cursus :** 01 *Users & Roles* (utilisateurs et rôles), 02 *School Organisation* (titres, compétences, cursus, promotions, inscriptions).
 * **Évaluation et suivi :** 03 *Projects & Groups*, 04 *Submissions & Evaluations*.
 * **Organisation :** 05 *Attendances & Absences*, 06 *Support & Tickets*, 07 *Calendars*, 08 *Logs*.

<br>

# 3. Acteurs

---

 * **Étudiant :** apprenant inscrit dans une promotion, à plein temps ou en alternance. Il consulte ses projets, dépose et soumet ses rendus, consulte ses évaluations publiées, son état de suivi et ses appréciations.
 * **Formateur :** il encadre les étudiants des promotions qui lui sont affectées. Il crée et affecte des projets, suit les rendus, évalue, publie, rédige des appréciations.
 * **Staff :** employé des services support. Il clôt les contrats d'alternance et traitera les demandes de son service (*niveau 3*).
 * **Administrateur :** membre du staff à qui l'on confie un **niveau d'administration**. Il gère les promotions, les affectations, corrige une évaluation publiée si besoin, consulte les journaux système.

Un même utilisateur peut cumuler plusieurs rôles. L'administrateur n'est pas un rôle de plus : c'est un **niveau** porté par un membre du staff. Chaque membre du staff a un seul niveau.

<br>

# 4. Glossaire

---

Le même mot désigne la même chose partout : dans nos échanges, la documentation, la base et le code. Le nom de code est entre crochets : c'est le nom de la table (au pluriel) ou de la colonne. La classe Java porte le même nom, au singulier.

**Cursus :**

 * **Utilisateur :** [`app_users`] personne qui se connecte à l'intranet, identifiée par son adresse email.
 * **Étudiant :** [`students`] utilisateur inscrit à une formation comme apprenant.
 * **Formateur :** [`teachers`] utilisateur qui encadre et évalue des étudiants.
 * **Staff :** [`staff`] utilisateur employé d'un service support.
 * **Niveau d'administration :** [`admin_level`] niveau unique d'un membre du staff : `STD` (standard, sans droit d'administration, par défaut), `PEDAGO`, `MANAGE` ou `SUPADMIN`.
 * **Administrateur :** membre du staff dont le niveau n'est pas `STD`.
 * **Contrat d'alternance :** [`apprentice_contract`] contrat de travail qui fait d'un étudiant un alternant. Sans contrat actif, l'étudiant est à plein temps.
 * **Titre :** [`graduation`] diplôme visé : titre RNCP ou certification propre à l'école.
 * **Compétence :** [`skill`] savoir-faire du référentiel d'un titre.
 * **Cursus :** [`school_program`] formation d'une durée donnée qui prépare à un titre.
 * **Mode du cursus :** [`study_mode`] public accueilli par le cursus : alternance seule, temps plein seul, ou mixte. Peut rester non renseigné tant que l'école n'a pas décidé.
 * **Promotion :** [`cohort`] classe d'un cursus sur une période donnée (ex. B3 Dev Logiciel 2026-2027).
 * **Rang dans le cursus :** [`year_num`] année de la promotion dans son cursus : 1re, 2e, 3e... Sans objet pour une formation courte.
 * **Année scolaire :** *(calculée)* libellé formé de l'année de début et de l'année de fin de la promotion. Du 01/09/2026 au 05/07/2027 : « 2026-2027 ». Du 15/01/2027 au 20/12/2027 : « 2027-2027 ».
 * **Inscription :** [`enrollment`] rattachement daté d'un étudiant à une promotion.
 * **Affectation :** [`IsAssignedTo`] rattachement d'un formateur à une promotion, qui lui ouvre l'accès à ses étudiants.

**Évaluation et suivi :**

 * **Unité :** [`unit`] regroupement d'une ou plusieurs promotions autour d'enseignements communs.
 * **Projet :** [`project_lib`] sujet pédagogique de la bibliothèque, réutilisable : titre, énoncé, consignes, lien vers le dossier de ressources, compétences ciblées.
 * **Dossier de ressources :** [`resource_url`] lien vers le répertoire du sujet : énoncé complet, cahier des charges, documentation.
 * **Projet affecté :** [`unit_project`] projet de la bibliothèque donné à une unité, avec ses dates et son formateur responsable.
 * **Groupe :** [`group`] étudiants qui réalisent ensemble un projet affecté. Un groupe d'un seul étudiant est un travail individuel.
 * **Dépôt :** [`deposit`] une version du travail d'un groupe : lien GitHub, archive, commentaire.
 * **Soumission :** [`submitted_for_eval`] acte par lequel le groupe rend son travail final. Elle retient le dernier dépôt.
 * **Note :** [`grade`] note sur 20 d'une compétence ciblée, pour une soumission.
 * **Commentaire collectif :** [`feedback`] appréciation écrite du formateur sur le travail du groupe, nuances individuelles comprises.
 * **Publication :** [`published_at`] moment où l'évaluation devient visible des étudiants.
 * **Appréciation :** [`follow_up_note`] texte daté écrit par un formateur sur le parcours d'un étudiant.
 * **État de suivi :** *(calculé)* historique de l'étudiant : projets, rendus, notes, moyennes par compétence (et plus tard absences).

<br>

# 5. Règles métier

---

## 5.1 Cursus

| ID | Règle | Source |
|---|---|---|
| RM-01 | Un utilisateur possède une identité unique, associée à son adresse email. | CDC |
| RM-02 | Un utilisateur est étudiant, formateur et/ou staff. Il possède au moins un de ces rôles et peut les cumuler. | CDC |
| RM-03 | Chaque membre du staff a un et un seul niveau d'administration : STD (par défaut), PEDAGO, MANAGE ou SUPADMIN. Les niveaux ne se cumulent pas. Le niveau se change sans changer le rôle. Une même action peut être autorisée à plusieurs niveaux. | US-ADM-001 à 010 |
| RM-04 | Le code étudiant est obligatoire et unique. Les codes formateur et staff sont facultatifs, et uniques lorsqu'ils sont renseignés. | — |
| RM-05 | Un étudiant a au plus un contrat d'alternance actif. Sans contrat actif, il est à plein temps. | — |
| RM-06 | La fin effective d'un contrat d'alternance est saisie à la main, par un membre du staff. | — |
| RM-07 | Un titre est soit un RNCP, soit une certification de l'école, jamais les deux. | — |
| RM-08 | Un titre est composé d'au moins une compétence. Le code d'une compétence est unique. | — |
| RM-09 | Un cursus prépare à un et un seul titre. | — |
| RM-10 | Un cursus est actif ou fermé. Un cursus fermé n'accueille plus de nouvelle promotion. | — |
| RM-11 | Un cursus accueille des alternants seulement, des étudiants à plein temps seulement, ou les deux (mixte). Ce mode peut rester non renseigné tant que l'école n'a pas décidé. | US-ADM-002 |
| RM-12 | Une promotion appartient à un et un seul cursus. | — |
| RM-13 | Une promotion indique son rang dans le cursus. Pour un cursus en années, le rang va de 1 à la durée. Pour un cursus en mois, de 1 à la durée divisée par 12, arrondie au-dessus (18 mois : 1re et 2e année). Pour une durée en semaines ou en jours, le rang est sans objet. | US-ADM-002 |
| RM-14 | L'année scolaire d'une promotion se calcule : année de sa date de début, puis année de sa date de fin. Elle n'est pas saisie. | CDC, US-ADM-010 |
| RM-15 | Un étudiant est inscrit dans une seule promotion à la fois. Il peut en changer au fil de son cursus (B1, B2, B3). | CDC, US-ADM-003 |
| RM-16 | L'historique des inscriptions est conservé : une inscription se termine, elle ne s'efface pas. | US-ADM-003 |
| RM-17 | Un formateur est affecté à zéro, une ou plusieurs promotions. Il n'accède qu'aux étudiants et aux données des promotions auxquelles il est affecté. | US-ADM-004, US-FORM-003, US-FORM-007 |

## 5.2 Évaluation

| ID | Règle | Source |
|---|---|---|
| RM-20 | Une promotion appartient à au moins une unité. Une unité réunit une ou plusieurs promotions. | — |
| RM-21 | Un projet de la bibliothèque comporte un titre, un énoncé, des consignes en texte simple, un lien vers son dossier de ressources, et cible au moins une compétence. | US-FORM-001 |
| RM-22 | Un projet de la bibliothèque peut être affecté plusieurs fois, y compris à la même unité. Chaque affectation a sa date d'ouverture et son échéance. | US-FORM-001, US-FORM-002 |
| RM-23 | Un projet affecté a un et un seul formateur responsable, affecté à au moins une promotion de l'unité. | US-FORM-001 |
| RM-24 | Les étudiants réalisent un projet affecté en groupe. Un groupe contient au moins un étudiant. Un étudiant n'appartient qu'à un seul groupe par projet affecté. | CDC, US-ETU-010 |
| RM-25 | La composition d'un groupe n'est pas historisée. Elle reste libre jusqu'à la soumission, puis elle est figée. Avant la soumission, un étudiant peut quitter son groupe, même s'il y a déjà déposé une version. | US-FORM-011 |
| RM-26 | Avant la soumission, un groupe peut faire plusieurs dépôts successifs. Seul un membre du groupe dépose, et le dépôt garde le nom de son auteur. Un dépôt n'est jamais modifié ni supprimé. Plus aucun dépôt n'est accepté après la soumission. | CDC, US-ETU-004 |
| RM-27 | Un groupe effectue une seule soumission finale par projet affecté. Elle retient le dernier dépôt. | US-ETU-004 |
| RM-28 | Un dépôt ou une soumission après l'échéance est accepté. Le rendu est alors « en retard ». | US-ETU-004, US-FORM-003 |
| RM-29 | Une soumission reçoit une note sur 20 pour chaque compétence ciblée par le projet. L'évaluation est terminée quand toutes sont notées. | CDC, US-FORM-004 |
| RM-30 | La note est collective : chaque étudiant du groupe en hérite, compétence par compétence. | Règle de l'école |
| RM-31 | Le formateur responsable évalue. S'il est empêché, un autre formateur peut évaluer à sa place : l'évaluateur réel est enregistré. | US-FORM-004 |
| RM-32 | Le formateur rédige un commentaire collectif sur le travail du groupe. Les nuances propres à un étudiant y sont écrites : elles sont donc lues par tout le groupe. | US-FORM-004 |
| RM-33 | Une évaluation n'est visible des étudiants qu'après sa publication. On ne publie qu'une évaluation terminée. | US-ETU-005, US-FORM-004 |
| RM-34 | Après publication, seul un administrateur peut corriger une évaluation. Chaque correction est tracée dans les journaux système. | — |

## 5.3 Suivi de l'étudiant

| ID | Règle | Source |
|---|---|---|
| RM-40 | La moyenne d'un étudiant par compétence se calcule à partir des notes publiées de ses groupes. C'est une information de progression, pas une validation. | US-ETU-005 |
| RM-41 | L'état de suivi d'un étudiant (projets, rendus, notes, moyennes) n'est pas saisi : il se calcule à partir des données existantes. Il est consultable par l'étudiant et par ses formateurs. | CDC, US-ETU-005, US-FORM-005 |
| RM-42 | Tout au long du cursus, un formateur peut rédiger des appréciations datées sur un étudiant. L'étudiant les lit. Une appréciation peut être modifiée ou complétée. | CDC Étape 1 |

<br>

# 6. Données calculées

---

Ces informations sont affichées par l'application mais **jamais saisies**. Elles se déduisent des données enregistrées (principe n° 2).

**L'année scolaire d'une promotion** (RM-14) : « année de début - année de fin ». Elle est calculée par la base elle-même, ce qui garantit qu'elle reste toujours cohérente avec les dates.

**La moyenne par compétence** (RM-40) et **l'état de suivi** (RM-41) : calculés à partir des notes publiées et des groupes de l'étudiant.

**L'état d'un rendu**, tel que l'étudiant le voit :

```
 [À rendre] ──dépôt──▶ [En cours] ──soumission──▶ [Soumis] ──notes──▶ [Corrigé] ──publication──▶ [Publié]
      │                    │                          ▲
      └──── échéance dépassée ────▶ [En retard] ──soumission──▶ [Soumis en retard]
```

 * **À rendre :** aucun dépôt, échéance non atteinte.
 * **En cours :** au moins un dépôt, pas de soumission.
 * **En retard :** pas de soumission, échéance dépassée. Le groupe peut encore déposer et soumettre.
 * **Soumis / Soumis en retard :** soumission avant ou après l'échéance, évaluation non terminée.
 * **Corrigé :** évaluation terminée, pas encore publiée. Pour l'étudiant, l'état affiché reste « Soumis ».
 * **Publié :** évaluation visible de l'étudiant.

<br>

# 7. Hors périmètre du prototype

---

Ces sujets sont identifiés et reportés en *Roadmap* :

 * **Organisation (niveau 3)** : cours, salles, calendrier, présence des formateurs, notifications. Les **tickets** (US-ETU-006, US-FORM-006) et une **assiduité minimale** (US-FORM-007) font partie du socle obligatoire du CDC : ils seront modélisés en premier.
 * Les **journaux système** (US-ADM-008) sont exigés, mais hors du modèle relationnel.
 * Des permissions détaillées action par action, au-delà du niveau d'administration.
 * L'alerte à l'échéance d'un contrat d'alternance.
 * L'historique des corrections d'évaluation, au-delà des journaux.
 * Les règles de gestion des appréciations (qui peut modifier, historique des versions).
 * Un second campus.

<br>

---

**Fin du document — IntraVerse Domaine V1.0**
