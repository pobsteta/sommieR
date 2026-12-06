# Payload du registre 5 - coupes et recoltes

Construit et valide le payload d'une entree du registre 5 (imprimes
A50E, A50F et A50I). Les champs facultatifs laisses a `NULL` sont
absents du JSON : ils ne sont pas ecrits comme `null`, afin qu'ajouter
une precision plus tard ne ressemble pas a une correction de valeur.

## Usage

``` r
registre5_coupe(
  type_entree,
  exercice,
  nature_coupe,
  volume_m3,
  surface_ha = NULL,
  essence = NULL,
  coupon = NULL,
  observations = NULL,
  geometrie = NULL,
  constat_id = NULL,
  vente_id = NULL,
  classe_diametre_cm = NULL,
  date_exploitation = NULL
)
```

## Arguments

- type_entree:

  L'un de
  [SOMMIER_TYPES_COUPE](https://pobsteta.github.io/sommieR/reference/SOMMIER_TYPES_COUPE.md).

- exercice:

  Annee de l'exercice budgetaire (entier).

- nature_coupe:

  Nature de la coupe (texte libre normalise par le gestionnaire :
  amelioration, reguliere, sanitaire, emprise...).

- volume_m3:

  Volume en metres cubes (positif ou nul).

- surface_ha:

  Surface parcourue en hectares (facultatif). Sans elle, un martelage
  rattache a une unite de gestion parcourt, a la lecture, toute la
  surface de l'unite (voir la colonne `surface_source` de `v_coupe`) :
  la surface deduite n'entre pas dans le payload.

- essence:

  Essence ou groupe d'essences (facultatif).

- coupon:

  Identifiant du coupon ou de la subdivision (facultatif).

- observations:

  Observations libres (facultatif).

- geometrie:

  Emprise de la coupe, en WGS84 : voir
  [`geom_polygone()`](https://pobsteta.github.io/sommieR/reference/geometries.md).
  Facultative — un gestionnaire sans releve continue de saisir sans, et
  son sommier reste conforme.

- constat_id:

  UUID du constat de terrain dont la coupe procede - la suite d'une
  detection, au registre 8 (facultatif). Voir
  [`sommier_produit_accidentel()`](https://pobsteta.github.io/sommieR/reference/sommier_produit_accidentel.md).

- vente_id:

  `id` de l'entree de vente du registre 7 dont cette entree est un
  **lot** (facultatif). Exige `type_entree = "coupe_realisee"`, une
  `essence` et un `volume_m3` \> 0.
  [`sommier_ajouter()`](https://pobsteta.github.io/sommieR/reference/sommier_ajouter.md)
  verifie que la vente existe, dans la meme foret, au registre 7.

- classe_diametre_cm:

  Classe de diametre du lot, en cm (facultatif, avec `vente_id`).

- date_exploitation:

  Date d'exploitation du lot (AAAA-MM-JJ), facultative : vide, le lot
  est vendu et non exploite. Elle s'inscrit le moment venu ; une
  correction de l'entree du lot (`corrige_id`) la porte, l'entree passee
  n'est jamais reecrite.

## Value

Une liste nommee, prete a etre passee a
[`sommier_entree()`](https://pobsteta.github.io/sommieR/reference/sommier_entree.md).

## Examples

``` r
registre5_coupe(
  type_entree = "martelage", exercice = 2026,
  nature_coupe = "amelioration", volume_m3 = 342.5,
  surface_ha = 12.4, essence = "HET"
)
#> $type_entree
#> [1] "martelage"
#> 
#> $exercice
#> [1] 2026
#> 
#> $nature_coupe
#> [1] "amelioration"
#> 
#> $volume_m3
#> [1] 342.5
#> 
#> $surface_ha
#> [1] 12.4
#> 
#> $essence
#> [1] "HET"
#> 
```
