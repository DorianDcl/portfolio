---
# Fiche préparée d'après la grille du portfolio (point 3.1) et le TP « La gestion de parc informatique ».
# Elle reste en brouillon (invisible sur le site) tant que le TP n'est pas terminé.
titre: "Gestion de parc et support avec GLPI"
resume: "Installation d'un serveur GLPI 11 sur Debian, remontée automatique de l'inventaire des postes Windows avec GLPI Agent et traitement d'incidents."
organisation: "TP de BTS SIO – Lycée Marie Curie, Tarbes (salle laboratoire réseau)"
periode: formation
domaine: gestion-parc
# Mets la date du premier jour du TP (année-mois-jour).
date_debut: 2026-11
date_fin:
technologies: [GLPI 11, GLPI Agent, Debian 13, Apache, PHP 8.4, MariaDB]
# Ne garde que les compétences que tu sauras expliquer à l'oral.
competences:
  - patrimoine
  - incidents
  - mise-a-disposition
  - mode-projet
legendes: {}
e6: false
brouillon: true
---

## Objectif et contexte

Une organisation doit connaître à tout moment la composition de son parc
informatique (matériels, logiciels, licences, garanties) et suivre les demandes
d'assistance de ses utilisateurs. C'est le rôle d'un outil de gestion des
services informatiques (ITSM), comme le recommande le référentiel ITIL.

Ce TP simule cette situation dans la salle laboratoire réseau : une machine
virtuelle joue le rôle du serveur, et les postes Windows de la salle celui du
parc de l'organisation.

## Architecture

[À COMPLÉTER : schéma d'architecture (serveur GLPI, postes clients avec l'agent, réseau de la salle). Dépose-le dans images/ sous le nom 01-schema-architecture.png]

| Machine | Rôle | Système | Adresse IP |
|---|---|---|---|
| Serveur GLPI | Serveur web Apache, PHP-FPM, base MariaDB, GLPI 11 | Debian 13 (machine virtuelle) | [À COMPLÉTER] |
| Postes clients | GLPI Agent, remontée de l'inventaire | Windows | [À COMPLÉTER] |

## Déploiement du serveur

1. **Préparation du système** : installation d'Apache, de MariaDB et de PHP 8.4 (FPM) avec les extensions demandées par GLPI.
2. **Base de données** : création de la base `glpi` et d'un utilisateur dédié (`glpi_adm`) qui n'a des droits que sur cette base.
3. **Installation de GLPI 11** : téléchargement des sources depuis le dépôt officiel, puis séparation des dossiers de configuration (`/etc/glpi`), de données (`/var/lib/glpi`) et de journaux (`/var/log/glpi`), en dehors du dossier publié par le serveur web.
4. **Serveur web** : hôte virtuel Apache pointant sur le dossier `public/` de GLPI, réécriture d'adresses et liaison avec PHP-FPM.
5. **Sécurisation** : cookies de session protégés (`session.cookie_httponly`, `session.cookie_samesite = Lax`), [À COMPLÉTER : suppression du fichier d'installation, changement des mots de passe des comptes par défaut].

## Intégration de GLPI Agent

[À COMPLÉTER : version de l'agent installée, adresse du serveur renseignée, nombre de postes remontés, et les deux méthodes testées pour forcer un inventaire (page http://127.0.0.1:62354 et GLPI Agent Monitor)]

## Fonctionnalités configurées

### Inventaire

[À COMPLÉTER : ce que l'inventaire automatique a remonté (postes, composants, logiciels) et un exemple de fiche d'ordinateur]

### Profils et utilisateurs

[À COMPLÉTER : l'utilisateur « normal » à ton nom et le matériel qui lui est affecté, le technicien, les droits de chaque profil]

### Gestion d'un ticket d'incident

[À COMPLÉTER : l'incident choisi (inspiré d'un cas réel), puis chaque étape : création, attribution au technicien, suivis, solution, clôture]

### Gestion de projet

[À COMPLÉTER : le diagramme de Gantt des étapes d'installation et de test, réalisé dans le module Projets de GLPI]

## Difficultés rencontrées et solutions

| Difficulté | Solution apportée |
|---|---|
| [À COMPLÉTER] | [À COMPLÉTER] |

## Bilan des compétences acquises

- **Gérer le patrimoine informatique** : recensement automatique des ressources du parc, habilitations par profil. [À COMPLÉTER]
- **Répondre aux incidents et aux demandes d'assistance** : traitement d'un incident de sa création à sa clôture. [À COMPLÉTER]
- **Mettre à disposition des utilisateurs un service informatique** : déploiement et sécurisation d'un service web accessible depuis le réseau. [À COMPLÉTER]
- **Travailler en mode projet** : planification des étapes dans un diagramme de Gantt. [À COMPLÉTER]

## Bilan personnel

[À COMPLÉTER : ce que j'ai appris, ce que je ferais autrement]
