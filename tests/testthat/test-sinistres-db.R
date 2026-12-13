# Mission 248 : sinistres au registre 8, correction, refus, export 1.1.
# Base de test seulement.

nouvelle_base_sin <- function(env = parent.frame()) {
  con <- sauter_sans_base()
  withr::defer(DBI::dbDisconnect(con), envir = env)
  sommier_init_schema(con)
  con
}

ecrire_sin <- function(con, foret, payload, date = "1999-12-26", id = NULL,
                       corrige_id = NULL, ug = NULL, registre = 8L) {
  id <- if (is.null(id)) uuid_v4() else id
  sommier_ajouter(con, sommier_entree(
    foret_id = foret, registre = registre, date_evenement = date,
    auteur = "agent-01", payload = payload, id = id,
    corrige_id = corrige_id, ug_uuid = ug))
  id
}

lire_csv_sin <- function(chemin) {
  utils::read.csv(chemin, colClasses = "character", na.strings = character(0),
                  fileEncoding = "UTF-8", check.names = FALSE)
}

test_that("un sinistre s'ecrit, se corrige par remplacement, ne s'efface pas", {
  con <- nouvelle_base_sin()
  foret <- foret_creer(con, "Foret sinistres A", "privee", surface_ha = 50)
  a <- ecrire_sin(con, foret, registre8_sinistre("tempete", 850, exceptionnel = TRUE))
  b <- ecrire_sin(con, foret, registre8_sinistre("tempete", 900, exceptionnel = TRUE),
                  corrige_id = a)
  expect_true(sommier_verifier(con, foret)$valide)
  # Une entree ne se corrige qu'une fois.
  expect_error(
    ecrire_sin(con, foret, registre8_sinistre("tempete", 950, exceptionnel = TRUE),
               corrige_id = a),
    "corrig")
  # Refus de toute modification ou effacement (declencheurs).
  expect_error(DBI::dbExecute(con, "UPDATE entree_sommier SET auteur = 'x' WHERE id = $1",
                              params = list(a)), "append-only")
  expect_error(DBI::dbExecute(con, "DELETE FROM entree_sommier WHERE id = $1",
                              params = list(b)), "append-only")
  expect_true(sommier_verifier(con, foret)$valide)
})

