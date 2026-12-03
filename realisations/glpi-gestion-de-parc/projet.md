---
titre: "Gestion de parc et support avec GLPI"
resume: "Installation et sécurisation d'un serveur GLPI 11 sur Debian 13, inventaire automatique des postes Windows avec GLPI Agent, traitement complet d'un incident et suivi du projet avec un diagramme de Gantt."
organisation: "TP de BTS SIO – Lycée Marie Curie, Tarbes (salle laboratoire réseau)"
periode: formation
domaine: gestion-parc
date_debut: 2026-11-26
date_fin: 2026-12-03
technologies: [GLPI 11, GLPI Agent, Debian 13, Apache, PHP 8.4, MariaDB, VMware, SSH]
competences:
  - patrimoine
  - incidents
  - mise-a-disposition
  - mode-projet
legendes:
  00-schema-architecture.png: "Schéma d'architecture : postes clients avec GLPI Agent, navigateur et serveur SRV-GLPI"
  07-apache-php.png: "Activation du site Apache, de PHP-FPM et durcissement des cookies de session"
  08-prerequis-glpi.png: "Vérification des prérequis par l'installateur de GLPI : tous les points requis et de sécurité sont validés"
  11-tableau-de-bord-securise.png: "Tableau de bord après sécurisation : plus d'alerte sur les mots de passe par défaut"
  13-agent-cible-serveur.png: "Installation de GLPI Agent 1.19 : le serveur GLPI est déclaré comme cible distante"
  14a-agent-page-locale.png: "Page locale de l'agent (127.0.0.1:62354), qui permet de forcer un inventaire"
  15-liste-ordinateurs.png: "Liste des ordinateurs : le poste S226P24 est remonté automatiquement"
  16-fiche-ordinateur.png: "Fiche du poste S226P24 remplie par l'inventaire natif de GLPI"
  18-logiciels.png: "Logiciels du poste inventoriés automatiquement (version, date d'installation, architecture)"
  21-habilitation-technicien-admin.png: "Habilitation du technicien : profil Admin sur l'entité racine"
  22-imprimante-affectee.png: "Imprimante IMP-SECRETARIAT créée et affectée à l'utilisateur"
  24-formulaire-incident.png: "Signalement de l'incident par l'utilisateur depuis le portail Self-Service"
  26-ticket-attribue.png: "Ticket qualifié et attribué au technicien : statut « En cours (Attribué) », priorité haute"
  28-suivi-et-tache.png: "Suivi envoyé à l'utilisateur et tâche de diagnostic de 15 minutes"
  29-solution-resolu.png: "Solution apportée par le technicien : ticket résolu"
  30-ticket-clos-utilisateur.png: "Validation de la solution par l'utilisateur : ticket clos"
  33-taches-projet.png: "Projet « Mise en place du service GLPI » découpé en 7 tâches"
  36-gantt-final.png: "Diagramme de Gantt du projet (plugin Gantt 1.3.5)"
e6: false
brouillon: false
---

## Objectif et contexte

Une organisation doit connaître à tout moment la composition de son parc
informatique (matériels, logiciels, garanties) et suivre les demandes
d'assistance de ses utilisateurs. C'est le rôle d'un outil de gestion des
services informatiques (ITSM), comme le recommande le référentiel ITIL.

Ce TP simule cette situation dans la salle laboratoire réseau du lycée : une
machine virtuelle joue le rôle du serveur, et les postes Windows de la salle
celui du parc de l'organisation. L'objectif est de mettre en service GLPI
(Gestion Libre de Parc Informatique), d'automatiser l'inventaire avec GLPI
Agent, puis d'utiliser l'outil pour traiter un incident et suivre le projet.

## Architecture

