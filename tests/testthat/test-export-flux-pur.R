# Fonctions pures de l'export du paquet de flux (mission 182) : testables sans
# base. Le paquet de bout en bout est dans test-export-valeur-risque.R.

id_vr <- function(i) sprintf("aaaaaaaa-0000-4000-8000-%012d", i)

entrees_vr <- function() {
  js <- function(...) as.character(jsonlite::toJSON(registre7_ecriture(...),
                                                    auto_unbox = TRUE))
  data.frame(
    id = id_vr(1:3),
    corrige_id = c(NA, NA, id_vr(1)),
    ug_uuid = c(NA, "bbbbbbbb-0000-4000-8000-000000000001", NA),
    date_evenement = c("2026-03-12", "2026-04-02", "2026-03-12"),
    ndp = c(0L, 3L, 0L),
    payload = c(
      js("bois_sur_pied", 2026, 18000, quantite = 320, unite = "m3",
         tiers = "Dupont SARL", essence = "QUPE"),
      js("reboisement", 2026, 3200.5, reference = "F-118, \"lot\" 2"),
      js("bois_sur_pied", 2026, 18400, quantite = 320, unite = "m3")
    ),
    stringsAsFactors = FALSE
  )
}

test_that("flux : colonnes du contrat, sens et rubrique du poste, tiers absent", {
  flux <- vr_flux_depuis_entrees(entrees_vr())
  expect_identical(names(flux), COLONNES_FLUX_VR)
  expect_equal(flux$sens, c("recette", "depense", "recette"))
  expect_equal(flux$rubrique, c("produits", "travaux_neufs", "produits"))
  expect_equal(flux$montant_eur, c("18000", "3200.5", "18400"))
  expect_equal(flux$corrige_id, c("", "", id_vr(1)))
  expect_equal(flux$essence, c("QUPE", "", ""))
  expect_false(any(grepl("Dupont", unlist(flux))))
})

test_that("flux : reprise, poste inconnu de sens valide, poste sans sens", {
  e <- entrees_vr()
  e$payload[[2L]] <- as.character(jsonlite::toJSON(c(
    registre7_ecriture("reboisement", 2026, 10),
    list(reprise = list(source = "tableur"))), auto_unbox = TRUE))
  expect_equal(vr_flux_depuis_entrees(e)$reprise, c("false", "true", "false"))

  e <- entrees_vr()[1L, ]
  e$payload <- '{"poste":"poste_futur","sens":"depense","exercice":2026,"montant_eur":5}'
  flux <- vr_flux_depuis_entrees(e)
  expect_equal(c(flux$poste, flux$sens), c("poste_futur", "depense"))
  e$payload <- '{"poste":"poste_futur","exercice":2026,"montant_eur":5}'
  expect_error(vr_flux_depuis_entrees(e), "poste ou de sens")
})

test_that("aucune entree donne des tables vides aux bonnes colonnes", {
  expect_identical(names(vr_flux_depuis_entrees(entrees_vr()[0L, ])),
                   COLONNES_FLUX_VR)
  vide <- vr_prelevements_depuis_lots(
    data.frame(id = character(), ug_uuid = character(), payload = character()),
    entrees_vr())
  expect_identical(names(vide), COLONNES_PRELEVEMENTS_VR)
  expect_equal(nrow(vide), 0L)
})

test_that("un lot suit la vente corrigee, un lot sans vente exportee est ecarte", {
  lot <- function(i, vente, ...) {
    data.frame(id = id_vr(i), ug_uuid = NA_character_,
               payload = as.character(jsonlite::toJSON(
                 registre5_coupe("coupe_realisee", 2026, "vente", 100,
                                 essence = "QUPE", vente_id = vente, ...),
                 auto_unbox = TRUE)),
               stringsAsFactors = FALSE)
  }
  lots <- rbind(
    lot(11, id_vr(1), classe_diametre_cm = 40, date_exploitation = "2026-05-20"),
    lot(12, id_vr(2)),
    lot(13, "cccccccc-0000-4000-8000-000000000001")
  )
  p <- vr_prelevements_depuis_lots(lots, entrees_vr())
  # La vente 1 est corrigee par 3 : le lot 11 pointe la vente courante.
  expect_equal(p$id_prelevement, id_vr(11:12))
  expect_equal(p$id_flux, c(id_vr(3), id_vr(2)))
  expect_equal(p$classe_diametre_cm, c("40", ""))
  expect_equal(p$date_exploitation, c("2026-05-20", ""))
  expect_equal(p$volume_m3, c("100", "100"))
})

test_that("une chaine de corrections cyclique ne boucle pas", {
  e <- entrees_vr()
  e$corrige_id[[1L]] <- id_vr(3)
  expect_true(vr_vente_courante(id_vr(1), e) %in% id_vr(1:3))
})

test_that("CSV : UTF-8 sans BOM, en-tete nu, guillemets au besoin, vides sans NA", {
  chemin <- withr::local_tempfile(fileext = ".csv")
  x <- vr_flux_depuis_entrees(entrees_vr())
  x$libelle <- c("Chêne, hêtre", "", "a\"b")
  vr_ecrire_csv(x, chemin)
  octets <- readBin(chemin, "raw", file.size(chemin))
  expect_false(identical(octets[1:3], as.raw(c(0xEF, 0xBB, 0xBF))))
  lignes <- readLines(chemin, encoding = "UTF-8")
  expect_match(lignes[[1L]], "^id_flux,corrige_id,reprise,")
  expect_false(any(grepl("(^|,)(NA|null)(,|$)", lignes)))
  relu <- utils::read.csv(chemin, colClasses = "character",
                          na.strings = character(0), fileEncoding = "UTF-8")
  expect_equal(relu$libelle, x$libelle)
  expect_equal(relu$reference[[2L]], "F-118, \"lot\" 2")
  # Table vide : l'en-tete seul.
  vr_ecrire_csv(vr_table_vide(COLONNES_PRELEVEMENTS_VR), chemin)
  expect_equal(readLines(chemin), paste(COLONNES_PRELEVEMENTS_VR, collapse = ","))
})

test_that("descripteur : contrat 1.0, ressources, cles etrangeres declarees", {
  d <- vr_descripteur("3f2b1c4d-5e6f-4a7b-8c9d-0e1f2a3b4c5d", "ttc", "privee",
                      as.POSIXct("2026-12-06 10:00:00", tz = "UTC"))
  expect_equal(d$contrat$contrat_version, "1.0")
  expect_equal(d$contrat$exporte_le, "2026-12-06T10:00:00Z")
  expect_equal(d$contrat$regime_tva, "ttc")
  expect_equal(d$contrat$statut_foret, "privee")
  noms <- vapply(d$resources, `[[`, "", "name")
  expect_equal(noms, c("flux", "prelevements", "correspondance_ugf"))
  champs <- vapply(d$resources[[1L]]$schema$fields, `[[`, "", "name")
  expect_identical(champs, COLONNES_FLUX_VR)
  champs <- vapply(d$resources[[2L]]$schema$fields, `[[`, "", "name")
  expect_identical(champs, COLONNES_PRELEVEMENTS_VR)
})
