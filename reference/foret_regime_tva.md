# Regime de TVA declare d'une foret

Lit le regime declare (`"ht"`, `"ttc"` ou `"inconnu"`). C'est lui que
l'export des flux porte dans le descripteur du paquet.

## Usage

``` r
foret_regime_tva(con, foret_id)
```

## Arguments

- con:

  Connexion DBI.

- foret_id:

  UUID de la foret.

## Value

Une chaine : l'un de
[SOMMIER_REGIMES_TVA](https://pobsteta.github.io/sommieR/reference/SOMMIER_REGIMES_TVA.md).
