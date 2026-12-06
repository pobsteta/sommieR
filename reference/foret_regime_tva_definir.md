# Declarer le regime de TVA d'une foret

Le regime est un fait declare par le proprietaire, jamais deduit des
montants. Les entrees du registre 7 ne sont pas touchees : elles ne
portent pas le regime, c'est la foret qui le porte, et un export relit
la valeur du jour. Changer de regime change donc la lecture de **tous**
les montants passes de la foret (hors taxe ou TTC) ; a ne faire que pour
corriger une declaration, pas pour un changement de regime a une date
donnee.

## Usage

``` r
foret_regime_tva_definir(con, foret_id, regime_tva)
```

## Arguments

- con:

  Connexion DBI.

- foret_id:

  UUID de la foret.

- regime_tva:

  L'un de
  [SOMMIER_REGIMES_TVA](https://pobsteta.github.io/sommieR/reference/SOMMIER_REGIMES_TVA.md).

## Value

Invisiblement, le regime declare.
