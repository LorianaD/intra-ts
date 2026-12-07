<h1><b>INTRAVERSE</b></h1>

---

MODÈLE CONCEPTUEL DES DONNÉES (MCD)
---

**Equipe projet : *Loriana-Jicé***

> **Document :** <u>Intraverse MCD Merise v0.5.2</u>  
> **Méthodologie :** Merise  
> **Auteur :** Jean-Christophe Gerace  
> **Dernière révision :** 05/12/2026  
> **Règles métier :** Intraverse Domaine v0.2  
> **Décisions de conception :** ADR Conception BDD  
> **Statut :** version de référence  
<br>

---

<br>

<u>**Comment lire le document ?**</u>

Le MCD traduit les règles métier en **entités**, **associations** et **cardinalités**. Il reste indépendant de toute base de données.

 ■ Les règles métier (`RM-xx`) sont définies dans le **document de domaine**. Le MCD les rappelle en italique, là où elles justifient un choix.  
 ■ Les contraintes conceptuelles (`C-xx`) traduisent ces règles dans le langage du modèle. Le MLD dira par quel mécanisme chacune est garantie.  
 ■ Les choix discutés (et les options écartées) sont expliqués dans l'**ADR Conception BDD** (`ADR-xx`).  
 ■ Chaque entité est décrite par son **dictionnaire des données** : libellé, nom de code en anglais, signification. Un MCD ne contient pas de clé étrangère : les liens entre entités passent par les **associations**.  
 ■ Le schéma de chaque niveau (entités, associations, cardinalités, identifiants soulignés) est fourni en image, réalisé avec draw.io.  
 ■ Le modèle est construit en 3 niveaux :
   - *Niveau 1 "Cursus"* : utilisateurs, rôles, titres, compétences, cursus, promotions — c'est le socle
   - *Niveau 2 "Évaluation et suivi"* : unités, projets, groupes, rendus, évaluations, appréciations
   - *Niveau 3 "Organisation"* : cours, calendrier, présences, tickets — *Roadmap*

<u>**Légende des codes**</u>

| Code | Signification |
|---|---|
| `US-ETU-xxx` | User Story **Étudiant**, 001 à 011 — *User Stories - Student.pdf* |
| `US-FORM-xxx` | User Story **Formateur**, 001 à 011 — *User Stories - Teacher.pdf* |
| `US-ADM-xxx` | User Story **Administrateur / Staff**, 001 à 010 — *User Stories - Admin.pdf* |
| `RM-xx` | Règle métier (Domaine v0.2) |
| `C-xx` | Contrainte conceptuelle (ce document) |
| `ADR-xx` | Décision de conception (ADR Conception BDD) |

<br>

Le vocabulaire (langage ubiquitaire) est défini dans le glossaire du document de domaine.

<br>

# **1. Niveau 1 — Cursus**

## Les utilisateurs et leurs rôles

**RM-01** | *Un utilisateur possède une identité unique, associée à son adresse email.*

| Utilisateur | `appuser` | *Chaque utilisateur a un compte pour accéder à l'intranet.* |
|---|---|---|
| **Champ** | **identifiant** | **Signification** |
| Identifiant | `appuser_id` | Identifiant unique de l'utilisateur. Ses rôles (étudiant, formateur, staff) le partagent. |
| Prénom | `first_name` | Prénom usuel. |
| Nom de famille | `last_name` | Nom de famille de l'étudiant, du formateur ou de l'employé. |
| Adresse mail | `email` | Adresse email de l'école. Unique, écrite en minuscules. |
| Mot de passe hashé | `password_hash` | Empreinte du mot de passe. Le mot de passe lui-même n'est jamais conservé. |
| Campus | `campus` | Le prototype ne connaît que le campus « Marseille », valeur par défaut. Les versions suivantes pourront intégrer d'autres campus. |
| Date de création | `created_at` | Date de création du compte. |

<br>

**RM-02** | *Un utilisateur est étudiant, formateur et/ou staff. Il possède au moins un de ces rôles et peut les cumuler.*

Chaque rôle est une **spécialisation** de l'utilisateur et partage son identifiant. La spécialisation est **totale** (au moins un rôle) et **inclusive** (un utilisateur peut cumuler les rôles).

```
                  appuser
               /     |     \
          student  teacher  staff
```

