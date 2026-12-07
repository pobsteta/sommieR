# Mission 194 : l'export (fonction pure, sans base) signale la double
# correction et porte le code d'essence.

entrees_vr <- function(ids, corriges, essence = NULL) {
  p <- jsonlite::toJSON(c(list(poste = "bois_sur_pied", sens = "recette",
                               rubrique = "produits", exercice = 2026,
                               montant_eur = 1),
                          if (!is.null(essence)) list(essence = essence)),
                        auto_unbox = TRUE)
  data.frame(id = ids, corrige_id = corriges, ug_uuid = NA_character_,
             date_evenement = "2026-03-01", ndp = 0L,
             payload = as.character(p), stringsAsFactors = FALSE)
}

test_that("l'export signale une entree corrigee deux fois au lieu d'ecrire un paquet refuse", {
  a <- "aaaaaaaa-0000-4000-8000-00000000000"
  ids <- paste0(a, 1:3)
  entrees <- entrees_vr(ids, c(NA, ids[1], ids[1]))
  expect_error(vr_flux_depuis_entrees(entrees),
               "corrigees plus d'une fois.*aaaaaaaa-0000-4000-8000-000000000001")
  expect_error(vr_flux_depuis_entrees(entrees[1:2, ]), NA)
})

test_that("l'export porte le code d'essence d'un libelle connu, ecrit avant", {
  e <- entrees_vr("aaaaaaaa-0000-4000-8000-000000000001", NA_character_,
                  essence = "Hêtre")
  expect_equal(vr_flux_depuis_entrees(e)$essence, "FASY")
  e2 <- entrees_vr("aaaaaaaa-0000-4000-8000-000000000001", NA_character_,
                   essence = "Feuillus divers")
  expect_equal(vr_flux_depuis_entrees(e2)$essence, "Feuillus divers")
})

test_that("export : Chêne sessile saisi donne QUPE dans le paquet", {
  e <- entrees_vr("aaaaaaaa-0000-4000-8000-000000000001", NA_character_,
                  essence = "Chêne sessile")
  expect_equal(vr_flux_depuis_entrees(e)$essence, "QUPE")
  lots <- data.frame(
    id = "bbbbbbbb-0000-4000-8000-000000000001", ug_uuid = NA_character_,
    payload = as.character(jsonlite::toJSON(list(
      vente_id = e$id, essence = "Chêne sessile", volume_m3 = 5,
      classe_diametre_cm = 40), auto_unbox = TRUE)),
    stringsAsFactors = FALSE)
  expect_equal(vr_prelevements_depuis_lots(lots, e)$essence, "QUPE")
})
