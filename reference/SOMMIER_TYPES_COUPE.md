# Types d'entree du registre 5 (coupes et recoltes)

- `martelage` : volume martele en coupe reglee ou non reglee (imprime
  A50E pour le total de l'exercice, A50F « releve des coupes martelees »
  pour son detail par unite de gestion ou coupon).

- `produit_accidentel` : chablis, bois sanitaires, volumes marteles hors
  coupe prevue (imprime A50E, colonne "produits accidentels").

- `bois_delivre` : delivrance, principalement l'affouage en foret
  communale (imprime A50G, colonne "bois delivres") - bois martele, donc
  imputable.

- `coupe_realisee` : releve de la coupe effectivement exploitee. Aucun
  imprime du classeur ne la porte : une ligne d'A50F se reprend en
  `martelage`, non en `coupe_realisee`. C'est aussi le **lot** d'une
  vente du registre 7 (`vente_id`) : une entree par lot, jamais imputee
  a la balance de possibilite.

## Usage

``` r
SOMMIER_TYPES_COUPE
```

## Format

An object of class `character` of length 4.