**RM-03** | *Un administrateur est un membre du staff à qui l'on a donné le droit d'administration.*  
**RM-04** | *Le code étudiant est obligatoire. Les codes formateur et staff sont facultatifs.*

<br>

L'administrateur n'est pas un quatrième rôle : c'est un **attribut du staff**. Ainsi, il est impossible d'être administrateur sans être membre du staff (ADR-03).

<br>

| Étudiant | `student` | *Utilisateur inscrit à une formation comme apprenant.* |
|---|---|---|
| **Champ** | **identifiant** | **Signification** |
| Identifiant | `student_id` | Identifiant de l'utilisateur, hérité de `appuser`. |
| Code étudiant | `student_code` | Numéro d'immatriculation de l'étudiant à l'école. Obligatoire et unique. |

<br>

| Formateur | `teacher` | *Utilisateur qui encadre et évalue des étudiants.* |
|---|---|---|
| **Champ** | **identifiant** | **Signification** |
| Identifiant | `teacher_id` | Identifiant de l'utilisateur, hérité de `appuser`. |
| Code formateur | `teacher_code` | Code interne du formateur. Facultatif tant que l'école n'a pas fixé de règle ; unique s'il est renseigné. |

<br>

| Staff | `staff` | *Utilisateur employé d'un service support.* |
|---|---|---|
| **Champ** | **identifiant** | **Signification** |
| Identifiant | `staff_id` | Identifiant de l'utilisateur, hérité de `appuser`. |
| Code staff | `staff_code` | Code interne de l'employé. Facultatif ; unique s'il est renseigné. |
| Administrateur | `admin` | Niveau de permission de l'employé, une seule valeur parmi Standard, Pédagogie, Management et Super-Admin (Standard par défaut). Une même action peut être autorisée à plusieurs niveaux dans le code. Standart par défaut. |

Des permissions cumulables sont prévues dans la Roadmap (table staff_permission). 

## L'alternance

**RM-05** | *Un étudiant a au plus un contrat d'alternance actif. Sans contrat actif, il est à plein temps.*  
**RM-06** | *La fin effective d'un contrat est saisie à la main, par un membre du staff.*

Un étudiant peut trouver une alternance en cours d'année, ou en changer : il peut donc avoir plusieurs contrats au cours de sa scolarité, mais un seul actif à la fois.

<br>

| Contrat d'alternance | `apprentice_contract` | *Contrat de travail qui fait d'un étudiant un alternant.* |
|---|---|---|
| **Champ** | **identifiant** | **Signification** |
| Identifiant | `contract_id` | Identifiant unique du contrat. |
| Numéro de contrat | `contract_immat` | Numéro administratif du contrat. |
| Date de début | `start_at` | Début du contrat. |
| Date de fin prévue | `finish_at` | Fin prévue au contrat. |
| Date de fin effective | `terminated_at` | Fin réelle ou rupture anticipée, saisie par le staff. Tant qu'elle est vide, le contrat est actif. |

## Les titres et les compétences

**RM-07** | *Un titre est soit un RNCP, soit une certification de l'école, jamais les deux.*  
**RM-08** | *Un titre est composé d'au moins une compétence. Le code d'une compétence est unique.*

<br>

| Titre | `graduation` | *Diplôme visé : titre RNCP ou certification propre à l'école.* |
|---|---|---|
| **Champ** | **identifiant** | **Signification** |
| Identifiant | `graduation_id` | Identifiant unique du titre. |
| Code RNCP | `rncp_code` | Code du titre au Répertoire national. Renseigné seulement s'il n'y a pas de code école. |
| Code école | `custom_code` | Code d'une certification propre à l'école. Renseigné seulement s'il n'y a pas de code RNCP. |
| Libellé | `label` | Nom du titre. |
| Description | `description` | Présentation du titre. |
| Valable depuis | `avail_since` | Début de validité du titre. |
| Valable jusqu'au | `avail_until` | Fin de validité du titre. |
| Intégré le | `integrated_at` | Date à laquelle l'école a intégré le titre à ses cursus. |
| Niveau | `level` | Niveau de qualification du titre. |

<br>

