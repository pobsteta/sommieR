# Mission 194 : codes d'essence a quatre lettres (proposes a la saisie,
# traduits a l'export seulement) et empreintes figees des entrees passees.

test_that("le referentiel ne contient que des codes a quatre lettres, sans doublon", {
  ref <- sommier_essences()
  expect_true(nrow(ref) >= 20L)
  expect_true(all(grepl("^[A-Z]{4}$", ref$code_p1)))
  expect_false(anyDuplicated(ref$code_p1) > 0L)
  expect_true(all(c("FASY", "QUPE", "PSME") %in% ref$code_p1))
})

test_that("la copie du referentiel est celle de nemeton (code, libelle, nom latin)", {
  skip_if_not_installed("nemeton")
  src <- system.file("extdata", "ifn_espar_correspondance.csv",
                     package = "nemeton")
  skip_if(!nzchar(src), "ifn_espar_correspondance.csv absent de nemeton installe.")
  nem <- utils::read.csv(src, colClasses = "character", encoding = "UTF-8")
  nem <- nem[nzchar(nem$code_p1), ]
  nem <- nem[!duplicated(nem$code_p1), ]
  ref <- sommier_essences()
  nem <- nem[match(ref$code_p1, nem$code_p1), ]
  expect_false(anyNA(nem$code_p1))
  expect_equal(ref$lib_espar, nem$lib_espar)
  expect_equal(ref$espece_sci, nem$espece_sci)
})

test_that("sommier_essences propose le code depuis un libelle, sans casse ni accent", {
  expect_equal(sommier_essences("hetre")$code_p1, "FASY")
  expect_equal(sommier_essences("CHENE sessile")$code_p1, "QUPE")
  expect_true(all(c("QURO", "QUPE") %in% sommier_essences("chene")$code_p1))
  expect_equal(nrow(sommier_essences("essence imaginaire")), 0L)
})

test_that("sommier_essences accepte un vecteur et rend vide un texte sans lettre", {
  expect_equal(sort(sommier_essences(c("hetre", "chene sessile"))$code_p1),
               c("FASY", "QUPE"))
  expect_equal(nrow(sommier_essences(c("hetre", NA))), 1L)
  expect_equal(nrow(sommier_essences("//")), 0L)
  expect_equal(nrow(sommier_essences("")), 0L)
  expect_equal(nrow(sommier_essences(character())), 0L)
})

test_that("la normalisation ne depend pas de la langue de la machine", {
  x <- c("Chêne SÉssile / x", "Hêtre", "Œil")
  attendu <- c("chene sessile x", "hetre", "oeil")
  expect_equal(essence_normaliser(x), attendu)
  withr::with_locale(c(LC_CTYPE = "C"), {
    expect_equal(essence_normaliser(x), attendu)
    expect_equal(essence_vers_code(x[[2]]), "FASY")
    expect_equal(sommier_essences("CHÊNE sessile")$code_p1, "QUPE")
  })
})

test_that("le registre garde le libelle saisi : seul l'export le traduit", {
  r7 <- function(...) registre7_ecriture("bois_sur_pied", 2026, 100, ...)
  r5 <- function(...) registre5_coupe("coupe_realisee", 2026, "x", 10, ...)
  expect_equal(r7(essence = "Hêtre")$essence, "Hêtre")
  expect_equal(r5(essence = "Chêne sessile")$essence, "Chêne sessile")
  # Le code choisi par l'utilisateur est enregistre tel quel.
  expect_equal(r7(essence = "FASY")$essence, "FASY")
  expect_equal(r5(essence = "HET")$essence, "HET")
  expect_false("essence" %in% names(r7()))
  # La traduction (a l'export) : code, libelle connu, texte libre.
  expect_equal(essence_vers_code("Chêne sessile"), "QUPE")
  expect_equal(essence_vers_code("FASY"), "FASY")
  expect_equal(essence_vers_code("Feuillus divers"), "Feuillus divers")
})

# Calculees le 2026-12-07 (mission 194) avec le code de `main` ET celui de la
# branche (memes valeurs), entrees dont le payload est celui que
# produit `main` : le libelle « Hetre » (4e) est garde tel quel, donc hache tel
# quel. Elles doivent rester figees.
EMPREINTES_FIGEES_194 <- c(
  "80b4b287936291b1aa28a74a5e6817b6ff11a2fd75ad1b360f607f8ad643e74e",
  "cb488d0466668f1990a7b261a061d6f2864311e2eb3793673ab24b8c232e2b60",
  "93b16bcead2f5eaf355d6bd0abc4f09d8f226b3fed2ff65f3fdc7720560cb8f9",
  "ad231f718bb360cc1a23131bed8dbe54103f25f4cc359f588ce6f2280581301f"
)

test_that("empreintes figees : des entrees passees se verifient a l'identique", {
  e1 <- entree_test(1L, registre = 7L, payload = registre7_ecriture(
    "bois_sur_pied", 2026, 1000, essence = "Feuillus divers"))
  e2 <- entree_test(2L, registre = 5L, payload = registre5_coupe(
    "coupe_realisee", 2026, "amelioration", 10, essence = "HET"))
  e3 <- entree_test(3L, registre = 5L)
  e4 <- entree_test(4L, registre = 7L, payload = registre7_ecriture(
    "bois_sur_pied", 2026, 500, essence = "Hêtre"))
  chaine <- sommier_chainer(list(e1, e2, e3, e4))
  hex <- vapply(chaine, function(e) empreinte_hex(e$hash), character(1))
  expect_equal(hex, EMPREINTES_FIGEES_194)
  expect_equal(chaine[[4]]$payload$essence, "Hêtre")
})
