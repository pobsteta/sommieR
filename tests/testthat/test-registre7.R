test_that("la nomenclature couvre les quatre blocs de l'imprime A50G", {
  expect_setequal(
    unique(SOMMIER_POSTES_COMPTABLES$rubrique),
    c("produits", "travaux_entretien", "travaux_neufs", "autres_frais")
  )
  expect_setequal(unique(SOMMIER_POSTES_COMPTABLES$sens), c("recette", "depense"))
  # Un poste ne peut appartenir qu'a un sens : la rubrique `produits` est la
  # seule recette, tout le reste est depense.
  recettes <- SOMMIER_POSTES_COMPTABLES$rubrique[SOMMIER_POSTES_COMPTABLES$sens == "recette"]
  expect_true(all(recettes == "produits"))
  expect_false(anyDuplicated(SOMMIER_POSTES_COMPTABLES$poste) > 0L)
})

test_that("le sens et la rubrique sont deduits du poste", {
  # Ils ne se saisissent pas : ils ne peuvent donc pas contredire le poste.
  recette <- registre7_ecriture("bois_sur_pied", 2026, 18400)
  expect_equal(recette$sens, "recette")
  expect_equal(recette$rubrique, "produits")

  depense <- registre7_ecriture("reboisement", 2026, 4800)
  expect_equal(depense$sens, "depense")
  expect_equal(depense$rubrique, "travaux_neufs")
})

test_that("le montant est toujours positif", {
  # Porter le sens dans le signe est la source classique de doubles negations.
  expect_error(registre7_ecriture("reboisement", 2026, -4800), "montant_eur")
  expect_silent(registre7_ecriture("reboisement", 2026, 0))
})

test_that("les postes et dispositifs hors nomenclature sont refuses", {
  expect_error(registre7_ecriture("caisse_noire", 2026, 1), "poste")
  expect_error(
    registre7_ecriture("bois_sur_pied", 2026, 1, dispositif_fiscal = "niche"),
    "dispositif_fiscal"
  )
  expect_silent(
    registre7_ecriture("reboisement", 2026, 1, dispositif_fiscal = "defi_travaux")
  )
})

test_that("une quantite sans unite est refusee", {
  expect_error(registre7_ecriture("bois_sur_pied", 2026, 1, quantite = 10),
               "unite")
})

test_that("le registre 7 s'ancre a la foret, ou a une unite de gestion (mixte)", {
  # Mission 180 : `ug_uuid` facultatif pour les nouvelles ecritures ; sans lui,
  # l'echelle reste celle de la foret, comme pour les ecritures passees.
  expect_equal(echelle_registre(7L), "mixte")
  e <- registre7_ecriture("bois_sur_pied", 2026, 100)
  expect_null(sommier_entree(FORET_TEST, 7L, "2026-03-01", "a1", e)$ug_uuid)
  expect_equal(
    sommier_entree(FORET_TEST, 7L, "2026-03-01", "a1", e, ug_uuid = UG_TEST)$ug_uuid,
    UG_TEST)
})

test_that("un payload de registre 7 se revalide depuis un export", {
  # `sens` et `rubrique` sont dans le payload stocke mais ne sont pas des
  # arguments du constructeur : la relecture doit les ecarter puis les
  # recalculer, sans echouer ni les perdre.
  p <- registre7_ecriture("chasse_peche", 2026, 3200, reference = "TR-14")
  expect_equal(valider_payload(7L, p), p)
})

test_that("une entree de registre 7 se chaine et se verifie", {
  e <- sommier_entree(FORET_TEST, 7L, "2026-03-01", "a1",
                      registre7_ecriture("bois_sur_pied", 2026, 18400),
                      date_saisie = "2026-08-18T10:00:00Z")
  expect_equal(e$schema_version, "r7-1.2.0")
  expect_true(sommier_verifier_chaine(sommier_chainer(list(e)))$valide)
})

test_that("les postes dedies sont aux rubriques prevues (mission 179)", {
  p <- SOMMIER_POSTES_COMPTABLES
  rub <- setNames(p$rubrique, p$poste)
  expect_equal(unname(rub[c("assurances", "desserte_equipements", "foncier")]),
               c("autres_frais", "travaux_neufs", "autres_frais"))
  # Un seul poste de reboisement : pas de doublon investissement.
  expect_false("reboisement_investissement" %in% p$poste)
  expect_equal(nrow(p), 22L)
  expect_equal(registre7_ecriture("foncier", 2026, 5000)$rubrique,
               "autres_frais")
})

# --- Lots d'une vente (mission 180) : le lien se verifie a l'ecriture --------

test_that("un lot renvoie a une vente du registre 7 de la meme foret", {
  con <- sauter_sans_base()
  withr::defer(DBI::dbDisconnect(con))
  sommier_init_schema(con)
  foret <- foret_creer(con, "Foret des lots", "communal", surface_ha = 80)
  autre <- foret_creer(con, "Autre foret", "communal", surface_ha = 10)
  # Identifiants propres a cette execution : la base de test persiste.
  uid <- function() {
    set.seed(NULL)   # testthat fixe la graine : sans cela, memes ids a chaque run
    h <- paste(sample(c(0:9, letters[1:6]), 30, replace = TRUE), collapse = "")
    sprintf("%s-%s-4%s-8%s-%s", substr(h, 1, 8), substr(h, 9, 12),
            substr(h, 13, 15), substr(h, 16, 18), substr(h, 19, 30))
  }
  vente_id <- uid()
  lots <- vapply(1:5, function(i) uid(), character(1))
  lot_de <- function(vente, foret_lot = foret, i = 1L, date = NULL) {
    sommier_entree(
      foret_id = foret_lot, registre = 5L, date_evenement = "2026-03-12",
      auteur = "agent-01", id = lots[[i]],
      payload = registre5_coupe("coupe_realisee", 2026, "vente sur pied",
                                volume_m3 = 120, essence = "Chene",
                                vente_id = vente, date_exploitation = date))
  }
  vente <- sommier_entree(
    foret_id = foret, registre = 7L, date_evenement = "2026-03-12",
    auteur = "agent-01", id = vente_id,
    payload = registre7_ecriture("bois_sur_pied", 2026, 18400, quantite = 120,
                                 unite = "m3", essence = "Chene"))

  # Vente absente : refus, rien n'est ecrit.
  expect_error(sommier_ajouter(con, lot_de(vente_id)), "vente_id")
  expect_equal(nrow(sommier_lire(con, foret)), 0L)

  # Vente et lot dans le meme lot d'entrees : accepte (la vente d'abord).
  sommier_ajouter(con, list(vente, lot_de(vente_id)))
  expect_equal(nrow(sommier_lire(con, foret)), 2L)

  # Lot ajoute plus tard, vente deja inscrite : accepte ; le lot d'une autre
  # foret, ou qui vise une entree d'un autre registre : refuse.
  sommier_ajouter(con, lot_de(vente_id, i = 2L))
  expect_error(sommier_ajouter(con, lot_de(vente_id, autre, i = 3L)), "vente_id")
  lot_id <- lots[[1L]]
  expect_error(sommier_ajouter(con, lot_de(lot_id, i = 4L)), "vente_id")

  # La date d'exploitation s'inscrit plus tard par une correction du lot : la
  # chaine reste valide, l'entree passee n'est pas reecrite.
  correction <- lot_de(vente_id, i = 5L, date = "2026-05-20")
  correction$corrige_id <- lot_id
  sommier_ajouter(con, correction)
  expect_true(sommier_verifier(con, foret)$valide)
})
