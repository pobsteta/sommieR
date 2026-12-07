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
POSTES_DEDIES <- c("assurances", "desserte_equipements", "foncier")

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

test_that("les trois postes dedies existent, en depense, sans doublon", {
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

test_that("l'essence est un texte libre, comme aux registres 5, 6 et 9", {
  # Decision de l'orchestrateur (mission 180) : le registre garde le libelle du
  # producteur ; l'export le traduit par correspondance_essences.csv (contrat).
  skip_sans_essence()
  # Mission 194 : un code ou un libelle exactement connu du referentiel est
  # enregistre avec son code ; tout le reste reste du texte libre.
  attendu <- c(QUPE = "QUPE", "Chene sessile" = "QUPE", chene = "chene",
               "Hetre / charme" = "Hetre / charme")
  for (libre in names(attendu)) {
    expect_equal(
      registre7_ecriture("bois_sur_pied", 2026, 1, quantite = 1, unite = "m3",
                         essence = libre)$essence,
      unname(attendu[[libre]]))
  }
})

test_that("un lot de vente est un lot du registre 5, lie a la vente par son id", {
  # Decision de Pascal (mission 180) : les lots ne vivent pas dans l'ecriture de
  # la vente (registre 7) mais au registre 5, une entree par lot.
  vente <- "aaaaaaaa-bbbb-4ccc-8ddd-000000000001"
  lot <- function(...) {
    registre5_coupe("coupe_realisee", 2026, "vente sur pied", essence = "QUPE",
                    volume_m3 = 10, vente_id = vente, ...)
  }
  expect_silent(lot())
  expect_equal(lot()$vente_id, vente)
  expect_equal(lot(classe_diametre_cm = 40,
                   date_exploitation = "2026-05-20")$date_exploitation,
               "2026-05-20")
  expect_error(registre5_coupe("coupe_realisee", 2026, "v", volume_m3 = 0,
                               essence = "QUPE", vente_id = vente), "volume_m3")
  expect_error(registre5_coupe("coupe_realisee", 2026, "v", volume_m3 = 10,
                               vente_id = vente), "essence")
  expect_error(registre5_coupe("coupe_realisee", 2026, "v", volume_m3 = NA_real_,
                               essence = "QUPE", vente_id = vente), "volume_m3")
  expect_error(registre5_coupe("coupe_realisee", 2026, "v", volume_m3 = NULL,
                               essence = "QUPE", vente_id = vente), "volume_m3")
  expect_error(lot(date_exploitation = "12/05/2026"), "date_exploitation")
  expect_error(registre5_coupe("martelage", 2026, "v", volume_m3 = 10,
                               essence = "QUPE", vente_id = vente),
               "coupe_realisee")
  expect_error(registre5_coupe("coupe_realisee", 2026, "v", volume_m3 = 10,
                               date_exploitation = "2026-05-20"), "vente_id")
  expect_error(registre5_coupe("coupe_realisee", 2026, "v", volume_m3 = 10,
                               essence = "QUPE", vente_id = "pas-un-uuid"),
               "vente_id")
})

test_that("un lot ne change pas le payload d'une coupe sans lot", {
  e <- registre5_coupe("martelage", 2026, "amelioration", volume_m3 = 100)
  expect_false(any(c("vente_id", "classe_diametre_cm", "date_exploitation")
                   %in% names(e)))
})

test_that("une vente du registre 7 se rattache a une unite de gestion, facultativement", {
  e <- registre7_ecriture("bois_sur_pied", 2026, 100, quantite = 3, unite = "m3")
  avec <- sommier_entree(FORET_TEST, 7L, "2026-03-01", "a1", e, ug_uuid = UG_TEST,
                         date_saisie = "2026-08-18T10:00:00Z")
  sans <- sommier_entree(FORET_TEST, 7L, "2026-03-01", "a1", e,
                         date_saisie = "2026-08-18T10:00:00Z")
  expect_equal(avec$ug_uuid, UG_TEST)
  expect_null(sans$ug_uuid)
  expect_true(sommier_verifier_chaine(sommier_chainer(list(avec, sans)))$valide)
})

test_that("la version de schema du registre 7 est bien formee et ne recule pas", {
  v <- SOMMIER_SCHEMA_VERSIONS[["7"]]
  expect_match(v, "^r7-\\d+\\.\\d+\\.\\d+$")
  # r7-1.1.0 est la version des entrees deja ecrites : ajouter `essence` la
  # fait monter (mineure, 1.2.0), jamais reculer.
  expect_gte(numeric_version(sub("^r7-", "", v)), numeric_version("1.2.0"))
  expect_gte(numeric_version(sub("^r5-", "", SOMMIER_SCHEMA_VERSIONS[["5"]])),
             numeric_version("1.4.0"))
})

test_that("une chaine deja ecrite (r7-1.1.0, sans essence) se verifie encore", {
  # Ajout seul : les entrees passees gardent leur schema_version et leur
  # hachage ; la chaine se verifie meme melangee a des entrees plus recentes.
  ancienne <- entree_test(1L, registre = 7L,
                          payload = registre7_ecriture("bois_sur_pied", 2026, 100,
                                                       quantite = 3, unite = "m3"))
  ancienne$schema_version <- "r7-1.1.0"
  recente <- entree_test(2L, registre = 7L,
                         payload = registre7_ecriture("reboisement", 2026, 5))
  chaine <- sommier_chainer(list(ancienne, recente))
  expect_true(sommier_verifier_chaine(chaine)$valide)
  expect_equal(chaine[[1]]$schema_version, "r7-1.1.0")
  # Toucher au payload d'une entree passee casse la chaine : pas de reecriture.
  falsifiee <- chaine
  falsifiee[[1]]$payload$montant_eur <- 999
  expect_false(sommier_verifier_chaine(falsifiee)$valide)
})

test_that("une essence vide ou de type faux est refusee", {
  skip_sans_essence()
  expect_error(registre7_ecriture("bois_sur_pied", 2026, 1, essence = 12),
               "essence")
  expect_error(registre7_ecriture("bois_sur_pied", 2026, 1, essence = ""),
               "essence")
})
