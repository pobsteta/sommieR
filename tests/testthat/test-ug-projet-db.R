# Liaison des unites de gestion au projet de l'application (mission 204) :
# `id_ugf` de l'export des flux = `ug_id` du projet, repli sur le numero
# d'affichage, empreintes du registre inchangees.

test_that("ug_projet_lire : data.frame, fichier et repertoire, sinon erreur claire", {
  df <- data.frame(ug_id = c("ug_1", "ug_2", NA), label = c("A", "B", "C"))
  expect_equal(ug_projet_lire(df)$ug_id, c("ug_1", "ug_2"))
  d <- withr::local_tempdir()
  jsonlite::write_json(df, file.path(d, "ugs.json"), auto_unbox = TRUE)
  expect_equal(ug_projet_lire(d)$label, c("A", "B"))
  expect_equal(ug_projet_lire(file.path(d, "ugs.json"))$ug_id, c("ug_1", "ug_2"))
  expect_error(ug_projet_lire(file.path(d, "absent.json")), "introuvable")
  expect_error(ug_projet_lire(data.frame(x = 1)), "ug_id")
  expect_equal(ug_projet_colonne(df), "label")
  expect_equal(ug_projet_colonne(cbind(df, onf_parcelle = c("1", "2", "3"))),
               "onf_parcelle")
})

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
  expect_error(ug_projet_lire(withr::local_tempdir()), "introuvable")
})

test_that("le descripteur signale les unites sans lien", {
  dp <- vr_descripteur("f", "ht", "privee", Sys.time(),
                       ugf_sans_lien = c("u1", "u2"))
  expect_equal(unlist(dp$contrat$ugf_sans_lien), c("u1", "u2"))
  expect_length(vr_descripteur("f", "ht", "privee", Sys.time())$contrat$ugf_sans_lien, 0L)
})

foret_deux_ug <- function(con) {
  foret <- foret_creer(con, "Foret a deux unites", "privee", surface_ha = 50)
  u1 <- ug_creer(con, foret, "12", "2020-01-01")
  u2 <- ug_creer(con, foret, "13", "2020-01-01")
  vente <- uuid_v4()
  ajouter <- function(registre, payload, id, ug = NULL) {
    sommier_ajouter(con, sommier_entree(
      foret_id = foret, registre = registre, date_evenement = "2026-03-12",
      auteur = "agent-01", payload = payload, id = id, ug_uuid = ug))
  }
  ajouter(7L, registre7_ecriture("bois_sur_pied", 2026, 18000, quantite = 320,
                                 unite = "m3"), vente)
  for (u in c(u1, u2)) {
    ajouter(5L, registre5_coupe("coupe_realisee", 2026, "vente sur pied",
                                volume_m3 = 100, essence = "QUPE",
                                vente_id = vente), uuid_v4(), ug = u)
  }
  list(foret = foret, u1 = u1, u2 = u2)
}

