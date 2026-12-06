# Regime de TVA declare par foret (mission 181) : ht, ttc, inconnu par defaut.

test_that("SOMMIER_REGIMES_TVA liste les trois valeurs du contrat", {
  expect_setequal(SOMMIER_REGIMES_TVA, c("ht", "ttc", "inconnu"))
})

test_that("une foret sans declaration est inconnue, et le schema rejoue la garde", {
  con <- sauter_sans_base()
  withr::defer(DBI::dbDisconnect(con))
  sommier_init_schema(con)
  f <- foret_creer(con, "Foret sans declaration", "privee")
  expect_equal(foret_regime_tva(con, f), "inconnu")
  # Rejouer le schema (idempotent) ne change pas une declaration.
  foret_regime_tva_definir(con, f, "ttc")
  sommier_init_schema(con)
  expect_equal(foret_regime_tva(con, f), "ttc")
})

test_that("foret_creer declare ht, ttc ou inconnu", {
  con <- sauter_sans_base()
  withr::defer(DBI::dbDisconnect(con))
  sommier_init_schema(con)
  for (v in c("ht", "ttc", "inconnu")) {
    f <- foret_creer(con, paste("Foret", v), "communal", regime_tva = v)
    expect_equal(foret_regime_tva(con, f), v)
  }
})

test_that("une valeur hors liste est refusee, casse comprise, rien n'est ecrit", {
  con <- sauter_sans_base()
  withr::defer(DBI::dbDisconnect(con))
  sommier_init_schema(con)
  avant <- DBI::dbGetQuery(con, "SELECT count(*) AS n FROM foret")$n
  for (mauvais in c("HT", "TTC", "exonere", "")) {
    expect_error(foret_creer(con, "Foret refusee", "privee", regime_tva = mauvais),
                 "regime_tva", info = mauvais)
  }
  expect_equal(DBI::dbGetQuery(con, "SELECT count(*) AS n FROM foret")$n, avant)
})

test_that("la base refuse elle-meme une valeur hors liste", {
  con <- sauter_sans_base()
  # Le resultat de l'UPDATE refuse reste ouvert : le pilote le dit a la fermeture.
  withr::defer(suppressWarnings(DBI::dbDisconnect(con)))
  sommier_init_schema(con)
  f <- foret_creer(con, "Foret contrainte", "privee")
  expect_error(DBI::dbExecute(con, "UPDATE foret SET regime_tva = 'HT' WHERE id = $1",
                              params = list(f)))
})

test_that("foret_regime_tva_definir corrige la declaration et valide", {
  con <- sauter_sans_base()
  withr::defer(DBI::dbDisconnect(con))
  sommier_init_schema(con)
  f <- foret_creer(con, "Foret a declarer", "privee")
  expect_equal(foret_regime_tva_definir(con, f, "ht"), "ht")
  expect_equal(foret_regime_tva(con, f), "ht")
  expect_error(foret_regime_tva_definir(con, f, "HT"), "regime_tva")
  expect_equal(foret_regime_tva(con, f), "ht")
  inconnue <- "99999999-9999-4999-8999-999999999999"
  expect_error(foret_regime_tva_definir(con, inconnue, "ht"), "inconnue")
  expect_error(foret_regime_tva(con, inconnue), "inconnue")
  expect_error(foret_regime_tva(con, "pas-un-uuid"), "foret_id")
})

test_that("declarer le regime ne touche pas le registre : les hachages restent", {
  con <- sauter_sans_base()
  withr::defer(DBI::dbDisconnect(con))
  sommier_init_schema(con)
  f <- foret_creer(con, "Foret chainee", "privee")
  sommier_ajouter(con, sommier_entree(
    foret_id = f, registre = 7L, date_evenement = "2026-03-01",
    auteur = "agent-01", payload = registre7_ecriture("impots_fonciers", 2026, 100)))
  lire <- function() DBI::dbGetQuery(
    con, "SELECT hash FROM entree_sommier WHERE foret_id = $1", params = list(f))$hash
  avant <- lire()
  foret_regime_tva_definir(con, f, "ht")
  expect_identical(lire(), avant)
})
