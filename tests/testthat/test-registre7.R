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

lot_de_vente <- function(foret, vente, id = uuid_v4(), date = NULL, ...) {
  sommier_entree(
    foret_id = foret, registre = 5L, date_evenement = "2026-03-12",
    auteur = "agent-01", id = id,
    payload = registre5_coupe("coupe_realisee", 2026, "vente sur pied",
                              volume_m3 = 120, essence = "Chene",
                              vente_id = vente, date_exploitation = date),
    ...)
}

test_that("un lot renvoie a une vente du registre 7 de la meme foret", {
  con <- sauter_sans_base()
  withr::defer(DBI::dbDisconnect(con))
  sommier_init_schema(con)
  foret <- foret_creer(con, "Foret des lots", "communal", surface_ha = 80)
  autre <- foret_creer(con, "Autre foret", "communal", surface_ha = 10)
  vente_id <- uuid_v4()
  lot1 <- uuid_v4()
  vente <- sommier_entree(
    foret_id = foret, registre = 7L, date_evenement = "2026-03-12",
    auteur = "agent-01", id = vente_id,
    payload = registre7_ecriture("bois_sur_pied", 2026, 18400, quantite = 120,
                                 unite = "m3", essence = "Chene"))

  # Vente absente : refus, rien n'est ecrit.
  expect_error(sommier_ajouter(con, lot_de_vente(foret, vente_id)), "vente_id")
  expect_equal(nrow(sommier_lire(con, foret)), 0L)

  # Vente et lot dans le meme lot d'entrees : accepte (la vente d'abord).
  sommier_ajouter(con, list(vente, lot_de_vente(foret, vente_id, id = lot1)))
  expect_equal(nrow(sommier_lire(con, foret)), 2L)

  # Lot ajoute plus tard, vente deja inscrite : accepte ; le lot d'une autre
  # foret, ou qui vise une entree d'un autre registre : refuse.
  sommier_ajouter(con, lot_de_vente(foret, vente_id))
  expect_error(sommier_ajouter(con, lot_de_vente(autre, vente_id)), "vente_id")
  expect_error(sommier_ajouter(con, lot_de_vente(foret, lot1)), "vente_id")

  # La date d'exploitation s'inscrit plus tard par une correction du lot, qui
  # garde le meme vente_id : la chaine reste valide, rien n'est reecrit.
  correction <- lot_de_vente(foret, vente_id, date = "2026-05-20",
                             corrige_id = lot1)
  sommier_ajouter(con, correction)
  lus <- sommier_lire(con, foret)
  c1 <- lus[lus$corrige_id %in% lot1, ]
  expect_equal(nrow(c1), 1L)
  expect_equal(jsonlite::fromJSON(c1$payload)$vente_id, vente_id)
  expect_equal(jsonlite::fromJSON(c1$payload)$date_exploitation, "2026-05-20")
  expect_true(sommier_verifier(con, foret)$valide)
})

test_that("un lot vers une depense est refuse, en base comme dans le meme lot d'entrees", {
  con <- sauter_sans_base()
  withr::defer(DBI::dbDisconnect(con))
  sommier_init_schema(con)
  foret <- foret_creer(con, "Foret des depenses", "communal", surface_ha = 80)
  depense_id <- uuid_v4()
  depense <- sommier_entree(
    foret_id = foret, registre = 7L, date_evenement = "2026-03-12",
    auteur = "agent-01", id = depense_id,
    payload = registre7_ecriture("honoraires", 2026, 500))
  # Chemin 1 : meme lot d'entrees.
  expect_error(sommier_ajouter(con, list(depense, lot_de_vente(foret, depense_id))),
               "honoraires")
  expect_equal(nrow(sommier_lire(con, foret)), 0L)
  # Chemin 2 : la depense est deja en base.
  sommier_ajouter(con, depense)
  expect_error(sommier_ajouter(con, lot_de_vente(foret, depense_id)), "honoraires")
  expect_equal(nrow(sommier_lire(con, foret)), 1L)
  # Les trois sorties de bois acceptent un lot.
  for (poste in c("bois_sur_pied", "bois_faconnes", "bois_delivres")) {
    v <- uuid_v4()
    sommier_ajouter(con, sommier_entree(
      foret_id = foret, registre = 7L, date_evenement = "2026-03-12",
      auteur = "agent-01", id = v,
      payload = registre7_ecriture(poste, 2026, 100, quantite = 120, unite = "m3")))
    expect_silent(sommier_ajouter(con, lot_de_vente(foret, v)))
  }
})

