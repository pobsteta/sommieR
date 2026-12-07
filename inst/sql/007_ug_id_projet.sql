-- Identifiant d'unite de gestion du projet de l'application (mission 204).
-- Ajout seul : une colonne facultative sur `ug`, jamais sur le registre. Les
-- unites deja presentes restent sans lien (NULL), rien n'est deduit ni
-- reecrit ; `entree_sommier` n'est pas touchee, aucun hachage ne change.
-- L'export des flux met cet identifiant dans `id_ugf` quand il existe, et
-- retombe sur `numero_affichage` sinon.

ALTER TABLE ug ADD COLUMN IF NOT EXISTS ug_id_projet TEXT
  CHECK (ug_id_projet IS NULL OR length(btrim(ug_id_projet)) > 0);

COMMENT ON COLUMN ug.ug_id_projet IS
  'Identifiant de l''unite dans le projet de l''application (ug_1, ug_2...), pose par ug_lier_projet(). NULL = non lie.';

-- Un identifiant de projet ne designe qu'une unite active par foret.
CREATE UNIQUE INDEX IF NOT EXISTS ug_id_projet_actif_unique
  ON ug (foret_id, ug_id_projet)
  WHERE ug_id_projet IS NOT NULL AND date_fin IS NULL;
