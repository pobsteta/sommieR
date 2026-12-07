# Codes d'essence a quatre lettres (mission 194).
#
# Le referentiel `inst/extdata/essences_p1.csv` est la copie, reduite aux
# lignes qui ont un code, de `ifn_espar_correspondance.csv` de nemeton (colonne
# `code_p1`, millesime 2005-2024) : ce sont les codes par lesquels nemeton
# cherche ses prix. Aucun code n'est invente ici ; a mettre a jour par copie
# quand nemeton elargit la table.

essences_p1 <- function() {
  chemin <- system.file("extdata", "essences_p1.csv", package = "sommieR")
  if (!nzchar(chemin)) {
    chemin <- file.path("inst", "extdata", "essences_p1.csv")
  }
  utils::read.csv(chemin, colClasses = "character", encoding = "UTF-8",
                  stringsAsFactors = FALSE)
}

# Minuscules, sans accent, sans ponctuation en trop : « Chêne  sessile » et
# « chene sessile » se rejoignent.
essence_normaliser <- function(x) {
  x <- tolower(trimws(as.character(x)))
  x <- iconv(x, from = "UTF-8", to = "ASCII//TRANSLIT")
  x <- gsub("[^a-z0-9]+", " ", x)
  trimws(x)
}

#' Codes d'essence a quatre lettres proposes a la saisie
#'
#' @description
#' Rend le referentiel des essences a code de quatre lettres (`code_p1`, celui
#' que nemeton utilise pour ses prix), ou, si `texte` est donne, les lignes
#' qui lui correspondent : le code lui-meme, le libelle exact, ou un libelle
#' qui le contient (sans tenir compte de la casse ni des accents).
#'
#' @details
#' [registre5_coupe()] et [registre7_ecriture()] acceptent toujours un texte
#' libre. Un libelle ou un code connu est enregistre avec son code a quatre
#' lettres ; tout autre texte est enregistre tel quel (et n'aura pas de prix
#' cote nemeton). Les entrees deja ecrites ne sont jamais modifiees.
#'
#' @param texte Texte saisi, ou `NULL` pour tout le referentiel.
#' @return Un `data.frame` : `code_p1`, `lib_espar`, `espece_sci`.
#' @examples
#' sommier_essences("hetre")
#' @export
sommier_essences <- function(texte = NULL) {
  ref <- essences_p1()
  if (is.null(texte) || is.na(texte) || !nzchar(trimws(texte))) {
    return(ref)
  }
  t <- essence_normaliser(texte)
  lib <- essence_normaliser(ref$lib_espar)
  code <- essence_normaliser(ref$code_p1)
  ref[code == t | lib == t | grepl(t, lib, fixed = TRUE), , drop = FALSE]
}

# Code a quatre lettres d'un code ou libelle connu (correspondance exacte), ou
# le texte tel quel s'il est inconnu.
essence_vers_code <- function(texte) {
  if (is.null(texte) || length(texte) != 1L || is.na(texte)) {
    return(texte)
  }
  ref <- essences_p1()
  t <- essence_normaliser(texte)
  i <- which(essence_normaliser(ref$code_p1) == t |
               essence_normaliser(ref$lib_espar) == t)
  if (length(i) == 1L) ref$code_p1[[i]] else texte
}
