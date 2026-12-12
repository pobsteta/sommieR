# Lecture du ugs.json d'un projet (mission 227) : sans base, tourne partout.

fixture_projet <- function(v) testthat::test_path("fixtures", "projet-nemetonshiny", v)

test_that("ug_projet_lire : forme par colonnes et enveloppe schema_ug 2 de nemetonshiny", {
  for (v in c("v1", "v2")) {
    # Repertoire du projet (data/ugs.json), repertoire data/ et fichier.
    for (chemin in c(fixture_projet(v), file.path(fixture_projet(v), "data"),
                     file.path(fixture_projet(v), "data", "ugs.json"))) {
      u <- ug_projet_lire(chemin)
      expect_equal(u$ug_id, c("ug_1", "ug_2"), info = chemin)
      expect_equal(u$onf_parcelle, c("12", "13"), info = chemin)
    }
  }
  u <- ug_projet_lire(fixture_projet("v2"))
  expect_equal(u$vocation, c("production", NA))
  expect_equal(ug_projet_colonne(u), "onf_parcelle")
})

test_that("ug_projet_lire : une seule unite, null, forme par lignes", {
  d <- withr::local_tempdir()
  ecrire <- function(txt) { f <- file.path(d, "ugs.json"); writeLines(txt, f); f }
  u <- ug_projet_lire(ecrire('{"ug_id": "ug_1", "label": "A"}'))
  expect_equal(c(u$ug_id, u$label), c("ug_1", "A"))
  u <- ug_projet_lire(ecrire(
    '[{"ug_id":"ug_1","label":"A"},{"ug_id":"ug_2","label":null,"x":1}]'))
  expect_equal(u$ug_id, c("ug_1", "ug_2"))
  expect_equal(u$label, c("A", NA))
})

test_that("ug_projet_lire : toute autre forme est refusee clairement", {
  d <- withr::local_tempdir()
  refus <- function(txt, msg) {
    f <- file.path(d, "ugs.json"); writeLines(txt, f)
    expect_error(ug_projet_lire(f), msg, info = txt)
  }
  refus("{}", "forme non reconnue")
  refus("[]", "forme non reconnue")
  refus("[1, 2]", "forme non reconnue")
  refus('{"schema_ug": 3, "ugs": {"ug_id": ["a"]}}', "schema_ug")
  refus('{"schema_ug": 2}', "sans `ugs`")
  refus('{"ug_id": ["a", "b"], "label": ["A"]}', "longueurs differentes")
  refus('{"label": ["A"]}', "ug_id")
  refus("pas du json", "illisible")
  refus('{"ug_id": ["a"], "": ["x"]}', "colonne sans nom")
  refus('{"ug_id": [["a", "b"]]}', "valeur simple")
  refus('{"schema_ug": 2, "ugs": []}', "sans table")
  expect_error(ug_projet_lire(withr::local_tempdir()), "introuvable")
})

test_that("ug_projet_lire : liste deja lue (sans fichier) et data.frame", {
  l <- list(ug_id = list("ug_1", "ug_2"), label = list("A", "B"))
  expect_equal(ug_projet_lire(l)$label, c("A", "B"))
  expect_equal(ug_projet_lire(list(list(ug_id = "ug_1")))$ug_id, "ug_1")
})
