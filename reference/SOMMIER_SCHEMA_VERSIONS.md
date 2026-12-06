# Versions de schema des payloads

Le payload est du JSONB versionne par type de registre (brief, section
4). La version est hachee avec l'entree : une evolution de schema ne
peut donc pas se faire passer pour l'ancienne.

## Usage

``` r
SOMMIER_SCHEMA_VERSIONS
```

## Format

An object of class `character` of length 9.

## Details

Les registres 2, 4, 5, 8 et 9 sont passes en `1.1.0` lorsque la
geometrie est entree dans leurs payloads. Les neuf sont passes a la
version suivante lorsque le bloc `reprise` est devenu admissible dans
tous les payloads (voir
[`sommier_reprise()`](https://pobsteta.github.io/sommieR/reference/sommier_reprise.md))
: la provenance concerne chaque registre, la version le dit pour chacun.
Les entrees anterieures gardent la version sous laquelle elles ont ete
ecrites, et restent valides : le registre est append-only, un changement
de schema ne se retrofitte pas sur ce qui est deja chaine. C'est
precisement ce que la version hachee permet de dire - cette entree a ete
ecrite sous ce schema-la.

Le registre 2 est passe en `1.3.0` avec la reconnaissance de limite : un
etat constate, l'element du plan recopie, et les photos par leur
empreinte. Il est passe en `1.4.0` quand l'etat s'est mis a dependre de
la forme de l'element - point, ligne, surface -, que le constat recopie.
Le registre 5 est passe en `1.3.0` quand un produit accidentel a pu
renvoyer au constat de terrain dont il procede (`constat_id`). Le
registre 5 est passe en `1.4.0` avec les lots de coupe (`vente_id`,
`classe_diametre_cm`, `date_exploitation`), le registre 7 en `1.2.0`
avec l'essence de la vente (mission 180) ; les entrees anterieures
gardent leur version et leur hachage. Le registre 8 est passe en `1.3.0`
quand la suite d'une detection est devenue un constat complet :
position, precision, operateur, photos. Le registre 1 est passe en
`1.2.0` avec l'amenagement : la periode et la possibilite que l'arrete
ou l'agrement fixe entrent dans la chaine. Le registre 6 est passe en
`1.3.0` avec les plants pointes : un type d'entree `plant`, et l'etat
des plants porte par le controle. Les entrees ecrites sous `r6-1.2.0`
gardent leur version, et leur hachage ne change pas. Le registre 9 est
passe en `1.3.0` quand une espece a pu porter son `CD_NOM` de TAXREF ;
les fiches anterieures, sans `cd_nom`, restent valides.