test_that("un ug_uuid inconnu est refuse au registre 7", {
  con <- sauter_sans_base()
  withr::defer(DBI::dbDisconnect(con))
  sommier_init_schema(con)
  foret <- foret_creer(con, "Foret ug inconnue", "communal", surface_ha = 80)
  e <- sommier_entree(
    foret_id = foret, registre = 7L, date_evenement = "2026-03-12",
    auteur = "agent-01", ug_uuid = uuid_v4(),
    payload = registre7_ecriture("bois_sur_pied", 2026, 100))
  expect_error(sommier_ajouter(con, e), "n.appartient pas a la foret")
  expect_equal(nrow(sommier_lire(con, foret)), 0L)
})

test_that("v_coupe expose le lot ; un lot n'entre pas dans le realise de la balance", {
  con <- sauter_sans_base()
  withr::defer(DBI::dbDisconnect(con))
  sommier_init_schema(con)
  foret <- foret_creer(con, "Foret balance", "domanial")
  v <- uuid_v4()
  sommier_ajouter(con, sommier_entree(
    foret_id = foret, registre = 7L, date_evenement = "2024-03-12",
    auteur = "agent-01", id = v,
    payload = registre7_ecriture("bois_sur_pied", 2024, 100, quantite = 120,
                                 unite = "m3")))
  ecrire <- function(vente_id = NULL, date = NULL) {
    sommier_ajouter(con, sommier_entree(
      foret_id = foret, registre = 5L, date_evenement = "2024-03-12",
      auteur = "agent-01",
      payload = registre5_coupe("coupe_realisee", 2024, "vente", volume_m3 = 120,
                                essence = if (!is.null(vente_id)) "Chene",
                                vente_id = vente_id, date_exploitation = date)))
  }
  ecrire()                                  # releve du realise, sans vente_id
  ecrire(v, "2024-05-20")                   # lot de la vente
  coupes <- DBI::dbGetQuery(
    con, "SELECT vente_id::text AS vente_id, date_exploitation::text AS d
            FROM v_coupe WHERE foret_id = $1 ORDER BY seq",
    params = list(foret))
  expect_equal(coupes$vente_id, c(NA, v))
  expect_equal(coupes$d, c(NA, "2024-05-20"))
  amenager(con, foret, 2024, 2024, 100)
  bal <- sommier_balance_possibilite(con, foret)
  expect_equal(bal$volume_realise_m3[bal$exercice == 2024], 120)  # pas 240
})

test_that("des entrees r7-1.1.0 et r5-1.3.0 gardent leur empreinte", {
  # Empreintes figees : ajouter des champs facultatifs ne change aucun hachage
  # passe, et la chaine se verifie a l'identique.
  f <- "11111111-1111-4111-8111-111111111111"
  mk <- function(registre, payload, version, id) {
    e <- sommier_entree(f, registre, "2026-03-01", "agent-01", payload,
                        date_saisie = "2026-08-18T10:00:00Z", id = id)
    e$schema_version <- version
    sommier_chainer(list(e))
  }
  hex <- function(chaine) paste(as.character(chaine[[1]]$hash), collapse = "")
  r7 <- mk(7L, registre7_ecriture("bois_sur_pied", 2026, 18400, quantite = 320,
                                  unite = "m3", reference = "TR-2026-014"),
           "r7-1.1.0", "22222222-2222-4222-8222-222222222222")
  r5 <- mk(5L, registre5_coupe("martelage", 2026, "amelioration", 100),
           "r5-1.3.0", "33333333-3333-4333-8333-333333333333")
  expect_equal(hex(r7), "067b8cb36383efe78fdf4aa785d608a3e61a5dbe5a796b91c0712409ec76d192")
  expect_equal(hex(r5), "9092a9e6ad9011d2f75ac2c8005b17eb086e39c675dceb4c2c171f4dfd52b2d8")
  expect_true(sommier_verifier_chaine(r7)$valide)
  expect_true(sommier_verifier_chaine(r5)$valide)
})
