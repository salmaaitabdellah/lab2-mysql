-- Lab 2 : Gestion de bibliothèque scolaire
-- Base de données : bibliotheque (UTF-8 / InnoDB)

-- 1. Création de la base de données
CREATE DATABASE IF NOT EXISTS bibliotheque
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE bibliotheque;

-- 2. Table auteur
CREATE TABLE IF NOT EXISTS auteur (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nom VARCHAR(100) NOT NULL,
  prenom VARCHAR(100) NOT NULL,
  date_naissance DATE NULL,
  CONSTRAINT chk_auteur_nom CHECK (LENGTH(nom) > 0)
) ENGINE=InnoDB;

-- 3. Table ouvrage
CREATE TABLE IF NOT EXISTS ouvrage (
  id INT AUTO_INCREMENT PRIMARY KEY,
  titre VARCHAR(200) NOT NULL,
  isbn CHAR(13) NOT NULL UNIQUE,
  disponible BOOLEAN NOT NULL DEFAULT TRUE,
  auteur_id INT NOT NULL,
  CONSTRAINT fk_ouvrage_auteur FOREIGN KEY (auteur_id)
    REFERENCES auteur(id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,
  CONSTRAINT chk_isbn CHECK (isbn REGEXP '^[0-9]{13}$')
) ENGINE=InnoDB;

-- 4. Table abonne
CREATE TABLE IF NOT EXISTS abonne (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nom VARCHAR(100) NOT NULL,
  prenom VARCHAR(100) NOT NULL,
  email VARCHAR(150) NOT NULL UNIQUE,
  date_inscription DATE NOT NULL DEFAULT (CURRENT_DATE),
  CONSTRAINT chk_email_format CHECK (email LIKE '%@%._%')
) ENGINE=InnoDB;

-- 5. Table emprunt (clé primaire composite)
CREATE TABLE IF NOT EXISTS emprunt (
  ouvrage_id INT NOT NULL,
  abonne_id INT NOT NULL,
  date_debut DATE NOT NULL DEFAULT (CURRENT_DATE),
  date_fin DATE NULL,
  PRIMARY KEY (ouvrage_id, abonne_id, date_debut),
  CONSTRAINT fk_emprunt_ouvrage FOREIGN KEY (ouvrage_id)
    REFERENCES ouvrage(id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,
  CONSTRAINT fk_emprunt_abonne FOREIGN KEY (abonne_id)
    REFERENCES abonne(id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,
  CONSTRAINT chk_dates CHECK (date_fin IS NULL OR date_fin >= date_debut)
) ENGINE=InnoDB;

-- 6. Index additionnels pour accélérer les recherches
ALTER TABLE ouvrage ADD INDEX idx_ouvrage_disponible (disponible);
ALTER TABLE emprunt ADD INDEX idx_emprunt_date_fin (date_fin);

-- 7. Triggers pour gérer la disponibilité automatiquement
DELIMITER $$

DROP TRIGGER IF EXISTS trg_emprunt_insert$$
CREATE TRIGGER trg_emprunt_insert BEFORE INSERT ON emprunt
FOR EACH ROW
BEGIN
  -- Vérifier que l'ouvrage est disponible
  IF (SELECT disponible FROM ouvrage WHERE id = NEW.ouvrage_id) = FALSE THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'L''ouvrage n''est pas disponible.';
  END IF;
  -- Marquer l'ouvrage comme indisponible
  UPDATE ouvrage SET disponible = FALSE WHERE id = NEW.ouvrage_id;
END$$

DROP TRIGGER IF EXISTS trg_emprunt_update$$
CREATE TRIGGER trg_emprunt_update AFTER UPDATE ON emprunt
FOR EACH ROW
BEGIN
  IF NEW.date_fin IS NOT NULL THEN
    UPDATE ouvrage SET disponible = TRUE WHERE id = NEW.ouvrage_id;
  END IF;
END$$

DELIMITER ;