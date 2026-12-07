# Mission 194 : trous d'integrite fermes a l'ecriture (unite de gestion d'une
# autre foret, vente corrigee, double correction). Base de test seulement.

# La base de test persiste d'une execution a l'autre : les identifiants des
# entrees portent un prefixe propre a chaque execution.
RUN194 <- substr(uuid_v4(), 1L, 4L)
id194 <- function(lettre, n) {
  paste0(RUN194, substr(lettre, 1L, 4L), "-0000-4000-8000-", n)
}

ecrire_7 <- function(foret, poste, id, corrige_id = NULL, ...) {
  sommier_entree(
    foret_id = foret, registre = 7L, date_evenement = "2026-03-01",
    auteur = "agent-01", id = id, corrige_id = corrige_id,
    payload = registre7_ecriture(poste, 2026, 100, ...))
}

ecrire_lot <- function(foret, vente, id) {
  sommier_entree(
    foret_id = foret, registre = 5L, date_evenement = "2026-04-01",
    auteur = "agent-01", id = id,
    payload = registre5_coupe("coupe_realisee", 2026, "x", 10,
                              essence = "HET", vente_id = vente))
}

payloads_mixtes <- function() {
  list(
    "2" = registre2_foncier("bornage", "Bornage de la limite nord"),
    "3" = registre3_droit("concession", "Pylone", date_debut = "2020-01-01"),
    "5" = registre5_coupe("martelage", 2026, "amelioration", 10),
    "6" = registre6_travaux(2026, "degagement"),
    "7" = registre7_ecriture("bois_sur_pied", 2026, 100),
    "8" = registre8_phenomene("tempete", "Chablis de decembre"),
    "9" = registre9_vestige("Muret", "muret", "Muret de pierres seches")
  )
}

nouvelle_base <- function(env = parent.frame()) {
  con <- sauter_sans_base()
  withr::defer(DBI::dbDisconnect(con), envir = env)
  sommier_init_schema(con)
  con
}

test_that("une unite de gestion d'une autre foret est refusee, registre par registre", {
  con <- nouvelle_base()
  foret <- foret_creer(con, "Foret 194 A", "privee", surface_ha = 10)
  autre <- foret_creer(con, "Foret 194 B", "privee", surface_ha = 10)
  ug_autre <- ug_creer(con, autre, "1", "2020-01-01")
  ug_propre <- ug_creer(con, foret, "1", "2020-01-01")
  for (r in names(payloads_mixtes())) {
    p <- payloads_mixtes()[[r]]
    ecrire <- function(ug) sommier_ajouter(con, sommier_entree(
      foret_id = foret, registre = as.integer(r), date_evenement = "2026-03-01",
      auteur = "agent-01", payload = p, ug_uuid = ug))
    expect_error(ecrire(ug_autre),
                 "n'appartient pas a la foret", info = paste("registre", r))
    expect_error(ecrire(ug_propre), NA, info = paste("registre", r))
  }
  expect_error(sommier_ajouter(con, sommier_entree(
    foret_id = foret, registre = 6L, date_evenement = "2026-03-01",
    auteur = "agent-01", payload = registre6_travaux(2026, "degagement"),
    ug_uuid = "99999999-9999-4999-8999-999999999999")),
    "n'appartient pas a la foret")
  expect_true(sommier_verifier(con, foret)$valide)
})

test_that("un lot lit la version courante de la vente, pas l'entree d'origine", {
  con <- nouvelle_base()
  foret <- foret_creer(con, "Foret 194 ventes", "privee", surface_ha = 10)
  v1 <- id194("bbbbbbbb", "000000000001")
  v2 <- id194("bbbbbbbb", "000000000002")
  sommier_ajouter(con, ecrire_7(foret, "bois_sur_pied", v1))
  # La vente devient une depense par correction : plus de lot possible.
  sommier_ajouter(con, ecrire_7(foret, "assurances", v2, corrige_id = v1))
  expect_error(
    sommier_ajouter(con, ecrire_lot(foret, v1,
                                    id194("cccccccc", "000000000001"))),
    "vise le poste `assurances`.*version courante")
  # Corrigee de depense en recette : le lot redevient possible.
  v3 <- id194("bbbbbbbb", "000000000003")
  sommier_ajouter(con, ecrire_7(foret, "bois_faconnes", v3, corrige_id = v2))
  expect_error(
    sommier_ajouter(con, ecrire_lot(foret, v1,
                                    id194("cccccccc", "000000000002"))),
    NA)
  # Une entree du registre 5 n'est pas une vente.
  expect_error(
    sommier_ajouter(con, ecrire_lot(foret, id194("cccccccc", "000000000002"),
                                    id194("cccccccc", "000000000003"))),
    "ne designe aucune entree du registre 7")
})

test_that("un poste absent donne un message clair", {
  # Sans base : la vente et son lot sont dans le meme lot d'ecriture, la base
  # n'est interrogee que pour chercher une correction, qui n'existe pas.
  testthat::local_mocked_bindings(
    dbGetQuery = function(...) data.frame(id = character()), .package = "DBI")
  con <- NULL
  foret <- "00000000-0000-4000-8000-000000000194"
  sans_poste <- list(id = id194("dddddddd", "000000000001"),
                     registre = 7L, corrige_id = NULL, payload = list())
  lot <- list(id = id194("dddddddd", "000000000002"), registre = 5L,
              corrige_id = NULL,
              payload = list(vente_id = sans_poste$id))
  expect_error(verifier_ventes_des_lots(con, foret, list(sans_poste, lot)),
               "n'a pas de poste")
})

test_that("une entree ne se corrige qu'une fois, a l'ecriture", {
  con <- nouvelle_base()
  foret <- foret_creer(con, "Foret 194 double", "privee", surface_ha = 10)
  v1 <- id194("eeeeeeee", "000000000001")
  v2 <- id194("eeeeeeee", "000000000002")
  sommier_ajouter(con, ecrire_7(foret, "bois_sur_pied", v1))
  sommier_ajouter(con, ecrire_7(foret, "bois_faconnes", v2, corrige_id = v1))
  expect_error(
    sommier_ajouter(con, ecrire_7(foret, "bois_delivres",
                                  id194("eeeeeeee", "000000000003"),
                                  corrige_id = v1)),
    paste0("est deja corrigee par ", v2))
  # Deux corrections de la meme entree dans le meme lot d'ecriture.
  v4 <- id194("eeeeeeee", "000000000004")
  sommier_ajouter(con, ecrire_7(foret, "bois_sur_pied", v4))
  expect_error(
    sommier_ajouter(con, list(
      ecrire_7(foret, "bois_faconnes", id194("eeeeeeee", "000000000005"),
               corrige_id = v4),
      ecrire_7(foret, "bois_delivres", id194("eeeeeeee", "000000000006"),
               corrige_id = v4))),
    "est deja corrigee")
  # On corrige la derniere version : accepte.
  expect_error(
    sommier_ajouter(con, ecrire_7(foret, "bois_delivres",
                                  id194("eeeeeeee", "000000000007"),
                                  corrige_id = v2)),
    NA)
  expect_true(sommier_verifier(con, foret)$valide)
})
