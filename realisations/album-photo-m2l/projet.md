---
titre: "Album photo M2L : site web dynamique en PHP et MySQL"
resume: "Site d'album photo pour les événements sportifs de la Maison des Ligues de Lorraine : pages par événement, photos légendées et commentées, comptes utilisateurs, suppression différée et espace administrateur. Projet réalisé en binôme."
organisation: "Projet de BTS SIO SLAM – Lycée Marie Curie, Tarbes (client fictif : Maison des Ligues de Lorraine)"
periode: formation
domaine: developpement
date_debut: 2026-11
date_fin: 2026-12-15
technologies: [PHP 8, MySQL / MariaDB, PDO, HTML5, CSS3, WampServer, VS Code, Git, GitHub]
competences:
  - mode-projet
  - presence-en-ligne
  - mise-a-disposition
legendes:
  01-album-visiteur.png: "Vue d'un visiteur : onglets des pages, navigation Précédente / Suivante, photos et commentaires en lecture seule"
  02-connexion.png: "Formulaire de connexion"
  03-album-utilisateur-connecte.png: "Utilisateur connecté : boutons de suppression sur ses photos et formulaire de commentaire"
  04-envoi-fichier-refuse.png: "Sécurité de l'envoi : un faux fichier image est refusé après lecture de son vrai type"
  05-archivage-par-auteur.png: "Suppression par l'auteur : la photo est archivée et disparaît pour les autres utilisateurs"
  06-admin-en-cours-de-suppression.png: "Vue administrateur : la photo archivée reste visible avec la mention « En cours de suppression »"
  07-gestion-des-pages.png: "Espace administrateur : création et ordre d'affichage des pages de l'album"
  08-mcd.png: "Modèle conceptuel des données (MCD) : 4 entités et 4 associations"
  09-mld.png: "Modèle logique des données (MLD) avec les clés étrangères"
liens:
  - texte: Code source sur GitHub
    url: https://github.com/DorianDcl/album-photo
e6: false
brouillon: false
---

## Contexte et besoin

La Maison des Ligues de Lorraine (M2L), client fictif du BTS SIO, veut un site
pour partager les photos de ses événements sportifs. Ce projet a été réalisé en
binôme avec Lucas M., puis présenté à l'oral le 15 décembre 2026, avec l'explication du code.

Le cahier des charges demandait :

- un album découpé en **pages**, une par événement (par exemple « Tournoi de basket 2026 »), affichées une à la fois avec des onglets et une navigation Précédente / Suivante ;
- des **photos légendées** qui peuvent recevoir des **commentaires** ;
- une **lecture ouverte à tous**, mais un ajout réservé aux utilisateurs connectés ;
- une **suppression par l'auteur ou par un administrateur** : l'administrateur supprime immédiatement, alors que l'auteur archive l'élément, qui est supprimé définitivement au bout de 15 jours ;
- un **espace administrateur** pour créer, ordonner et supprimer les pages.

## Répartition du travail

| | Fichiers |
|---|---|
| **Ma partie** | gestion des photos : envoi sécurisé (`ajouter_photo.php`), suppression et archivage (`supprimer_photo.php`) ; gestion des pages de l'album (`admin_pages.php`) ; connexion et déconnexion (`login.php`, `logout.php`) |
| **Partie de Lucas** | commentaires (`ajouter_commentaire.php`, `supprimer_commentaire.php`), inscription (`register.php`), fonctions de sécurité et de contrôle des droits (`auth.php`) |
| **Partagé** | `index.php` : j'ai codé l'affichage des photos, Lucas celui des commentaires |
| **En commun** | base de données (MCD, MLD, script SQL), configuration (`config.php`), connexion PDO et purge automatique (`db.php`), en-tête et pied de page, feuille de style |

## Conception de la base de données

La base compte 4 tables (`utilisateur`, `page`, `photo`, `commentaire`) en
moteur InnoDB, qui gère les clés étrangères. Le comportement des suppressions
est porté par la base elle-même :

