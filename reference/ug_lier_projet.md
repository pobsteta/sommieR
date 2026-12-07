# Lier une unite de gestion au projet de l'application

Pose l'identifiant d'unite de gestion du projet (`ug_id`, `ug_1`,
`ug_2`...) sur une unite **active** du sommier. L'export des flux
([`sommier_exporter_flux()`](https://pobsteta.github.io/sommieR/reference/sommier_exporter_flux.md))
le met alors dans `id_ugf`, ce qui donne une seule cle d'unite de bout
en bout ; `numero_affichage` reste le libelle.

## Usage

``` r
ug_lier_projet(con, ug_uuid, ug_id_projet)
```

## Arguments

- con:

  Connexion DBI.

- ug_uuid:

  UUID de l'unite de gestion (active).

- ug_id_projet:

  Identifiant de l'unite dans le projet (texte non vide), ou `NA` pour
  defaire le lien.

## Value

Invisiblement, `ug_id_projet` (`NA_character_` si le lien est defait).

## Details

La liaison porte sur l'unite de gestion, pas sur le registre : aucune
entree n'est reecrite et aucune empreinte ne change. Elle se corrige en
la reposant, et se defait avec `ug_id_projet = NA`. Un identifiant de
projet ne designe qu'une unite active par foret : le poser sur une
seconde unite est refuse.

## See also

[`ug_lier_projet_depuis()`](https://pobsteta.github.io/sommieR/reference/ug_lier_projet_depuis.md)
