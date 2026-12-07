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
  suppressWarnings(expect_error(ug_lier_projet(con, f$u2, "ug_1")))
  expect_error(ug_lier_projet(con, uuid_v4(), "ug_x"), "inconnue")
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