| Compétence | `skill` | *Savoir-faire du référentiel d'un titre.* |
|---|---|---|
| **Champ** | **identifiant** | **Signification** |
| Identifiant | `skill_id` | Identifiant unique de la compétence. |
| Code | `code` | Code de la compétence, référencé par France Compétences. Unique. |
| Libellé | `label` | Intitulé de la compétence. |
| Description | `description` | Ce que la compétence recouvre. |

<br>

## Les cursus et les promotions

**RM-09** | *Un cursus prépare à un et un seul titre.*  
**RM-10** | *Un cursus fermé n'accueille plus de nouvelle promotion.*  
**RM-11** | *Un cursus accueille des alternants seulement, des étudiants à plein temps seulement, ou les deux. Ce mode peut rester non renseigné.*

<br>

| Cursus | `school_program` | *Formation d'une durée donnée qui prépare à un titre.* |
|---|---|---|
| **Champ** | **identifiant** | **Signification** |
| Identifiant | `program_id` | Identifiant unique du cursus. |
| Libellé | `label` | Nom du cursus (ex. « Bachelor Développement logiciel »). |
| Description | `description` | Présentation du cursus. |
| Durée | `duration_value` | Valeur de la durée : 3, 18, 24... |
| Unité de durée | `duration_unit` | Unité de la durée : jour, semaine, mois ou année. |
| Mode | `study_mode` | Alternance seule (`WORK_STUDY_ONLY`), temps plein seul (`FULL_TIME_ONLY`) ou les deux (`MIXED`). Vide tant que l'école n'a pas décidé (ADR-07). |
| Date de création | `created_at` | Date d'ouverture du cursus. |
| Date de fermeture | `closed_at` | Date à laquelle le cursus a été fermé. Vide si le cursus est actif. |

<br>

**RM-12** | *Une promotion appartient à un et un seul cursus.*  
**RM-13** | *Une promotion indique son rang dans le cursus (1re, 2e, 3e année...), sauf pour une formation courte.*  
**RM-14** | *L'année scolaire d'une promotion se calcule à partir de ses dates. Elle n'est pas saisie.*

<br>

| Promotion | `cohort` | *Classe d'un cursus sur une période donnée.* |
|---|---|---|
| **Champ** | **identifiant** | **Signification** |
| Identifiant | `cohort_id` | Identifiant unique de la promotion. |
| Nom | `name` | Nom court (ex. « B3 Log »). |
| Libellé | `label` | Nom complet (ex. « Bachelor 3 Développement logiciel »). |
| Rang dans le cursus | `year_num` | 1re, 2e, 3e année... Permet de réunir toutes les promotions d'un même rang. Vide pour une formation courte, quand le rang n'a pas de sens (ADR-06). |
| Date de début | `start_at` | Début de la promotion. |
| Date de fin | `end_at` | Fin de la promotion. |

<br>

L'**année scolaire** n'est pas un attribut : elle se déduit de `start_at` et `end_at` (« 2026-2027 »). L'enregistrer créerait une redondance, et donc un risque d'incohérence. Elle sera calculée par la base au niveau du MPD (ADR-05).

## Les inscriptions et les affectations

**RM-15** | *Un étudiant est inscrit dans une seule promotion à la fois. Il peut en changer au fil de son cursus.*  
**RM-16** | *L'historique des inscriptions est conservé.*

<br>

| Inscription | `enrollment` | *Rattachement daté d'un étudiant à une promotion.* |
|---|---|---|
| **Champ** | **identifiant** | **Signification** |
| Identifiant | `enrollment_id` | Identifiant unique de l'inscription. |
| Date d'inscription | `enrolled_at` | Début de l'inscription dans la promotion. |
| Date de fin | `end_at` | Fin de l'inscription. Vide tant qu'elle est active. |
| Commentaires | `comments` | Remarques administratives sur l'inscription. |
| Statut | `status` | Active, terminée, abandonnée ou archivée (`active`, `completed`, `withdrawn`, `archived`). |

<br>

**RM-17** | *Un formateur est affecté à zéro, une ou plusieurs promotions. Il n'accède qu'aux données de ses promotions.*

L'affectation d'un formateur à une promotion est une association N,N qui porte une propriété :

| Affectation | `IsAssignedTo` | *Association entre un formateur et une promotion.* |
|---|---|---|
| **Propriété** | **identifiant** | **Signification** |
| Date d'affectation | `assigned_at` | Date à laquelle le formateur a été affecté à la promotion. |

