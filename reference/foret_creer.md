# Creation d'une foret

Creation d'une foret

## Usage

``` r
foret_creer(
  con,
  nom,
  regime,
  proprietaire = NULL,
  date_application_regime_forestier = NULL,
  surface_ha = NULL,
  id = uuid_v4(),
  regime_tva = "inconnu"
)
```

## Arguments

- con:

  Connexion DBI.

- nom:

  Nom de la foret.

- regime:

  L'un de
  [SOMMIER_REGIMES](https://pobsteta.github.io/sommieR/reference/SOMMIER_REGIMES.md).

- proprietaire:

  Proprietaire (facultatif).

- date_application_regime_forestier:

  Date d'application du regime forestier - sans objet en foret privee.

- surface_ha:

  Surface en hectares (facultatif).

- id:

  UUID a affecter ; genere si absent.

- regime_tva:

  Regime de TVA declare pour la foret : l'un de
  [SOMMIER_REGIMES_TVA](https://pobsteta.github.io/sommieR/reference/SOMMIER_REGIMES_TVA.md)
  (`"ht"`, `"ttc"`, `"inconnu"`). Defaut `"inconnu"` : il n'est jamais
  deduit. Se corrige par
  [`foret_regime_tva_definir()`](https://pobsteta.github.io/sommieR/reference/foret_regime_tva_definir.md).

## Value

L'UUID de la foret creee.
