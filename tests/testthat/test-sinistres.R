# Mission 248 : le sinistre (registre 8) et sa ligne de sinistres.csv, sans base.

test_that("registre8_sinistre construit un payload valide, champs vides absents", {
  p <- registre8_sinistre("tempete", 850, exceptionnel = TRUE, id_evenement = "lothar-1999",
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
  expect_error(registre8_sinistre("meteorite", 1, exceptionnel = FALSE), "alea")
  expect_error(registre8_sinistre("tempete", 1, exceptionnel = "oui"), "exceptionnel")
  expect_error(registre8_sinistre("tempete", 1, exceptionnel = NA), "exceptionnel")
  expect_error(registre8_sinistre("tempete", -1, exceptionnel = FALSE), "volume_sinistre_m3")
  expect_error(registre8_sinistre("tempete", 10, exceptionnel = FALSE, surface_ha = -1),
               "surface_ha")
  expect_error(registre8_sinistre("tempete", 10, exceptionnel = FALSE,
                                  volume_recupere_m3 = 11),
               "volume_recupere_m3")
  expect_error(registre8_sinistre("tempete", 10, exceptionnel = FALSE,
                                  volume_recupere_m3 = -1),
               "volume_recupere_m3")
  expect_error(registre8_sinistre("tempete", 10, exceptionnel = FALSE, mode_vente = "autre"),
               "mode_vente")
  expect_error(registre8_sinistre("tempete", 10, exceptionnel = FALSE,
                                  valeur_recuperee_eur = -1), "valeur")
  expect_error(registre8_sinistre("tempete", 10, exceptionnel = FALSE,
                                  indemnite_assurance_eur = -1), "indemnite")
  expect_error(registre8_sinistre("tempete", 10, exceptionnel = FALSE, id_flux = "x"),
               "id_flux")
  expect_silent(registre8_sinistre("incendie", 0, exceptionnel = FALSE, volume_recupere_m3 = 0))
})

test_that("exceptionnel par defaut selon D46, et la saisie peut le forcer", {
  par_defaut <- function(alea) registre8_sinistre(alea, 10)$exceptionnel
  expect_true(par_defaut("tempete"))
  expect_true(par_defaut("incendie"))
  expect_true(par_defaut("secheresse_sanitaire"))
  expect_false(par_defaut("autre"))
  expect_false(registre8_sinistre("tempete", 10, exceptionnel = FALSE)$exceptionnel)
  expect_true(registre8_sinistre("autre", 10, exceptionnel = TRUE)$exceptionnel)
  expect_type(par_defaut("autre"), "logical")
})

test_that("les 16 colonnes de sinistres.csv, en clair et dans l'ordre du brief", {
  attendues <- c("id_sinistre", "id_evenement", "date_evenement", "alea",
                 "exceptionnel", "ug_uuid", "essence", "surface_ha",
                 "volume_sinistre_m3", "volume_recupere_m3", "mode_vente",
                 "valeur_recuperee_eur", "indemnite_assurance_eur", "id_flux",
                 "corrige_id", "commentaire")
  expect_length(attendues, 16L)
  expect_identical(COLONNES_SINISTRES_VR, attendues)
  expect_identical(names(vr_sinistres_depuis_entrees(data.frame())), attendues)
  d <- vr_descripteur("f", "inconnu", "privee", Sys.time(), avec_sinistres = TRUE)
  champs <- d$resources[[4]]$schema$fields
  expect_identical(vapply(champs, `[[`, "", "name"), attendues)
  type <- vapply(champs, `[[`, "", "type")
  expect_equal(type[attendues == "exceptionnel"], "boolean")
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
    payload = c(pl("tempete", 850, exceptionnel = TRUE, essence = "Hetre"),
                pl("tempete", 900, exceptionnel = FALSE, commentaire = "a, \"b\"")),
    stringsAsFactors = FALSE)
  s <- vr_sinistres_depuis_entrees(e)
  expect_equal(names(s), COLONNES_SINISTRES_VR)
  expect_equal(s$exceptionnel, c("true", "false"))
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