- **ON DELETE CASCADE** entre `commentaire` et `photo` : supprimer une photo supprime ses commentaires ;
- **ON DELETE RESTRICT** vers `page` et `utilisateur` : impossible de supprimer une page qui contient encore des photos, ou un utilisateur qui a publié.

La **suppression différée** repose sur une colonne `date_suppression` : elle
vaut `NULL` tant que l'élément est actif, et reçoit la date de la demande quand
l'auteur supprime. Deux mécanismes purgent ensuite les éléments archivés depuis
plus de 15 jours : des **événements MySQL planifiés**, et une **purge PHP**
lancée au chargement des pages, qui efface aussi les fichiers images du disque.

## Sécurité mise en place

| Risque | Protection |
|---|---|
| Injection SQL | requêtes préparées PDO pour toutes les requêtes |
| Faille XSS | échappement de tout ce qui est affiché avec `htmlspecialchars` |
| Attaque CSRF | jeton CSRF sur tous les formulaires qui modifient des données, suppressions uniquement en POST |
| Vol de mot de passe | mots de passe hachés avec `password_hash` (bcrypt) et vérifiés avec `password_verify` |
| Vol ou fixation de session | identifiant de session régénéré à la connexion, cookie de session `HttpOnly` et `SameSite` |
| Force brute | délai ajouté à chaque tentative de connexion |
| Fichier piégé à l'envoi | vrai type lu dans le contenu du fichier (`finfo` et `getimagesize`), liste blanche JPEG, PNG, GIF et WebP, 5 Mo maximum, nom de fichier aléatoire, exécution de scripts interdite dans le dossier `images` |
| Action non autorisée | droits vérifiés côté serveur (auteur ou administrateur), réponse 403 sinon |
| Double envoi d'un formulaire | motif POST/Redirect/GET |

## Difficultés rencontrées et solutions

| Difficulté | Cause | Solution |
|---|---|---|
| Les photos de plus de 2 Mo étaient refusées, alors que le site autorise 5 Mo. | La limite par défaut de PHP sous WAMP (`upload_max_filesize` et `post_max_size` dans `php.ini`) est plus basse que celle de l'application. | Augmenter ces deux valeurs dans `php.ini`. |
| La suppression automatique au bout de 15 jours semblait ne pas fonctionner. | Je testais avec le compte administrateur, dont la suppression est immédiate par conception. De plus, le planificateur d'événements MySQL (`event_scheduler`) est désactivé par défaut sous WAMP. | Tester avec un compte non administrateur et un délai réduit à 2 minutes, et ajouter une purge en PHP à chaque chargement de page : elle fonctionne même sans le planificateur et supprime aussi les fichiers images. |
| Erreur fatale « table introuvable » au premier lancement. | Le script SQL n'avait pas été importé. | Importer `creation_tables.sql` dans phpMyAdmin avant de lancer le site. |

## Pistes d'amélioration

- **Pagination** des photos avec un nombre fixe par page (`LIMIT` / `OFFSET`), pour les événements qui comptent beaucoup de photos.
- **Gestion des administrateurs depuis l'interface** : aujourd'hui, un compte devient administrateur directement dans la base de données.

## Compétences mobilisées

- **Concevoir une base de données** : MCD et MLD, puis implémentation en SQL avec contraintes d'intégrité.
- **Développer une application web dynamique** en PHP avec accès aux données par PDO.
- **Sécuriser une application web** : authentification, gestion des droits, protections contre les attaques courantes.
- **Travailler en équipe** : répartition des fichiers, parties communes et partage du code sur GitHub.
- **Présenter et justifier son code** à l'oral.

## Bilan personnel

Ce projet m'a appris à concevoir une base de données relationnelle avec des
clés étrangères adaptées au besoin (CASCADE ou RESTRICT), et à sécuriser une
application PHP contre les attaques courantes : injection SQL, XSS, CSRF et
envoi de fichiers malveillants. Il m'a surtout appris à expliquer chaque ligne
de mon code à l'oral, en suivant le parcours d'une variable.
