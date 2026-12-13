# Mission 248 : le sinistre (registre 8) et sa ligne de sinistres.csv, sans base.

test_that("registre8_sinistre construit un payload valide, champs vides absents", {
  p <- registre8_sinistre("tempete", TRUE, 850, id_evenement = "lothar-1999",
                          essence = "EPC", surface_ha = 12,
                          volume_recupere_m3 = 700, mode_vente = "faconne",
                          valeur_recuperee_eur = 21000,
                          indemnite_assurance_eur = 0)
  expect_equal(p$type_entree, "sinistre")
  expect_true(p$exceptionnel)
  expect_false("commentaire" %in% names(p))
  expect_false("id_flux" %in% names(p))
  expect_equal(registre8_depuis_payload(p), p)
})

test_that("registre8_sinistre refuse les valeurs hors contrat", {
  expect_error(registre8_sinistre("meteorite", FALSE, 1), "alea")
  expect_error(registre8_sinistre("tempete", "oui", 1), "exceptionnel")
  expect_error(registre8_sinistre("tempete", NA, 1), "exceptionnel")
  expect_error(registre8_sinistre("tempete", FALSE, -1), "volume_sinistre_m3")
  expect_error(registre8_sinistre("tempete", FALSE, 10, surface_ha = -1),
               "surface_ha")
  expect_error(registre8_sinistre("tempete", FALSE, 10,
                                  volume_recupere_m3 = 11),
               "volume_recupere_m3")
  expect_error(registre8_sinistre("tempete", FALSE, 10,
                                  volume_recupere_m3 = -1),
               "volume_recupere_m3")
  expect_error(registre8_sinistre("tempete", FALSE, 10, mode_vente = "autre"),
               "mode_vente")
  expect_error(registre8_sinistre("tempete", FALSE, 10,
                                  valeur_recuperee_eur = -1), "valeur")
  expect_error(registre8_sinistre("tempete", FALSE, 10,
                                  indemnite_assurance_eur = -1), "indemnite")
  expect_error(registre8_sinistre("tempete", FALSE, 10, id_flux = "x"),
               "id_flux")
  expect_silent(registre8_sinistre("incendie", FALSE, 0, volume_recupere_m3 = 0))
})

test_that("les quatre alea du contrat, le type et la version de schema", {
  expect_equal(SOMMIER_ALEAS_SINISTRE,
               c("incendie", "tempete", "secheresse_sanitaire", "autre"))
  expect_true("sinistre" %in% SOMMIER_TYPES_EVENEMENT)
  expect_equal(unname(SOMMIER_SCHEMA_VERSIONS["8"]), "r8-1.4.0")
})

test_that("vr_sinistres_depuis_entrees : colonnes du contrat, oui/non, vide", {
  vide <- vr_sinistres_depuis_entrees(data.frame())
  expect_equal(names(vide), COLONNES_SINISTRES_VR)
  expect_equal(nrow(vide), 0L)
  pl <- function(...) as.character(jsonlite::toJSON(
    registre8_sinistre(...), auto_unbox = TRUE))
  e <- data.frame(
    id = c("a", "b"), corrige_id = c(NA, "a"), ug_uuid = c(NA, NA),
    date_evenement = c("1999-12-26", "1999-12-26"),
    payload = c(pl("tempete", TRUE, 850, essence = "Hetre"),
                pl("tempete", FALSE, 900, commentaire = "a, \"b\"")),
    stringsAsFactors = FALSE)
  s <- vr_sinistres_depuis_entrees(e)
  expect_equal(names(s), COLONNES_SINISTRES_VR)
  expect_equal(s$exceptionnel, c("oui", "non"))
  expect_equal(s$corrige_id, c("", "a"))
  expect_equal(s$volume_sinistre_m3, c("850", "900"))
  e$corrige_id <- c("z", "z")
  expect_error(vr_sinistres_depuis_entrees(e), "plus d'une fois")
})

test_that("le descripteur : 1.0 sans sinistres, 1.1 avec, exhaustif et annees", {
  d0 <- vr_descripteur("f", "inconnu", "privee", Sys.time())
  expect_equal(d0$contrat$contrat_version, "1.0")
  expect_equal(vapply(d0$resources, `[[`, "", "name"),
               c("flux", "prelevements", "correspondance_ugf"))
  d1 <- vr_descripteur("f", "inconnu", "privee", Sys.time(),
                       avec_sinistres = TRUE, sinistres_exhaustif = TRUE,
                       annees_observees = 12L)
  expect_equal(d1$contrat$contrat_version, "1.1")
  r <- d1$resources[[4]]
  expect_equal(r$name, "sinistres")
  expect_equal(r$path, "sinistres.csv")
  expect_true(r$exhaustif)
  expect_equal(r$annees_observees, 12L)
  expect_equal(vapply(r$schema$fields, `[[`, "", "name"), COLONNES_SINISTRES_VR)
  d2 <- vr_descripteur("f", "inconnu", "privee", Sys.time(),
                       avec_sinistres = TRUE)
  expect_false(d2$resources[[4]]$exhaustif)
  expect_null(d2$resources[[4]]$annees_observees)
})

test_that("aucune chaine non ASCII dans le code (hors commentaires)", {
  for (f in c("sinistres.R", "export_valeur_risque.R", "registre8.R")) {
    src <- file.path("..", "..", "R", f)
    skip_if_not(file.exists(src), "sources absentes (paquet installe)")
    l <- readLines(src, warn = FALSE, encoding = "bytes")
    l <- l[!grepl("^\\s*#", l, useBytes = TRUE)]
    expect_false(any(grepl("[^\\x01-\\x7F]", l, perl = TRUE, useBytes = TRUE)),
                 info = f)
  }
})