<br>

## Relations du niveau 1

*Un cursus prépare à un seul titre. Un titre peut être préparé par plusieurs cursus.*

    school_program (1,1) ——— Targets ——— (0,N) graduation

*Un titre est composé d'au moins une compétence. Une compétence peut appartenir à plusieurs titres.*

    graduation (1,N) ——— Contains ——— (0,N) skill

*Une promotion appartient à un seul cursus. Un cursus a au moins une promotion.*

    cohort (1,1) ——— BelongsTo ——— (1,N) school_program

*Une inscription concerne un seul étudiant. Un étudiant a une ou plusieurs inscriptions successives.*

    enrollment (1,1) ——— Concerns ——— (1,N) student

*Une inscription concerne une seule promotion. Une promotion compte zéro ou plusieurs inscriptions.*

    enrollment (1,1) ——— Concerns ——— (0,N) cohort

*Un contrat concerne un seul étudiant. Un étudiant a zéro ou plusieurs contrats au cours de sa scolarité.*

    apprentice_contract (1,1) ——— Concerns ——— (0,N) student

*Un formateur est affecté à zéro ou plusieurs promotions. Une promotion reçoit zéro ou plusieurs formateurs.*

    teacher (0,N) ——— IsAssignedTo [assigned_at] ——— (0,N) cohort

Une promotion est créée avant que son équipe pédagogique soit connue : c'est pourquoi elle peut n'avoir encore aucun formateur.

## Contraintes du niveau 1

| ID | Contrainte | Règle |
|---|---|---|
| C-01 | Tout utilisateur a au moins un rôle : étudiant, formateur ou staff. | RM-02 |
| C-02 | Seul un membre du staff peut être administrateur (garanti par la structure). | RM-03 |
| C-03 | Le code étudiant est obligatoire et unique. Les codes formateur et staff sont uniques lorsqu'ils sont renseignés. | RM-04 |
| C-04 | Un étudiant a au plus un contrat d'alternance actif. | RM-05 |
| C-05 | Un titre a soit un code RNCP, soit un code école : exactement un des deux. | RM-07 |
| C-06 | Un titre contient au moins une compétence. Le code d'une compétence est unique. | RM-08 |
| C-07 | Un cursus fermé n'accepte plus de nouvelle promotion. | RM-10 |
| C-08 | `year_num` est vide, ou compris entre 1 et la durée du cursus exprimée en années (arrondie au-dessus pour une durée en mois). Il est vide pour une durée en semaines ou en jours. | RM-13 |
| C-09 | Une promotion commence avant de finir. | RM-14 |
| C-10 | Un étudiant n'a qu'une inscription active, et ses périodes d'inscription ne se chevauchent pas. | RM-15 |
| C-11 | Une inscription n'est jamais supprimée : elle se termine. | RM-16 |
| C-12 | Un formateur n'est affecté qu'une fois à une même promotion (garanti par la structure). | RM-17 |

## Schéma du niveau 1

![Diagramme du niveau 1](MCD_niv1_0.5.2.drawio.png)

*Schéma Merise réalisé avec draw.io : entités en rectangles, identifiants soulignés, associations en ellipses avec leurs cardinalités.  
Source : `MCD_diagramme_niv1-0.5.2.drawio`.*

<br><br>

---

# **2. Niveau 2 — Évaluation et suivi**

## Les unités

**RM-20** | *Une promotion appartient à au moins une unité. Une unité réunit une ou plusieurs promotions.*

En temps normal, une unité est formée d'une seule promotion. Elle permet aussi de réunir plusieurs promotions autour d'enseignements communs, par exemple les 2e années web et logiciel.

<br>

| Unité | `unit` | *Regroupement d'une ou plusieurs promotions autour d'enseignements communs.* |
|---|---|---|
| **Champ** | **identifiant** | **Signification** |
| Identifiant | `unit_id` | Identifiant unique de l'unité. |
| Libellé | `label` | Nom de l'unité (ex. « Tronc commun 2e année »). |
| Date de création | `created_at` | Date de création de l'unité. |
| Date de fermeture | `closed_at` | Date à laquelle l'unité a été fermée. Vide si elle est active. |

<br>

## Les projets

