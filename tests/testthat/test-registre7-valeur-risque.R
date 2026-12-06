# Lot 1 « Valeur & risque » (mission 178) : nouveaux postes et nouveaux champs
# du registre 7, ecrits AVANT le code (missions 179-182).
# Source : specs/076-valeur-et-risque/spec.md, annexe B (missions 11 et 12), et
# contrat-flux.md 1.0 de nemeton. Regle commune de l'annexe B : champs et
# postes AJOUTES seulement, jamais de reecriture d'une entree passee.
#
# Rouge attendu jusqu'aux missions 179-182 : chaque test se saute proprement
# tant que le champ ou le poste vise n'existe pas.

POSTES_ACTUELS <- c(
  "bois_sur_pied", "bois_faconnes", "bois_delivres", "chasse_peche",
  "concessions", "subventions", "autres_produits",
  "entretien_peuplements", "entretien_infrastructure", "entretien_tourisme",
  "entretien_chasse_peche", "exploitation_regie",
  "reboisement", "equipement", "tourisme_neuf",
  "impots_fonciers", "frais_garderie", "honoraires", "autres_frais"
)
POSTES_DEDIES <- c("assurances", "desserte_equipements", "foncier",
                   "reboisement_investissement")

skip_sans_postes_dedies <- function() {
  skip_if_not(all(POSTES_DEDIES %in% SOMMIER_POSTES_COMPTABLES$poste),
              "postes dedies (mission 11) pas encore crees")
}

skip_sans_essence <- function() {
  skip_if_not("essence" %in% names(formals(registre7_ecriture)),
              "champ essence (mission 12) pas encore ajoute")
}

test_that("les 19 postes actuels restent, avec leur sens et leur rubrique", {
  # Ajout seul : les entrees passees citent ces postes, ils ne bougent pas.
  p <- SOMMIER_POSTES_COMPTABLES
  expect_true(all(POSTES_ACTUELS %in% p$poste))
  attendu <- c(rep("recette", 7L), rep("depense", 12L))
  expect_equal(p$sens[match(POSTES_ACTUELS, p$poste)], attendu)
  expect_equal(p$rubrique[match(POSTES_ACTUELS, p$poste)],
               c(rep("produits", 7L), rep("travaux_entretien", 5L),
                 rep("travaux_neufs", 3L), rep("autres_frais", 4L)))
})

test_that("les quatre postes dedies existent, en depense, sans doublon", {
  skip_sans_postes_dedies()
  p <- SOMMIER_POSTES_COMPTABLES
  expect_false(anyDuplicated(p$poste) > 0L)
  expect_true(all(p$sens[match(POSTES_DEDIES, p$poste)] == "depense"))
  expect_true(all(nzchar(p$libelle[match(POSTES_DEDIES, p$poste)])))
  # Les rubriques restent les quatre blocs de l'imprime A50G.
  expect_setequal(unique(p$rubrique),
                  c("produits", "travaux_entretien", "travaux_neufs",
                    "autres_frais"))
})

test_that("un poste dedie s'ecrit comme les autres, sens deduit", {
  skip_sans_postes_dedies()
  for (poste in POSTES_DEDIES) {
    e <- registre7_ecriture(poste, 2026, 1200)
    expect_equal(e$poste, poste)
    expect_equal(e$sens, "depense")
    expect_equal(e$montant_eur, 1200)
  }
  expect_error(registre7_ecriture("assurances", 2026, -1), "montant_eur")
})

test_that("une ecriture sans essence garde exactement le payload d'avant", {
  # Les entrees passees ne sont pas reecrites : sans nouveau champ, le payload
  # (donc l'empreinte) est celui d'aujourd'hui, cle pour cle.
  e <- registre7_ecriture("bois_sur_pied", 2026, 18400, quantite = 320,
                          unite = "m3", reference = "TR-2026-014")
  expect_setequal(
    names(e),
    c("poste", "sens", "rubrique", "exercice", "montant_eur", "quantite",
      "unite", "reference")
  )
  expect_false("essence" %in% names(e))
})

test_that("une vente porte son essence avec son volume", {
  skip_sans_essence()
  e <- registre7_ecriture("bois_sur_pied", 2026, 18400, quantite = 320,
                          unite = "m3", essence = "QUPE")
  expect_equal(e$essence, "QUPE")
  expect_equal(e$quantite, 320)
  expect_equal(e$unite, "m3")
  # Facultative : elle n'est pas exigee (l'historique n'en a pas).
  expect_silent(registre7_ecriture("bois_sur_pied", 2026, 18400, quantite = 320,
                                   unite = "m3"))
})

test_that("l'essence passe jusqu'a l'entree chainee et entre dans l'empreinte", {
  skip_sans_essence()
  mk <- function(essence) {
    sommier_entree(
      FORET_TEST, 7L, "2026-03-12", "agent-01",
      registre7_ecriture("bois_sur_pied", 2026, 18400, quantite = 320,
                         unite = "m3", essence = essence),
      date_saisie = "2026-08-18T10:00:00Z",
      id = "aaaaaaaa-bbbb-4ccc-8ddd-000000000001"
    )
  }
  a <- sommier_chainer(list(mk("QUPE")))
  b <- sommier_chainer(list(mk("FASY")))
  expect_false(identical(a[[1]]$hash, b[[1]]$hash))
})

test_that("une essence vide ou de type faux est refusee", {
  skip_sans_essence()
  expect_error(registre7_ecriture("bois_sur_pied", 2026, 1, essence = 12),
               "essence")
  expect_error(registre7_ecriture("bois_sur_pied", 2026, 1, essence = ""),
               "essence")
})