test_that("un sinistre ne corrige qu'un sinistre, id_flux vise le registre 7", {
  con <- nouvelle_base_sin()
  foret <- foret_creer(con, "Foret sinistres B", "privee", surface_ha = 50)
  autre <- ecrire_sin(con, foret, registre8_phenomene("tempete", "Chablis"))
  expect_error(
    ecrire_sin(con, foret, registre8_sinistre("tempete", 1, exceptionnel = TRUE),
               corrige_id = autre),
    "ne corrige qu'un sinistre")
  # Et l'inverse : une entree qui n'est pas un sinistre ne remplace pas un
  # sinistre (il sortirait de la vue courante en restant dans l'export).
  sin <- ecrire_sin(con, foret, registre8_sinistre("tempete", 100))
  expect_error(
    ecrire_sin(con, foret, registre8_phenomene("tempete", "Chablis"),
               corrige_id = sin),
    "seule une entree `sinistre`")
  # Meme refus dans un seul lot (le sinistre est ecrit plus tot dans le lot).
  f1 <- uuid_v4()
  expect_error(
    sommier_ajouter(con, list(
      sommier_entree(foret_id = foret, registre = 8L,
                     date_evenement = "2001-01-01", auteur = "agent-01",
                     payload = registre8_sinistre("incendie", 5), id = f1),
      sommier_entree(foret_id = foret, registre = 8L,
                     date_evenement = "2001-01-02", auteur = "agent-01",
                     payload = registre8_phenomene("incendie", "Feu"),
                     corrige_id = f1))),
    "seule une entree `sinistre`")
  expect_equal(DBI::dbGetQuery(con, "SELECT count(*)::int AS n FROM entree_sommier
                                      WHERE id = $1", params = list(f1))$n, 0L)
  expect_error(
    ecrire_sin(con, foret, registre8_sinistre("tempete", 1, exceptionnel = TRUE,
                                              id_flux = uuid_v4())),
    "id_flux")
  expect_error(
    ecrire_sin(con, foret, registre8_sinistre("tempete", 1, exceptionnel = TRUE,
                                              id_flux = autre)),
    "registre 7")
  vente <- ecrire_sin(con, foret,
                      registre7_ecriture("bois_faconnes", 1999, 5000),
                      registre = 7L)
  expect_error(
    ecrire_sin(con, foret, registre8_sinistre("tempete", 1, exceptionnel = TRUE,
                                              id_flux = vente)), NA)
  # Une unite d'une autre foret est refusee, comme aux autres registres.
  ug_autre <- ug_creer(con, foret_creer(con, "Foret sinistres C", "privee",
                                        surface_ha = 5), "1", "2020-01-01")
  expect_error(
    ecrire_sin(con, foret, registre8_sinistre("incendie", 1, exceptionnel = FALSE),
               ug = ug_autre),
    "n'appartient pas")
})

test_that("export 1.1 : sinistres.csv conforme, corrige_id, ug, id_flux", {
  con <- nouvelle_base_sin()
  foret <- foret_creer(con, "Foret sinistres D", "privee", surface_ha = 50)
  ug <- ug_creer(con, foret, "1", "2020-01-01")
  vente <- ecrire_sin(con, foret,
                      registre7_ecriture("bois_faconnes", 2000, 5000),
                      registre = 7L, date = "2000-03-01")
  a <- ecrire_sin(con, foret, registre8_sinistre("tempete", 850, exceptionnel = TRUE, id_evenement = "lothar-1999", essence = "Hetre",
    surface_ha = 12, volume_recupere_m3 = 700, mode_vente = "faconne",
    valeur_recuperee_eur = 21000, indemnite_assurance_eur = 1500.5,
    id_flux = vente, commentaire = "a, \"b\""))
  b <- ecrire_sin(con, foret, registre8_sinistre("tempete", 900, exceptionnel = TRUE,
                                                 id_evenement = "lothar-1999"),
                  corrige_id = a, ug = ug)
  dossier <- withr::local_tempdir()
  ch <- sommier_exporter_flux(con, foret, dossier, sinistres_exhaustif = TRUE,
                              annees_observees = 30)
  expect_true(file.exists(ch[["sinistres"]]))
  s <- lire_csv_sin(file.path(dossier, "sinistres.csv"))
  expect_equal(names(s), COLONNES_SINISTRES_VR)
  expect_equal(s$id_sinistre, c(a, b))
  expect_equal(s$corrige_id, c("", a))
  expect_equal(s$date_evenement, c("1999-12-26", "1999-12-26"))
  expect_equal(s$exceptionnel, c("true", "true"))
  expect_equal(s$ug_uuid, c("", ug))
  expect_equal(s$id_flux, c(vente, ""))
  expect_equal(s$indemnite_assurance_eur, c("1500.5", ""))
  expect_equal(s$commentaire[[1]], "a, \"b\"")
  # Les cles etrangeres du descripteur tiennent.
  expect_true(all(s$id_flux[nzchar(s$id_flux)] %in%
                    lire_csv_sin(file.path(dossier, "flux.csv"))$id_flux))
  corr <- lire_csv_sin(file.path(dossier, "correspondance_ugf.csv"))
  expect_true(ug %in% corr$ug_uuid)
  dp <- jsonlite::read_json(file.path(dossier, "datapackage.json"))
  expect_equal(dp$contrat$contrat_version, "1.1")
  r <- dp$resources[[4]]
  expect_equal(r$name, "sinistres")
  expect_true(r$exhaustif)
  expect_equal(r$annees_observees, 30)
})

test_that("sans sinistre : paquet 1.0 ; vide declare exhaustif : fichier vide 1.1", {
  con <- nouvelle_base_sin()
  foret <- foret_creer(con, "Foret sinistres E", "privee", surface_ha = 50)
  d0 <- withr::local_tempdir()
  ch0 <- sommier_exporter_flux(con, foret, d0)
  expect_false("sinistres" %in% names(ch0))
  expect_false(file.exists(file.path(d0, "sinistres.csv")))
  expect_equal(jsonlite::read_json(file.path(d0, "datapackage.json"))$contrat$contrat_version,
               "1.0")
  ch1 <- sommier_exporter_flux(con, foret, d0, sinistres_exhaustif = TRUE,
                               annees_observees = 12)
  s <- lire_csv_sin(ch1[["sinistres"]])
  expect_equal(nrow(s), 0L)
  expect_equal(names(s), COLONNES_SINISTRES_VR)
  # Reexporter sans declaration retire le fichier que le descripteur ne
  # declare plus.
  sommier_exporter_flux(con, foret, d0)
  expect_false(file.exists(file.path(d0, "sinistres.csv")))
  expect_error(sommier_exporter_flux(con, foret, d0, sinistres_exhaustif = "oui"),
               "sinistres_exhaustif")
  expect_error(sommier_exporter_flux(con, foret, d0, annees_observees = 0),
               "annees_observees")
})
