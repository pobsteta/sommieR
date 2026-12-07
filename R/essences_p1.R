# Codes d'essence a quatre lettres (mission 194).
#
# Le referentiel `inst/extdata/essences_p1.csv` est la copie, reduite aux
# lignes qui ont un code, de `ifn_espar_correspondance.csv` de nemeton (colonne
# `code_p1`) : ce sont les codes par lesquels nemeton cherche ses prix. Source
# et commit : `inst/extdata/essences_p1.SOURCES`. Aucun code n'est invente ici ;
# `test-essences.R` compare la copie a nemeton quand il est installe.
#
# Le registre garde le libelle saisi tel quel (decision de Pascal du
# 2026-12-07) : le code est propose a la saisie ([sommier_essences()]) et
# traduit a l'export seulement.

.essences_cache <- new.env(parent = emptyenv())

# Lu une seule fois par session.
essences_p1 <- function() {
  if (is.null(.essences_cache$ref)) {
    chemin <- system.file("extdata", "essences_p1.csv", package = "sommieR")
    if (!nzchar(chemin)) {
      chemin <- file.path("inst", "extdata", "essences_p1.csv")
    }
    .essences_cache$ref <- utils::read.csv(
      chemin, colClasses = "character", encoding = "UTF-8",
      stringsAsFactors = FALSE)
    .essences_cache$norm_lib <- essence_normaliser(.essences_cache$ref$lib_espar)
    .essences_cache$norm_code <- essence_normaliser(.essences_cache$ref$code_p1)
  }
  .essences_cache$ref
}

# Table de remplacement explicite par points de code : `iconv(...,
# "ASCII//TRANSLIT")` depend de la langue de la machine. Majuscules accentuees
# comprises, car `tolower()` n y touche pas en locale C.
ACCENTS_EN_CLAIR <- c(
  # a : a grave, a circonflexe, a trema, a aigu, a tilde, a rond (min. puis maj.)
  stats::setNames(rep("a", 12L), c(0xe0, 0xe2, 0xe4, 0xe1, 0xe3, 0xe5,
                                   0xc0, 0xc2, 0xc4, 0xc1, 0xc3, 0xc5)),
  stats::setNames(rep("c", 2L), c(0xe7, 0xc7)),
  stats::setNames(rep("e", 8L), c(0xe8, 0xe9, 0xea, 0xeb, 0xc8, 0xc9, 0xca, 0xcb)),
  stats::setNames(rep("i", 8L), c(0xec, 0xed, 0xee, 0xef, 0xcc, 0xcd, 0xce, 0xcf)),
  stats::setNames(rep("n", 2L), c(0xf1, 0xd1)),
  stats::setNames(rep("o", 10L), c(0xf2, 0xf3, 0xf4, 0xf6, 0xf5,
                                   0xd2, 0xd3, 0xd4, 0xd6, 0xd5)),
  stats::setNames(rep("u", 8L), c(0xf9, 0xfa, 0xfb, 0xfc, 0xd9, 0xda, 0xdb, 0xdc)),
  stats::setNames(rep("y", 3L), c(0xfd, 0xff, 0xdd)),
  stats::setNames(rep("oe", 2L), c(0x153, 0x152)),
  stats::setNames(rep("ae", 2L), c(0xe6, 0xc6))
)

# Minuscules, sans accent, sans ponctuation : "Chene  sessile" et
# "chene sessile" se rejoignent, quelle que soit la langue de la machine
# (travail sur les points de code, pas sur la locale).
essence_normaliser <- function(x) {
  table <- ACCENTS_EN_CLAIR
  vapply(as.character(x), function(s) {
    if (is.na(s)) return(NA_character_)
    cp <- utf8ToInt(enc2utf8(s))
    out <- vapply(cp, function(c) {
      if (c < 128L) return(intToUtf8(c))
      r <- table[as.character(c)]
      if (is.na(r)) " " else unname(r)
    }, "")
    t <- gsub("[^a-z0-9]+", " ", tolower(paste(out, collapse = "")))
    trimws(t)
  }, "", USE.NAMES = FALSE)
}

#' Codes d'essence a quatre lettres proposes a la saisie
#'
#' @description
#' Rend le referentiel des essences a code de quatre lettres (`code_p1`, celui
#' que nemeton utilise pour ses prix), ou, si `texte` est donne, les lignes
#' qui lui correspondent : le code lui-meme, le libelle exact, ou un libelle
#' qui le contient (sans tenir compte de la casse ni des accents). `texte`
#' peut etre un vecteur : on rend les lignes qui correspondent a l'un de ses
#' elements.
#'
#' @details
#' Le registre garde ce qui est saisi : [registre5_coupe()] et
#' [registre7_ecriture()] enregistrent le libelle tel quel, ou le code si
#' l'utilisateur choisit le code propose. Le libelle connu est traduit en code
#' a l'export seulement ([sommier_exporter_flux()]) ; un texte inconnu reste
#' libre, et n'aura pas de prix cote nemeton.
#'
#' @param texte Texte saisi (ou vecteur de textes), ou `NULL` pour tout le
#'   referentiel.
#' @return Un `data.frame` : `code_p1`, `lib_espar`, `espece_sci`.
#' @examples
#' sommier_essences("hetre")
#' @export
sommier_essences <- function(texte = NULL) {
  ref <- essences_p1()
  if (is.null(texte)) {
    return(ref)
  }
  t <- unique(essence_normaliser(texte[!is.na(texte)]))
  t <- t[nzchar(t)]
  if (length(t) == 0L) {
    return(ref[0L, , drop = FALSE])
  }
  lib <- .essences_cache$norm_lib
  code <- .essences_cache$norm_code
  garde <- vapply(seq_len(nrow(ref)), function(i) {
    any(code[[i]] == t | lib[[i]] == t | grepl_fixe(t, lib[[i]]))
  }, logical(1))
  ref[garde, , drop = FALSE]
}

# Chaque motif de `t` figure-t-il dans `cible` ?
grepl_fixe <- function(t, cible) {
  vapply(t, function(m) grepl(m, cible, fixed = TRUE), logical(1))
}

# Code a quatre lettres d'un code ou libelle connu (correspondance exacte), ou
# le texte tel quel s'il est inconnu. Sert l'export seulement.
essence_vers_code <- function(texte) {
  if (is.null(texte) || length(texte) != 1L || is.na(texte)) {
    return(texte)
  }
  essences_p1()
  t <- essence_normaliser(texte)
  if (!nzchar(t)) {
    return(texte)
  }
  i <- which(.essences_cache$norm_code == t | .essences_cache$norm_lib == t)
  if (length(i) == 1L) .essences_cache$ref$code_p1[[i]] else texte
}