**RM-21** | *Un projet comporte un titre, un énoncé, des consignes en texte simple, un lien vers son dossier de ressources, et cible au moins une compétence.*

La bibliothèque contient les sujets réutilisables. Le contenu complet du sujet (énoncé détaillé, cahier des charges, documentation) reste dans son dossier de ressources : IntraVerse n'en garde que le lien.

<br>

| Projet | `project_lib` | *Sujet pédagogique de la bibliothèque, réutilisable d'une promotion à l'autre.* |
|---|---|---|
| **Champ** | **identifiant** | **Signification** |
| Identifiant | `project_id` | Identifiant unique du projet. |
| Titre | `title` | Titre du projet. |
| Énoncé | `subject` | Énoncé court du sujet. |
| Consignes | `instructions` | Consignes de réalisation, en texte simple. |
| Dossier de ressources | `resource_url` | Lien vers le répertoire du sujet : énoncé complet, cahier des charges, documentation. |

<br>

**RM-22** | *Un projet peut être affecté plusieurs fois, y compris à la même unité.*  
**RM-23** | *Un projet affecté a un seul formateur responsable, affecté à au moins une promotion de l'unité.*

Affecter un projet de la bibliothèque à une unité crée un **projet affecté**, avec ses propres dates.

<br>

| Projet affecté | `unit_project` | *Projet de la bibliothèque donné à une unité, avec ses dates.* |
|---|---|---|
| **Champ** | **identifiant** | **Signification** |
| Identifiant | `unit_project_id` | Identifiant unique du projet affecté. |
| Date d'ouverture | `open_at` | Date à partir de laquelle les étudiants voient le projet. |
| Échéance | `deadline` | Date limite de rendu. Un rendu après cette date reste accepté, il est « en retard ». |
| Date de clôture | `closed_at` | Date à laquelle le projet est clos. Vide tant qu'il est en cours. |

<br>

## Les groupes

**RM-24** | *Un groupe contient au moins un étudiant. Un étudiant n'appartient qu'à un seul groupe par projet affecté.*  
**RM-25** | *La composition d'un groupe est figée au plus tard à la soumission.*

Un groupe d'un seul étudiant représente un travail individuel. Le *front-end* pourra inviter les étudiants à fixer leur groupe quelques jours avant l'échéance.

<br>

| Groupe | `group` | *Étudiants qui réalisent ensemble un projet affecté.* |
|---|---|---|
| **Champ** | **identifiant** | **Signification** |
| Identifiant | `group_id` | Identifiant unique du groupe. |
| Libellé | `label` | Nom du groupe. |
| Date de création | `created_at` | Date de création du groupe. |

<br>

## Les dépôts et la soumission

**RM-26** | *Avant la soumission, un groupe peut faire plusieurs dépôts. Un dépôt n'est jamais modifié ni supprimé.*  
**RM-27** | *Un groupe effectue une seule soumission finale. Elle retient le dernier dépôt.*  
**RM-28** | *Un rendu après l'échéance est accepté. Il est alors « en retard ».*

Le métier distingue deux actes : **déposer** une version de son travail, et **soumettre** son travail final. Le dépôt garde l'historique des versions ; la soumission marque le rendu officiel (ADR-10).

<br>

| Dépôt | `deposit` | *Une version du travail d'un groupe.* |
|---|---|---|
| **Champ** | **identifiant** | **Signification** |
| Identifiant | `deposit_id` | Identifiant unique du dépôt. |
| Numéro de version | `version_num` | 1, 2, 3... pour un même groupe. Incrémentation automatique. |
| Date de dépôt | `deposited_at` | Date et heure du dépôt. |
| Lien GitHub | `repository_url` | Adresse du dépôt GitHub du groupe. |
| Archive | `archive_path` | Chemin de l'archive déposée. Le fichier est stocké hors de la base. |
| Commentaire | `comment` | Message de l'étudiant qui accompagne la version. |

<br>

