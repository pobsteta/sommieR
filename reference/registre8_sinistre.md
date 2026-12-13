# Payload du registre 8 - sinistre

Un sinistre subi par la foret (tempete, incendie, secheresse et
sanitaire...), enregistre pour le calage du risque du bilan « Valeur &
risque » de nemeton. C'est une entree du registre 8 (evenements) : elle
a les memes garanties que les autres (ajout seul, chaine de hachages,
correction par une **nouvelle entree** portant `corrige_id`, jamais
d'effacement). La date du sinistre est la `date_evenement` de
[`sommier_entree()`](https://pobsteta.github.io/sommieR/reference/sommier_entree.md)
; l'exercice est son annee.

## Usage

``` r
registre8_sinistre(
  alea,
  volume_sinistre_m3,
  exceptionnel = NULL,
  id_evenement = NULL,
  essence = NULL,
  surface_ha = NULL,
  volume_recupere_m3 = NULL,
  mode_vente = NULL,
  valeur_recuperee_eur = NULL,
  indemnite_assurance_eur = NULL,
  id_flux = NULL,
  commentaire = NULL
)
```

## Arguments

- alea:

  L'un de
  [SOMMIER_ALEAS_SINISTRE](https://pobsteta.github.io/sommieR/reference/SOMMIER_ALEAS_SINISTRE.md).

- volume_sinistre_m3:

  Volume sinistre, en m3 (positif ou nul).

- exceptionnel:

  `TRUE` pour une perte catastrophique, `FALSE` pour une perte
  naturelle. Par defaut (`NULL`), selon la decision D46 de la spec du
  lot 3 : `TRUE` pour `tempete`, `incendie` et `secheresse_sanitaire`
  (qui couvre les crises de scolytes), `FALSE` pour `autre`. Le
  gestionnaire peut forcer l'une ou l'autre valeur ; la valeur retenue
  est ecrite dans l'entree.

- id_evenement:

  Identifiant libre qui regroupe une crise sur plusieurs exercices
  (facultatif).

- essence:

  Essence (facultatif), en texte libre : l'export la traduit en code a
  quatre lettres quand le referentiel la connait
  ([`sommier_essences()`](https://pobsteta.github.io/sommieR/reference/sommier_essences.md)).

- surface_ha:

  Surface sinistree, en hectares (facultatif).

- volume_recupere_m3:

  Volume recupere, en m3 (facultatif, entre 0 et `volume_sinistre_m3`).

- mode_vente:

  L'un de
  [SOMMIER_MODES_VENTE_SINISTRE](https://pobsteta.github.io/sommieR/reference/SOMMIER_MODES_VENTE_SINISTRE.md)
  (facultatif).

- valeur_recuperee_eur:

  Valeur du bois recupere, en euros HT (facultatif).

- indemnite_assurance_eur:

  Indemnite d'assurance, en euros HT (facultatif).

- id_flux:

  `id` de l'entree du registre 7 qui porte la vente du bois sinistre
  (facultatif).
  [`sommier_ajouter()`](https://pobsteta.github.io/sommieR/reference/sommier_ajouter.md)
  verifie qu'elle existe, dans la meme foret.

- commentaire:

  Commentaire libre (facultatif).

## Value

Une liste nommee, prete a etre passee a
[`sommier_entree()`](https://pobsteta.github.io/sommieR/reference/sommier_entree.md)
(`registre = 8`).

## Details

**Identifiant.** Il n'y a pas de numero a saisir : l'`id_sinistre` du
contrat est l'`id` de l'entree, et `corrige_id` du contrat est le
`corrige_id` de l'entree. Une correction remplace l'entree d'origine ;
une entree ne se corrige qu'une fois.

**Rattachement.** Sans `ug_uuid` dans
[`sommier_entree()`](https://pobsteta.github.io/sommieR/reference/sommier_entree.md),
le sinistre concerne la foret entiere ; avec, une unite de gestion de
cette foret.

## See also

[`sommier_exporter_flux()`](https://pobsteta.github.io/sommieR/reference/sommier_exporter_flux.md)

## Examples

``` r
registre8_sinistre(
  alea = "tempete", volume_sinistre_m3 = 850,
  id_evenement = "lothar-1999", essence = "PIAB", surface_ha = 12
)
#> $type_entree
#> [1] "sinistre"
#> 
#> $id_evenement
#> [1] "lothar-1999"
#> 
#> $alea
#> [1] "tempete"
#> 
#> $exceptionnel
#> [1] TRUE
#> 
#> $essence
#> [1] "PIAB"
#> 
#> $surface_ha
#> [1] 12
#> 
#> $volume_sinistre_m3
#> [1] 850
#> 
# une tempete est exceptionnelle par defaut ; on peut le forcer
registre8_sinistre("tempete", 40, exceptionnel = FALSE)
#> $type_entree
#> [1] "sinistre"
#> 
#> $alea
#> [1] "tempete"
#> 
#> $exceptionnel
#> [1] FALSE
#> 
#> $volume_sinistre_m3
#> [1] 40
#> 
```
