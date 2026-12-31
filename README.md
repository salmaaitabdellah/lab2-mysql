# Lab 2 MySQL — Gestion de bibliothèque scolaire

Base de données relationnelle **bibliotheque** (ENS Marrakech — 2ème année informatique, Salma Aït Abdellah).

## Contenu du dépôt
- `lab2_schema.sql` : création de la base `bibliotheque` (`utf8mb4`, `InnoDB`), tables (`auteur`, `ouvrage`, `abonne`, `emprunt`), contraintes (`PK`, `FK`, `UNIQUE`, `CHECK`), index (`idx_ouvrage_disponible`, `idx_emprunt_date_fin`) et triggers (`trg_emprunt_insert`, `trg_emprunt_update`).
- `screenshots/` : captures d'écran des vérifications et tests (`01_tables_triggers.png`, `02_insertions_trigger.png`, `03_contraintes_triggers.png`).

## Normalisation & modélisation
- **1NF / 2NF / 3NF** : séparation des entités `auteur`, `ouvrage`, `abonne` et table associative `emprunt` avec clé primaire composite `(ouvrage_id, abonne_id, date_debut)`.
- **Intégrité** : `FOREIGN KEY` avec `ON UPDATE CASCADE` / `ON DELETE RESTRICT`, `UNIQUE` sur `isbn` et `email`, `CHECK` sur le format ISBN et la cohérence des dates.

## Triggers
- `trg_emprunt_insert` (`BEFORE INSERT`) : bloque l'emprunt si `disponible = FALSE` (`SQLSTATE '45000'`) et passe `disponible` à `FALSE`.
- `trg_emprunt_update` (`AFTER UPDATE`) : repasse `disponible` à `TRUE` dès que `date_fin` n'est plus `NULL`.

## Exécution
```bash
mysql -u root -p < lab2_schema.sql
