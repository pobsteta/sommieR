# Codes d'essence a quatre lettres proposes a la saisie

Rend le referentiel des essences a code de quatre lettres (`code_p1`,
celui que nemeton utilise pour ses prix), ou, si `texte` est donne, les
lignes qui lui correspondent : le code lui-meme, le libelle exact, ou un
libelle qui le contient (sans tenir compte de la casse ni des accents).
`texte` peut etre un vecteur : on rend les lignes qui correspondent a
l'un de ses elements.

## Usage

``` r
sommier_essences(texte = NULL)
```

## Arguments

- texte:

  Texte saisi (ou vecteur de textes), ou `NULL` pour tout le
  referentiel.

## Value

Un `data.frame` : `code_p1`, `lib_espar`, `espece_sci`.

## Details

Le registre garde ce qui est saisi :
[`registre5_coupe()`](https://pobsteta.github.io/sommieR/reference/registre5_coupe.md)
et
[`registre7_ecriture()`](https://pobsteta.github.io/sommieR/reference/registre7_ecriture.md)
enregistrent le libelle tel quel, ou le code si l'utilisateur choisit le
code propose. Le libelle connu est traduit en code a l'export seulement
([`sommier_exporter_flux()`](https://pobsteta.github.io/sommieR/reference/sommier_exporter_flux.md))
; un texte inconnu reste libre, et n'aura pas de prix cote nemeton.

## Examples

``` r
sommier_essences("hetre")
#>   code_p1 lib_espar      espece_sci
#> 3    FASY     Hêtre Fagus sylvatica
```