| Soumission | `submitted_for_eval` | *Rendu final d'un groupe, transmis pour évaluation.* |
|---|---|---|
| **Champ** | **identifiant** | **Signification** |
| Identifiant | `submission_id` | Identifiant unique de la soumission. |
| Date de soumission | `submitted_at` | Date et heure du clic sur « Soumettre ». Comparée à l'échéance, elle dit si le rendu est en retard. |
| Date d'évaluation | `evaluated_at` | Renseignée quand toutes les compétences ciblées sont notées. |
| Commentaire collectif | `feedback` | Appréciation écrite du formateur sur le travail du groupe, nuances individuelles comprises. |
| Date de publication | `published_at` | Renseignée quand l'évaluation devient visible des étudiants. |

<br>

« En retard » n'est pas un attribut : il se déduit de la date de soumission et de l'échéance.

## L'évaluation

**RM-29** | *Une soumission reçoit une note sur 20 pour chaque compétence ciblée par le projet.*  
**RM-30** | *La note est collective : chaque étudiant du groupe en hérite.*  
**RM-31** | *L'évaluateur réel est enregistré.*  
**RM-32** | *Le commentaire collectif contient aussi les nuances propres à chaque étudiant.*  
**RM-33** | *Une évaluation n'est visible qu'après sa publication. On ne publie qu'une évaluation terminée.*  
**RM-34** | *Après publication, seul un administrateur peut corriger une évaluation.*

La note ne peut pas être un attribut de la soumission : une soumission est notée sur **plusieurs** compétences. La note dépend à la fois de la soumission et de la compétence, elle est donc portée par l'association `Evaluates`.

<br>

| Évaluation | `Evaluates` | *Association entre une soumission et une compétence ciblée.* |
|---|---|---|
| **Propriété** | **identifiant** | **Signification** |
| Note | `grade` | Note sur 20 de la compétence, commune à tous les membres du groupe. |

<br>

Le commentaire collectif, lui, ne dépend que de la soumission : c'est un attribut (`feedback`).

La date de publication dit à la fois **si** l'évaluation est publiée (renseignée ou non) et **quand**. Le tableau de bord de l'étudiant pourra s'en servir (« nouvelle évaluation »).

Une correction après publication ne crée pas de donnée nouvelle : elle est tracée dans les journaux système (ADR-15).

## Le suivi de l'étudiant

**RM-40** | *La moyenne d'un étudiant par compétence se calcule à partir des notes publiées.*  
**RM-41** | *L'état de suivi de l'étudiant se calcule à partir des données existantes.*  
**RM-42** | *Un formateur rédige des appréciations datées sur un étudiant. L'étudiant les lit. Elles peuvent être modifiées.*

Le suivi a deux parties de nature différente :

 * l'**état de suivi** (projets, rendus, notes, moyennes) existe déjà dans la base : il ne crée **aucune entité**, il sera une vue au MLD ;
 * les **appréciations** du formateur sont une information nouvelle, saisie : elles forment une entité.

<br>

| Appréciation | `follow_up_note` | *Texte daté écrit par un formateur sur le parcours d'un étudiant.* |
|---|---|---|
| **Champ** | **identifiant** | **Signification** |
| Identifiant | `note_id` | Identifiant unique de l'appréciation. |
| Date de rédaction | `written_at` | Date à laquelle l'appréciation a été écrite. |
| Date de modification | `updated_at` | Date de la dernière modification. Vide tant que l'appréciation n'a pas été modifiée. |
| Contenu | `content` | Texte de l'appréciation. |

<br>

Une appréciation porte sur le parcours de l'étudiant, pas sur un rendu : elle n'est pas rattachée à un projet.

<br>

## Relations du niveau 2

*Une unité réunit une ou plusieurs promotions. Une promotion appartient à une ou plusieurs unités.*

    unit (1,N) ——— Gathers ——— (1,N) cohort

*Un projet de la bibliothèque cible au moins une compétence. Une compétence peut être ciblée par plusieurs projets.*

    project_lib (1,N) ——— Covers ——— (0,N) skill

*Un projet affecté vient d'un seul projet de la bibliothèque. Un projet peut être affecté plusieurs fois.*

    unit_project (1,1) ——— IsAssignedAs ——— (0,N) project_lib

*Un projet affecté concerne une seule unité. Une unité reçoit zéro ou plusieurs projets.*

    unit_project (1,1) ——— Receives ——— (0,N) unit

*Un projet affecté a un seul formateur responsable. Un formateur est responsable de zéro ou plusieurs projets.*

    unit_project (1,1) ——— IsManagedBy ——— (0,N) teacher

