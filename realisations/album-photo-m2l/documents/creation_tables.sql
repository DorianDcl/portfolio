-- ============================================================
-- Album photo M2L : création de la base, des tables, des événements de purge
-- et d'un jeu d'essai.
-- À importer avec phpMyAdmin (onglet « Importer ») ou : mysql -u root -p < creation_tables.sql
-- ============================================================

DROP DATABASE IF EXISTS album_photo;
CREATE DATABASE album_photo CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE album_photo;

-- ------------------------------------------------------------
-- Table UTILISATEUR
-- ------------------------------------------------------------
CREATE TABLE utilisateur (
    id_utilisateur   INT UNSIGNED NOT NULL AUTO_INCREMENT,
    pseudo           VARCHAR(50)  NOT NULL,
    email            VARCHAR(100) NOT NULL,
    mot_de_passe     VARCHAR(255) NOT NULL,            -- hash (password_hash)
    est_admin        TINYINT(1)   NOT NULL DEFAULT 0,  -- 1 = administrateur
    date_inscription DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_utilisateur),
    UNIQUE KEY uq_utilisateur_pseudo (pseudo),
    UNIQUE KEY uq_utilisateur_email (email)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- Table PAGE
-- ------------------------------------------------------------
CREATE TABLE page (
    id_page INT UNSIGNED NOT NULL AUTO_INCREMENT,
    titre   VARCHAR(100) NOT NULL,
    ordre   INT UNSIGNED NOT NULL DEFAULT 1,           -- ordre d'affichage
    PRIMARY KEY (id_page)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- Table PHOTO
-- chemin           : nom du fichier dans le dossier images/
-- date_suppression : NULL = photo active
--                    non NULL = demande de suppression par un non-admin
-- ------------------------------------------------------------
CREATE TABLE photo (
    id_photo         INT UNSIGNED NOT NULL AUTO_INCREMENT,
    chemin           VARCHAR(255) NOT NULL,
    legende          VARCHAR(255) NOT NULL,
    date_ajout       DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    date_suppression DATETIME     NULL DEFAULT NULL,
    id_page          INT UNSIGNED NOT NULL,
    id_utilisateur   INT UNSIGNED NOT NULL,
    PRIMARY KEY (id_photo),
    CONSTRAINT fk_photo_page
        FOREIGN KEY (id_page) REFERENCES page (id_page)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_photo_utilisateur
        FOREIGN KEY (id_utilisateur) REFERENCES utilisateur (id_utilisateur)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- Table COMMENTAIRE
-- ------------------------------------------------------------
CREATE TABLE commentaire (
    id_commentaire   INT UNSIGNED NOT NULL AUTO_INCREMENT,
    contenu          TEXT         NOT NULL,
    date_ajout       DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    date_suppression DATETIME     NULL DEFAULT NULL,
    id_photo         INT UNSIGNED NOT NULL,
    id_utilisateur   INT UNSIGNED NOT NULL,
    PRIMARY KEY (id_commentaire),
    CONSTRAINT fk_commentaire_photo
        FOREIGN KEY (id_photo) REFERENCES photo (id_photo)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_commentaire_utilisateur
        FOREIGN KEY (id_utilisateur) REFERENCES utilisateur (id_utilisateur)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- Purge automatique côté MySQL (complète la purge faite par le site en PHP).
-- Nécessite : SET GLOBAL event_scheduler = ON;
-- Délai de production : 15 jours.
-- Pour les tests, remplacer INTERVAL 15 DAY par INTERVAL 2 MINUTE
-- (et changer DELAI_SUPPRESSION dans config.php).
-- Remarque : l'événement supprime les lignes mais pas le fichier image ;
-- c'est la purge PHP (includes/db.php) qui supprime aussi le fichier.
-- ------------------------------------------------------------
SET GLOBAL event_scheduler = ON;

DELIMITER //

CREATE EVENT ev_purge_commentaires
ON SCHEDULE EVERY 1 MINUTE
DO
BEGIN
    DELETE FROM commentaire
    WHERE date_suppression IS NOT NULL
      AND date_suppression <= NOW() - INTERVAL 15 DAY;   -- test : INTERVAL 2 MINUTE
END//

CREATE EVENT ev_purge_photos
ON SCHEDULE EVERY 1 MINUTE
DO
BEGIN
    DELETE FROM photo
    WHERE date_suppression IS NOT NULL
      AND date_suppression <= NOW() - INTERVAL 15 DAY;   -- test : INTERVAL 2 MINUTE
END//

DELIMITER ;

-- ------------------------------------------------------------
-- Jeu d'essai (comptes de démonstration, à supprimer en production)
--   admin / Admin123!      (administrateur)
--   alice / Alice123!
--   bob   / Bob12345!
-- ------------------------------------------------------------
INSERT INTO utilisateur (pseudo, email, mot_de_passe, est_admin) VALUES
    ('admin', 'admin@m2l.fr', '$2y$10$Uk8qkt01cmqpQvJUWClytOopzreKEahot2PlcsQLlZwnJSJtlflEu', 1),
    ('alice', 'alice@m2l.fr', '$2y$10$etiyCts1juDaGhmFmbRwcOOOwCt97SmzEoBPIlB.4mOWb3Cy0vbgC', 0),
    ('bob',   'bob@m2l.fr',   '$2y$10$eo8hvyL1grgbE3WWsox1zec9ELxA/IFS.jRzAfRF6a35u48gDtaJu', 0);

INSERT INTO page (titre, ordre) VALUES
    ('Tournoi de basket 2026', 1),
    ('Course à pied du printemps', 2);

INSERT INTO photo (chemin, legende, id_page, id_utilisateur) VALUES
    ('basket_01.jpg', 'Remise de la coupe', 1, 2),
    ('basket_02.jpg', 'Match de finale',    1, 2),
    ('course_01.jpg', 'Départ du 10 km',    2, 3);

INSERT INTO commentaire (contenu, id_photo, id_utilisateur) VALUES
    ('Super ambiance !',          1, 3),
    ('Belle action de jeu.',      2, 3),
    ('Bravo à tous les coureurs', 3, 2);