![Schéma d'architecture du TP GLPI](images/00-schema-architecture.webp)

| Élément | Configuration |
|---|---|
| Serveur | SRV-GLPI, machine virtuelle VMware Workstation, Debian 13 sans interface graphique, 2 vCPU, 20 Go de disque |
| Réseau | carte en pont, adresse 192.168.1.107/24 sur le réseau de la salle |
| Services | Apache 2.4, PHP 8.4-FPM, MariaDB 11.8, GLPI 11.0.8 et plugin Gantt 1.3.5 |
| Clients | postes Windows 11 de la salle avec GLPI Agent 1.19 |
| Administration | à distance en SSH depuis PowerShell |

J'ai installé Debian sans environnement de bureau, avec seulement le serveur SSH
et les utilitaires usuels : un serveur n'a pas besoin d'interface graphique, ce
qui économise des ressources et réduit la surface d'attaque.

## Déploiement du serveur

1. **Pile web** : installation d'Apache, de MariaDB et de PHP 8.4-FPM avec les extensions demandées par GLPI.
2. **Base de données** : création de la base `glpi` et d'un utilisateur dédié `glpi_adm` qui n'a des droits que sur cette base (principe du moindre privilège).
3. **Installation de GLPI 11.0.8** : téléchargement depuis le dépôt officiel, puis déplacement de la configuration (`/etc/glpi`), des données (`/var/lib/glpi`) et des journaux (`/var/log/glpi`) **en dehors du dossier publié** par le serveur web. Les fichiers sensibles ne sont ainsi pas accessibles depuis un navigateur, et les sauvegardes sont plus simples.
4. **Serveur web** : hôte virtuel Apache dont la racine est le dossier `public/` de GLPI, réécriture des adresses vers le routeur de GLPI, et transmission des fichiers PHP à PHP-FPM.
5. **Durcissement de PHP** : cookies de session en `httponly` (protection contre le vol de cookie par une faille XSS) et `SameSite=Lax` (protection contre les attaques CSRF).
6. **Installation web** : tous les prérequis requis et de sécurité sont validés. Seule l'extension LDAP, utile pour s'authentifier avec un annuaire de type Active Directory, est signalée comme facultative.

## Sécurisation après l'installation

- désactivation des données de démonstration ;
- suppression du fichier `install/install.php`, qui permettrait de relancer l'installation et d'écraser la base ;
- changement des mots de passe des quatre comptes créés par défaut (glpi, tech, normal, post-only) : l'alerte de sécurité du tableau de bord disparaît.

## Intégration de GLPI Agent

J'ai d'abord activé l'inventaire natif de GLPI (volumes, logiciels, moniteurs,
imprimantes, antivirus, composants), avec une fréquence de 24 heures. J'ai
ensuite installé GLPI Agent 1.19 sur un poste Windows de la salle, en indiquant
le serveur `http://192.168.1.107/` comme cible distante, puis forcé un premier
inventaire depuis la page locale de l'agent (`http://127.0.0.1:62354`).

## Fonctionnalités configurées

### Inventaire

Le poste S226P24 (Dell OptiPlex 5080, Windows 11 Entreprise, Intel Core
i5-10500) est apparu avec une fiche remplie automatiquement : 24 composants,
3 volumes, 328 logiciels avec leur version et leur date d'installation, les
ports réseau et l'antivirus. Le tableau de bord se met à jour à chaque
inventaire, sans aucune saisie manuelle.

### Profils et utilisateurs

| Compte | Profil GLPI | Ce qu'il peut faire |
|---|---|---|
| `dacol` | Self-Service | créer et suivre ses propres tickets depuis un portail simplifié |
| `tech.dacol` | Admin | gérer le parc, les tickets et les utilisateurs |
| `glpi` | Super-Admin | administrer GLPI et répartir les tickets |

Pour préparer l'incident, j'ai créé l'imprimante réseau `IMP-SECRETARIAT`
(HP LaserJet Pro M404dn) et je l'ai affectée à l'utilisateur `dacol`.

### Traitement d'un ticket d'incident

Le scénario s'inspire d'une panne courante : après une coupure de courant,
l'imprimante du secrétariat apparaît « hors connexion » et les impressions
restent bloquées.

1. **Signalement** : depuis le portail Self-Service, l'utilisateur décrit les symptômes. L'imprimante lui est proposée automatiquement, car elle lui est affectée. Le ticket est créé au statut « Nouveau ».
2. **Qualification et attribution** : l'administrateur classe le ticket en incident, catégorie « Imprimante ». Avec une urgence haute et un impact moyen, GLPI calcule une **priorité haute**. Le ticket est attribué au technicien et passe à « En cours (Attribué) ».
3. **Diagnostic** : le technicien envoie un suivi à l'utilisateur, puis enregistre une tâche de 15 minutes. L'ancienne adresse de l'imprimante (192.168.1.50) ne répond plus au ping : après la coupure, le serveur DHCP lui a attribué 192.168.1.87, alors que le poste imprime toujours vers l'ancienne adresse.
4. **Solution** : réservation DHCP sur l'adresse MAC de l'imprimante pour qu'elle garde toujours 192.168.1.50, redémarrage, vidage de la file d'attente, page de test réussie. Cette solution traite la **cause** de la panne, pas seulement son symptôme. Le ticket passe à « Résolu ».
5. **Clôture** : l'utilisateur valide la solution depuis son portail, et le ticket est clos.

