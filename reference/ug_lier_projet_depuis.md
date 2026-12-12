# Lier les unites d'une foret a celles d'un projet

Lit le `ugs.json` d'un projet (colonne `ug_id`, plus la colonne
d'appariement) et lie chaque unite active de la foret dont le
`numero_affichage` est egal a la valeur de cette colonne (comparaison
exacte, espaces de bord ignores). Rien n'est devine : une unite sans
valeur correspondante, ou une valeur qui designe plusieurs unites, reste
non liee.

## Usage

``` r
ug_lier_projet_depuis(con, foret_id, ugs, colonne = NULL)
```

## Arguments

- con:

  Connexion DBI.

- foret_id:

  UUID de la foret.

- ugs:

  Chemin d'un `ugs.json`, d'un repertoire de projet qui le contient
  (`data/ugs.json`), ou data.frame avec `ug_id` et la colonne
  d'appariement.

- colonne:

  Colonne d'appariement (defaut : voir details).

## Value

Invisiblement, un data.frame `ug_uuid`, `numero_affichage`, `ug_id`,
`ancien_ug_id`, `statut` (`lie`, `sans_correspondance`, `ambigu`,
`lien_retire`), avec l'attribut `colonne`.

## Details

**Colonne d'appariement.** Par defaut `onf_parcelle` si elle existe et
n'est pas vide dans `ugs.json` (le numero de parcelle ONF, comme
`numero_affichage`), sinon `label`. Le rapport dit la colonne employee
(attribut `colonne`).

**Relier de nouveau remplace tout.** Le tout se fait dans une
transaction : les liens des unites actives de la foret sont d'abord
retires, puis reposes d'apres ce `ugs.json` (un echange `ug_1` / `ug_2`
passe donc sans heurter l'unicite). Une unite qui avait un lien et n'en
retrouve pas (renumerotation, disparition) est rapportee `lien_retire`
avec son ancien `ug_id` : elle retombe dans `contrat$ugf_sans_lien` a
l'export, l'ecart reste visible. Aucune entree du registre n'est
touchee.

## See also

[`ug_lier_projet()`](https://pobsteta.github.io/sommieR/reference/ug_lier_projet.md)