*Un groupe travaille sur un seul projet affecté. Un projet affecté est réalisé par zéro ou plusieurs groupes.*

    group (1,1) ——— WorksOn ——— (0,N) unit_project

*Un groupe contient un ou plusieurs étudiants. Un étudiant appartient à plusieurs groupes, sur des projets différents.*

    group (1,N) ——— Includes ——— (0,N) student

*Un dépôt appartient à un seul groupe. Un groupe fait zéro ou plusieurs dépôts.*

    deposit (1,1) ——— Deposits ——— (0,N) group

*Un dépôt est fait par un seul étudiant, membre du groupe. Un étudiant fait zéro ou plusieurs dépôts.*

    deposit (1,1) ——— IsDepositedBy ——— (0,N) student

*Un groupe effectue au plus une soumission. Une soumission vient d'un seul groupe.*

    group (0,1) ——— Submits ——— (1,1) submitted_for_eval

*Une soumission retient un seul dépôt. Un dépôt est retenu au plus une fois.*

    submitted_for_eval (1,1) ——— Retains ——— (0,1) deposit

*Une soumission est évaluée par au plus un formateur (aucun tant que la correction n'a pas commencé).*

    submitted_for_eval (0,1) ——— EvaluatedBy ——— (0,N) teacher

*Une soumission est notée sur ses compétences ciblées. La note est portée par l'association.*

    submitted_for_eval (0,N) ——— Evaluates [grade] ——— (0,N) skill

*Une appréciation concerne un seul étudiant et est écrite par un seul formateur.*

    follow_up_note (1,1) ——— IsAbout ——— (0,N) student
    follow_up_note (1,1) ——— IsWrittenBy ——— (0,N) teacher

<br>

Chaîne de l'étudiant à son évaluation et à son suivi :
---

![Workflow Evaluation](Workflow_evaluation_mcd_0.5.2.png)

<br>


## Contraintes du niveau 2

| ID | Contrainte | Règle |
|---|---|---|
| C-20 | Une unité contient au moins une promotion ; une promotion appartient à au moins une unité. | RM-20 |
| C-21 | Un projet de la bibliothèque cible au moins une compétence. | RM-21 |
| C-22 | Le formateur responsable d'un projet affecté est affecté à au moins une promotion de l'unité. | RM-23 |
| C-23 | Un étudiant n'appartient qu'à un groupe par projet affecté. Un groupe contient au moins un étudiant. | RM-24 |
| C-24 | La composition d'un groupe ne change plus après sa soumission. | RM-25 |
| C-25 | Un dépôt n'est ni modifié ni supprimé. Aucun dépôt n'est accepté après la soumission. L'auteur d'un dépôt est membre du groupe. | RM-26 |
| C-26 | Un groupe soumet au plus une fois. Le dépôt retenu appartient au groupe qui soumet. | RM-27 |
| C-27 | Une seule note par compétence et par soumission. Les compétences notées sont celles ciblées par le projet. | RM-29 |
| C-28 | Une évaluation est terminée seulement si toutes les compétences ciblées sont notées et si un évaluateur est désigné. | RM-29, RM-31 |
| C-29 | Une évaluation n'est publiée que si elle est terminée. | RM-33 |
| C-30 | Après publication, seul un administrateur modifie une évaluation, et chaque modification est journalisée. | RM-34 |

## Schéma du niveau 2

![Diagramme du niveau 2](MCD_niv2_0.5.2.drawio.png)

*Schéma Merise réalisé avec draw.io. Source : `MCD_diagramme_niv2-v0.x.drawio`.*

<br><br>

---

# **3. Niveau 3 — Organisation** *(Roadmap)*

Le niveau 3 sera modélisé après validation des niveaux 1 et 2. Il portera sur les cours et les salles, le calendrier, les présences, les tickets et les notifications.

Deux sujets font partie du **socle obligatoire** du CDC et seront modélisés en premier, sous une forme simple :

 * les **tickets** d'assistance (US-ETU-006, US-FORM-006) ;
 * l'**assiduité** visible par le formateur (US-FORM-007).

Les **journaux système** (US-ADM-008) sont exigés, mais restent hors du modèle relationnel (fichiers JSON ou base NoSQL).

<br>

---

**Fin du document — Intraverse MCD Merise v0.5.2**
