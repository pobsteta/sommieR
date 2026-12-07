# Mission 194 : codes d'essence a quatre lettres, et empreintes figees des
# entrees passees (ni leur payload ni leur hachage ne changent).

# Calculees le 2026-12-07 (mission 194) sur des entrees dont le payload ne
# passe par aucun code d'essence : elles doivent rester figees.
EMPREINTES_FIGEES_194 <- c(
  "80b4b287936291b1aa28a74a5e6817b6ff11a2fd75ad1b360f607f8ad643e74e",
  "cb488d0466668f1990a7b261a061d6f2864311e2eb3793673ab24b8c232e2b60",
  "93b16bcead2f5eaf355d6bd0abc4f09d8f226b3fed2ff65f3fdc7720560cb8f9"
)

test_that("le referentiel ne contient que des codes a quatre lettres, sans doublon", {
  ref <- sommier_essences()
  expect_true(nrow(ref) >= 20L)
  expect_true(all(grepl("^[A-Z]{4}$", ref$code_p1)))
  expect_false(anyDuplicated(ref$code_p1) > 0L)
  expect_true(all(c("FASY", "QUPE", "PSME") %in% ref$code_p1))
})

test_that("sommier_essences propose le code depuis un libelle, sans casse ni accent", {
  expect_equal(sommier_essences("hetre")$code_p1, "FASY")
  expect_equal(sommier_essences("CHENE sessile")$code_p1, "QUPE")
  expect_true(all(c("QURO", "QUPE") %in% sommier_essences("chene")$code_p1))
  expect_equal(nrow(sommier_essences("essence imaginaire")), 0L)
})

test_that("un libelle ou un code connu est enregistre avec son code, le reste reste libre", {
  r7 <- function(...) registre7_ecriture("bois_sur_pied", 2026, 100, ...)
  expect_equal(r7(essence = "Hêtre")$essence, "FASY")
  expect_equal(r7(essence = "fasy")$essence, "FASY")
  expect_equal(r7(essence = "Feuillus divers")$essence, "Feuillus divers")
  r5 <- function(...) registre5_coupe("coupe_realisee", 2026, "x", 10, ...)
  expect_equal(r5(essence = "Chêne sessile")$essence, "QUPE")
  expect_equal(r5(essence = "HET")$essence, "HET")
  expect_false("essence" %in% names(r7()))
})

test_that("empreintes figees : des entrees passees se verifient a l'identique", {
  e1 <- entree_test(1L, registre = 7L, payload = registre7_ecriture(
    "bois_sur_pied", 2026, 1000, essence = "Feuillus divers"))
  e2 <- entree_test(2L, registre = 5L, payload = registre5_coupe(
    "coupe_realisee", 2026, "amelioration", 10, essence = "HET"))
  e3 <- entree_test(3L, registre = 5L)
  chaine <- sommier_chainer(list(e1, e2, e3))
  hex <- vapply(chaine, function(e) empreinte_hex(e$hash), character(1))
  expect_equal(hex, EMPREINTES_FIGEES_194)
})
