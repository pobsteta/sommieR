# Types d'entree du registre 8

Le registre 8 recouvre trois imprimes, un flux entrant et le sinistre :

- `phenomene` : journal chronologique des phenomenes interessant la vie
  de la foret (imprime A50K) - tempetes, incendies, crises sanitaires,
  gel.

- `tableau_chasse` : prelevement cynegetique par saison et par espece
  (imprime A50L).

- `equilibre_gibier` : constat d'equilibre foret-gibier, obligatoire en
  PSG depuis la LAAAF de 2014.

- `detection` : phenomene propose par teledetection, en attente de
  validation terrain (voir
  [`sommier_importer_detections()`](https://pobsteta.github.io/sommieR/reference/sommier_importer_detections.md)).

- `sinistre` : sinistre subi, pour le calage du risque (voir
  [`registre8_sinistre()`](https://pobsteta.github.io/sommieR/reference/registre8_sinistre.md)
  et le fichier `sinistres.csv` de
  [`sommier_exporter_flux()`](https://pobsteta.github.io/sommieR/reference/sommier_exporter_flux.md)).

## Usage

``` r
SOMMIER_TYPES_EVENEMENT
```

## Format

An object of class `character` of length 5.