test_that("export : id_ugf = ug_id du projet, repli sur le numero, signale au descripteur", {
  con <- sauter_sans_base()
  withr::defer(DBI::dbDisconnect(con))
  sommier_init_schema(con)
  sommier_init_schema(con)   # idempotent
  f <- foret_deux_ug(con)
  hashes <- function() DBI::dbGetQuery(
    con, "SELECT encode(hash, 'hex') AS h FROM entree_sommier
           WHERE foret_id = $1 ORDER BY seq", params = list(f$foret))$h
  avant <- hashes()
  lire <- function() {
    d <- withr::local_tempdir(.local_envir = parent.frame())
    sommier_exporter_flux(con, f$foret, d)
    list(corr = utils::read.csv(file.path(d, "correspondance_ugf.csv"),
                                colClasses = "character"),
         dp = jsonlite::read_json(file.path(d, "datapackage.json")))
  }

  # Sans lien : numero d'affichage, les deux unites signalees.
  r <- lire()
  expect_setequal(r$corr$id_ugf, c("12", "13"))
  expect_setequal(unlist(r$dp$contrat$ugf_sans_lien), c(f$u1, f$u2))

  # Une unite liee a la main.
  ug_lier_projet(con, f$u1, "ug_1")
  r <- lire()
  expect_equal(r$corr$id_ugf[r$corr$ug_uuid == f$u1], "ug_1")
  expect_equal(r$corr$id_ugf[r$corr$ug_uuid == f$u2], "13")
  expect_equal(unlist(r$dp$contrat$ugf_sans_lien), f$u2)

  # Liaison depuis un ugs.json : u1 deja liee, u2 par son libelle, un libelle
  # inconnu ne lie rien.
  bilan <- ug_lier_projet_depuis(con, f$foret, data.frame(
    ug_id = c("ug_1", "ug_2", "ug_9"), label = c("12", "13", "99")))
  expect_equal(bilan$statut, c("lie", "lie"))
  r <- lire()
  expect_setequal(r$corr$id_ugf, c("ug_1", "ug_2"))
  expect_length(r$dp$contrat$ugf_sans_lien, 0L)

  # Rien n'a ete reecrit au registre.
  expect_identical(hashes(), avant)
  # Un meme ug_id de projet ne vise qu'une unite active.
  expect_error(ug_lier_projet(con, f$u2, "ug_1"), "deja porte")
  expect_error(ug_lier_projet(con, uuid_v4(), "ug_x"), "inconnue")
})

lien <- function(con, u) DBI::dbGetQuery(
  con, "SELECT ug_id_projet AS l FROM ug WHERE uuid = $1",
  params = list(u))$l

test_that("ug_lier_projet : NA defait le lien, une unite cloturee ne se lie pas", {
  con <- sauter_sans_base()
  withr::defer(DBI::dbDisconnect(con))
  sommier_init_schema(con)
  f <- foret_deux_ug(con)
  ug_lier_projet(con, f$u1, "ug_1")
  expect_equal(lien(con, f$u1), "ug_1")
  expect_true(is.na(ug_lier_projet(con, f$u1, NA)))
  expect_true(is.na(lien(con, f$u1)))
  DBI::dbExecute(con, "UPDATE ug SET date_fin = '2025-01-01' WHERE uuid = $1",
                 params = list(f$u2))
  expect_error(ug_lier_projet(con, f$u2, "ug_2"), "cloturee")
})

test_that("relier apres renumerotation : echange, lien retire, rapport", {
  con <- sauter_sans_base()
  withr::defer(DBI::dbDisconnect(con))
  sommier_init_schema(con)
  f <- foret_deux_ug(con)
  ug_lier_projet_depuis(con, f$foret, data.frame(
    ug_id = c("ug_1", "ug_2"), label = c("12", "13")))
  expect_equal(c(lien(con, f$u1), lien(con, f$u2)), c("ug_1", "ug_2"))

  # Echange ug_1 <-> ug_2 : l'index unique ne refuse rien.
  bilan <- ug_lier_projet_depuis(con, f$foret, data.frame(
    ug_id = c("ug_2", "ug_1"), label = c("12", "13")))
  expect_equal(c(lien(con, f$u1), lien(con, f$u2)), c("ug_2", "ug_1"))
  expect_equal(bilan$statut, c("lie", "lie"))
  expect_equal(bilan$ancien_ug_id, c("ug_1", "ug_2"))

  # Le projet ne connait plus l'unite 13 : son lien est retire et rapporte.
  bilan <- ug_lier_projet_depuis(con, f$foret, data.frame(
    ug_id = "ug_5", label = "12"))
  expect_equal(lien(con, f$u1), "ug_5")
  expect_true(is.na(lien(con, f$u2)))
  r13 <- bilan[bilan$numero_affichage == "13", ]
  expect_equal(r13$statut, "lien_retire")
  expect_equal(r13$ancien_ug_id, "ug_1")
  d <- withr::local_tempdir()
  sommier_exporter_flux(con, f$foret, d)
  dp <- jsonlite::read_json(file.path(d, "datapackage.json"))
  expect_equal(unlist(dp$contrat$ugf_sans_lien), f$u2)
})

test_that("ug_lier_projet_depuis : colonne d'appariement, onf_parcelle par defaut", {
  con <- sauter_sans_base()
  withr::defer(DBI::dbDisconnect(con))
  sommier_init_schema(con)
  f <- foret_deux_ug(con)   # numeros d'affichage 12 et 13
  ugs <- data.frame(ug_id = c("ug_1", "ug_2"), label = c("A", "B"),
                    onf_parcelle = c("12", "13"))
  b <- ug_lier_projet_depuis(con, f$foret, ugs)
  expect_equal(attr(b, "colonne"), "onf_parcelle")
  expect_equal(b$statut, c("lie", "lie"))
  expect_equal(lien(con, f$u1), "ug_1")

  # onf_parcelle vide : repli sur label.
  ugs$onf_parcelle <- c("", NA)
  ugs$label <- c("13", "12")
  b <- ug_lier_projet_depuis(con, f$foret, ugs)
  expect_equal(attr(b, "colonne"), "label")
  expect_equal(lien(con, f$u1), "ug_2")

  # Colonne imposee ; colonne absente refusee.
  ugs$onf_parcelle <- c("12", "13")
  b <- ug_lier_projet_depuis(con, f$foret, ugs, colonne = "label")
  expect_equal(attr(b, "colonne"), "label")
  expect_error(ug_lier_projet_depuis(con, f$foret, ugs, colonne = "nope"),
               "colonne")
  # Ni onf_parcelle ni label : erreur claire.
  expect_error(ug_lier_projet_depuis(con, f$foret, data.frame(ug_id = "a")),
               "label")
})

test_that("ug_lier_projet_depuis ne devine rien : sans correspondance et ambigu", {
  con <- sauter_sans_base()
  withr::defer(DBI::dbDisconnect(con))
  sommier_init_schema(con)
  f <- foret_deux_ug(con)
  bilan <- ug_lier_projet_depuis(con, f$foret, data.frame(
    ug_id = c("ug_1", "ug_2"), label = c("12", "12")))
  expect_equal(bilan$statut[bilan$numero_affichage == "12"], "ambigu")
  expect_equal(bilan$statut[bilan$numero_affichage == "13"], "sans_correspondance")
  expect_true(all(is.na(bilan$ug_id)))
  expect_equal(DBI::dbGetQuery(
    con, "SELECT count(*)::int AS n FROM ug WHERE foret_id = $1
            AND ug_id_projet IS NOT NULL", params = list(f$foret))$n, 0L)
})

test_that("bout en bout : projet a la nemetonshiny -> liaison -> export, ug_1 / ug_2", {
  con <- sauter_sans_base()
  withr::defer(DBI::dbDisconnect(con))
  sommier_init_schema(con)
  for (v in c("v1", "v2")) {
    f <- foret_deux_ug(con)
    # Repertoire du projet : data/ugs.json, apparie sur onf_parcelle = 12 / 13.
    bilan <- ug_lier_projet_depuis(con, f$foret, fixture_projet(v))
    expect_equal(attr(bilan, "colonne"), "onf_parcelle")
    expect_equal(bilan$statut, c("lie", "lie"))
    d <- withr::local_tempdir()
    sommier_exporter_flux(con, f$foret, d)
    corr <- utils::read.csv(file.path(d, "correspondance_ugf.csv"),
                            colClasses = "character")
    expect_equal(corr$id_ugf[match(c(f$u1, f$u2), corr$ug_uuid)],
                 c("ug_1", "ug_2"), info = v)
    dp <- jsonlite::read_json(file.path(d, "datapackage.json"))
    expect_length(dp$contrat$ugf_sans_lien, 0L)
  }
})
