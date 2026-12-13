# Export du paquet de flux vers nemeton (contrat 1.0 ou 1.1)

Ecrit, dans un repertoire, le paquet de fichiers que `nemeton` lit pour
son bilan « Valeur & risque » (spec 076, contrat des flux 1.0, un
*Frictionless Data Package*) :

- `flux.csv` : une ligne par entree du registre 7 ;

- `prelevements.csv` : une ligne par lot de bois d'une vente (registre
  5, `vente_id`), l'en-tete seul s'il n'y en a pas ;

- `correspondance_ugf.csv` : `ug_uuid` et `id_ugf` pour chaque unite de
  gestion citee par un flux ou un lot ;

- `datapackage.json` : le descripteur, avec les schemas de tables et
  l'objet `contrat` (version, producteur, date d'export, foret, monnaie,
  regime de TVA, statut de la foret).

- `sinistres.csv` (contrat 1.1, additif) : une ligne par sinistre du
  registre 8
  ([`registre8_sinistre()`](https://pobsteta.github.io/sommieR/reference/registre8_sinistre.md)),
  ecrit seulement s'il y a un sinistre ou si `sinistres_exhaustif` ou
  `annees_observees` est donne. Sans cela le paquet reste un paquet
  **1.0** valide, identique a celui d'avant.

## Usage

``` r
sommier_exporter_flux(
  con,
  foret_id,
  chemin,
  exporte_le = Sys.time(),
  sinistres_exhaustif = NULL,
  annees_observees = NULL
)
```

## Arguments

- con:

  Connexion DBI.

- foret_id:

  UUID de la foret.

- chemin:

  Repertoire de sortie, cree s'il n'existe pas. Les fichiers y sont
  ecrits, en remplacant ceux du meme nom.

- exporte_le:

  Date-heure de l'export (defaut : maintenant), pour un export
  reproductible en test.

- sinistres_exhaustif:

  Le proprietaire declare-t-il tous ses sinistres ? (`TRUE` ou `FALSE`)
  ; `NULL` (defaut) : non declare, ecrit `false` au descripteur. Declare
  `TRUE` sans aucun sinistre, il dit « aucun sinistre ».

- annees_observees:

  Nombre d'annees couvertes par l'historique des sinistres (entier \>=
  1), obligatoire pour que nemeton cale ses probabilites ; `NULL`
  (defaut) : absent du descripteur, pas de calage. `sinistres_exhaustif`
  et `annees_observees` sont des arguments de l'export, pas des donnees
  du registre : ils n'ont aucune valeur probante.

## Value

Invisiblement, les chemins des fichiers ecrits (vecteur nomme `flux`,
`prelevements`, `correspondance_ugf`, `datapackage`, et `sinistres` s'il
est ecrit).

## Details

**Sinistres.** `id_sinistre` est l'`id` de l'entree ; `corrige_id` celui
de l'entree remplacee ; toutes les entrees sont exportees, le lecteur
ecarte la remplacee. `exceptionnel` est un booleen (`true` / `false`,
comme le Table Schema). Le descripteur porte, sur la ressource
`sinistres`, `exhaustif` et `annees_observees` (cette derniere absente
tant qu'elle n'est pas donnee : nemeton ne cale pas sans elle) ; le
`contrat_version` passe a `1.1`.

Le contrat est un paquet de fichiers, pas une API : `sommieR` exporte
sans `nemeton`, qui ne depend pas de `sommieR`.

**Toutes les entrees du registre 7 sont exportees**, y compris celles
qu'une correction a remplacees : `corrige_id` dit laquelle remplace
laquelle et le lecteur ecarte la remplacee (contrat § 6). Rien n'est
corrige a l'export. L'`id_flux` est l'`id` de l'entree de sommier,
stable d'un export a l'autre.

**Lots.** Un lot est l'entree courante `coupe_realisee` du registre 5
qui porte un `vente_id` ; son `id_prelevement` est l'`id` de cette
entree. Si la vente a ete corrigee depuis, `id_flux` designe la vente
courante (le lecteur ecarte la vente remplacee), pas celle que le lot
citait.

**`id_ugf`** vaut le `numero_affichage` de l'unite de gestion, seule cle
lisible que le sommier connaisse ; la cle de l'inventaire est celle de
l'appelant de `nemeton`, qui doit la faire coincider ou remplacer ce
fichier. Il peut changer au fil des redecoupages (l'`ug_uuid`, jamais).

**`statut_foret`** se deduit du regime : `privee` pour une foret privee,
`publique` pour une foret domaniale ou communale. **`regime_tva`** est
celui declare par
[`foret_regime_tva_definir()`](https://pobsteta.github.io/sommieR/reference/foret_regime_tva_definir.md)
(`inconnu` par defaut, jamais deduit).

**`essence`** porte le code a quatre lettres du referentiel
([`sommier_essences()`](https://pobsteta.github.io/sommieR/reference/sommier_essences.md))
quand le libelle ou le code saisi y figure, y compris pour une entree
ecrite avant avec le libelle ; sinon le texte libre, tel que saisi, qui
n'a pas de prix cote lecteur (`correspondance_essences.csv` n'est pas
produite par cette version). Aucun code n'est invente. **`tiers`** n'est
jamais exporte (donnee personnelle).

## See also

[`foret_regime_tva()`](https://pobsteta.github.io/sommieR/reference/foret_regime_tva.md),
[`registre7_ecriture()`](https://pobsteta.github.io/sommieR/reference/registre7_ecriture.md),
[`registre5_coupe()`](https://pobsteta.github.io/sommieR/reference/registre5_coupe.md)
