-- Regime de TVA declare par foret (mission 181, spec 076 de nemeton, annexe B
-- n° 13). Ajout seul : une colonne, rien n'est reecrit ; les forets deja
-- presentes recoivent `inconnu`, jamais une valeur deduite. Le registre des
-- entrees (entree_sommier) n'est pas touche : aucun hachage ne change.
--
-- ht : les montants du registre 7 sont hors taxe ; ttc : ils sont TTC ;
-- inconnu : non declare (defaut), a signaler a qui compare des montants.

ALTER TABLE foret
  ADD COLUMN IF NOT EXISTS regime_tva TEXT NOT NULL DEFAULT 'inconnu'
  CHECK (regime_tva IN ('ht', 'ttc', 'inconnu'));

COMMENT ON COLUMN foret.regime_tva IS
  'Regime de TVA declare : ht, ttc ou inconnu (defaut). Jamais deduit.';