Le ticket suit ainsi le cycle de vie complet recommandé par ITIL : Nouveau,
En cours, Résolu, puis Clos.

### Gestion de projet

J'ai créé le projet « Mise en place du service GLPI », du 26 novembre au
8 décembre 2026, avec le technicien comme responsable. Il est découpé en
7 tâches : préparation du serveur, installation d'Apache, MariaDB et PHP,
installation et sécurisation de GLPI, déploiement de l'agent, création des
utilisateurs, test du helpdesk, puis documentation et portfolio.

Le diagramme de Gantt n'est plus intégré nativement à GLPI 11. J'ai donc
installé le plugin Gantt 1.3.5 de Teclib'. Comme la Marketplace demande un
enregistrement GLPI Network, je l'ai installé manuellement : téléchargement de
l'archive, extraction dans le dossier `plugins/`, droits pour `www-data`, puis
activation dans la configuration.

## Difficultés rencontrées et solutions

| Difficulté | Solution apportée |
|---|---|
| Après le premier envoi de l'agent, la liste des ordinateurs restait vide. | J'ai consulté le journal d'accès d'Apache : il montrait une requête `POST` de l'agent avec le code 200, donc le réseau et l'agent fonctionnaient. Le problème venait de GLPI : l'activation de l'inventaire n'était pas encore prise en compte. Après avoir vérifié et enregistré ce réglage, puis forcé un nouvel inventaire, le poste est apparu. |
| « Permission non accordée » pendant l'extraction du plugin Gantt. | Les commandes avaient été lancées avec un utilisateur sans privilèges. Je les ai relancées en root après `su -`. |
| Des tâches du projet avaient été créées comme des projets séparés. | Je les ai mises à la corbeille et recréées depuis l'onglet « Tâches de projet » du projet. |
| Dans le Gantt, toutes les tâches s'affichaient le même jour avec une durée nulle. | En passant une tâche à 100 %, GLPI remplit les dates réelles avec la date du jour. J'ai corrigé les dates réelles de chaque tâche pour obtenir un diagramme cohérent. |

## Pistes d'amélioration pour une mise en production

- Donner au serveur une **adresse IP fixe** (ou une réservation DHCP) : un serveur ne doit pas changer d'adresse, sinon les agents ne peuvent plus le joindre.
- Utiliser un **mot de passe root robuste** et interdire la connexion root en SSH. En TP, un mot de passe simple suffisait.
- Passer GLPI en **HTTPS** avec un certificat, pour chiffrer les identifiants échangés.
- Mettre en place une **sauvegarde automatique** de la base et des dossiers de données, et tester la restauration.

## Bilan des compétences acquises

- **Gérer le patrimoine informatique** : inventaire automatisé du matériel et des logiciels avec GLPI Agent, affectation d'un matériel à un utilisateur, habilitations différentes selon les profils.
- **Répondre aux incidents et aux demandes d'assistance** : traitement d'un incident de bout en bout, de sa qualification (type, catégorie, urgence, impact, priorité) à sa clôture validée par l'utilisateur, en passant par l'attribution, le suivi et le temps passé.
- **Mettre à disposition des utilisateurs un service informatique** : installation, configuration et sécurisation d'un service web (Apache, PHP-FPM, MariaDB, GLPI) accessible depuis le réseau, avec un portail adapté à chaque type d'utilisateur.
- **Travailler en mode projet** : découpage du projet en tâches, planification prévue et réelle, suivi de l'avancement avec un diagramme de Gantt.

## Bilan personnel

Ce TP m'a fait découvrir le travail d'un service informatique de l'intérieur :
installer un serveur sous Linux en ligne de commande, le sécuriser, puis
l'utiliser comme le ferait un technicien. La panne la plus instructive a été
celle de l'inventaire vide : plutôt que de tout réinstaller, la lecture des
journaux d'Apache m'a permis de savoir précisément où chercher.
