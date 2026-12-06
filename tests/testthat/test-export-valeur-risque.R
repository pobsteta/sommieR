# Export du paquet de flux de sommieR (lot 1 « Valeur & risque », mission 178).
# Contrat : specs/076-valeur-et-risque/contrat-flux.md de nemeton, version 1.0
# (revision 4, origin/main au 2026-12-06). Ecrit AVANT le code (missions
# 179-182) ; tout se saute proprement tant que l'export n'existe pas.
#
# NOM A CONFIRMER (choix prudent de la mission 178, reversible) : le contrat ne
# nomme pas la fonction d'export ; ces tests supposent, par analogie avec
# `sommier_exporter_manifeste()` :
#
#   sommier_exporter_flux(con, foret_id, chemin)
#
# qui ecrit le paquet dans le repertoire `chemin`. Renommer = changer la
# constante FONCTION_EXPORT ci-dessous, rien d'autre.
#
# Ce que ces tests ne couvrent pas, faute de source a ce jour : `prelevements.csv`
# (mission 12 : la saisie des lots n'existe pas dans sommieR), et la facon de
# declarer le regime de TVA d'une foret (mission 13) : seul le defaut `inconnu`
# est verrouille.

FONCTION_EXPORT <- "sommier_exporter_flux"

skip_sans_export <- function() {
  skip_if_not(exists(FONCTION_EXPORT, mode = "function"),
              paste(FONCTION_EXPORT, "n'existe pas encore (missions 179-182)"))
}

exporter_flux <- function(...) get(FONCTION_EXPORT, mode = "function")(...)

lire_csv <- function(chemin) {
  utils::read.csv(chemin, colClasses = "character", na.strings = character(0),
                  fileEncoding = "UTF-8", check.names = FALSE)
}

# Foret fictive : une vente sur pied (volume), une depense forestiere,
# l'impot foncier, une correction, une entree d'un autre registre. Aucune UG :
# le registre 7 s'ancre a l'echelle de la foret (`sommier_entree()` refuse un
# `ug_uuid`), donc `ug_uuid` est vide partout aujourd'hui ; la correspondance
# UGF n'est exigee que si un flux en porte (contrat § 1).
foret_flux <- function(con, regime = "communal") {
  foret <- foret_creer(con, "Foret fictive du lot 1", regime, surface_ha = 120)
  mk <- function(payload, date, id, registre = 7L, corrige_id = NULL) {
    sommier_ajouter(con, sommier_entree(
      foret_id = foret, registre = registre, date_evenement = date,
      auteur = "agent-01", payload = payload,
      corrige_id = corrige_id, id = id
    ))
  }
  ids <- sprintf("aaaaaaaa-bbbb-4ccc-8ddd-%012d", 1:5)
  mk(registre7_ecriture("bois_sur_pied", 2026, 18000, quantite = 320,
                        unite = "m3", reference = "TR-2026-014"),
     "2026-03-12", ids[1])
  mk(registre7_ecriture("reboisement", 2026, 3200, reference = "F-118",
                        tiers = "Pepinieres Dupont SARL"),
     "2026-04-02", ids[2])
  mk(registre7_ecriture("impots_fonciers", 2026, 640), "2026-10-15", ids[3])
  # Correction de la vente : 18 400 au lieu de 18 000.
  mk(registre7_ecriture("bois_sur_pied", 2026, 18400, quantite = 320,
                        unite = "m3", reference = "TR-2026-014"),
     "2026-03-12", ids[4], corrige_id = ids[1])
  # Hors registre 7 : ne doit pas apparaitre dans flux.csv.
  mk(registre5_coupe("martelage", 2026, "amelioration", 100),
     "2026-02-01", ids[5], registre = 5L)
  list(foret = foret, ids = ids)
}

paquet_flux <- function(regime = "communal", env = parent.frame()) {
  con <- sauter_sans_base()
  withr::defer(DBI::dbDisconnect(con), envir = env)
  sommier_init_schema(con)
  f <- foret_flux(con, regime)
  dossier <- withr::local_tempdir(.local_envir = env)
  exporter_flux(con, f$foret, dossier)
  c(f, list(con = con, dossier = dossier,
            flux = lire_csv(file.path(dossier, "flux.csv")),
            dp = jsonlite::read_json(file.path(dossier, "datapackage.json"))))
}

test_that("le paquet contient le descripteur et flux, rien de reserve", {
  skip_sans_export()
  p <- paquet_flux()
  expect_true(file.exists(file.path(p$dossier, "datapackage.json")))
  expect_true(file.exists(file.path(p$dossier, "flux.csv")))
  # sinistres.csv est reserve au lot 3 : jamais ecrit.
  expect_false(file.exists(file.path(p$dossier, "sinistres.csv")))
})

test_that("le descripteur porte l'objet contrat 1.0", {
  skip_sans_export()
  p <- paquet_flux()
  ct <- p$dp$contrat
  expect_equal(ct$contrat_version, "1.0")
  expect_equal(ct$monnaie, "EUR")
  expect_equal(ct$foret_id, p$foret)
  expect_match(ct$producteur, "^sommieR ")
  expect_match(ct$exporte_le, "^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}")
  # Regime de TVA : `inconnu` par defaut (contrat § 2), jamais deduit.
  expect_equal(ct$regime_tva, "inconnu")
  # Communale -> publique.
  expect_equal(ct$statut_foret, "publique")
})

test_that("statut_foret : privee pour une foret privee, publique pour domaniale et communale", {
  skip_sans_export()
  expect_equal(paquet_flux("privee")$dp$contrat$statut_foret, "privee")
  expect_equal(paquet_flux("domanial")$dp$contrat$statut_foret, "publique")
})

test_that("chaque ressource declaree existe, sans chemin sortant du paquet", {
  skip_sans_export()
  p <- paquet_flux()
  chemins <- vapply(p$dp$resources, function(r) r$path, character(1))
  expect_true("flux.csv" %in% chemins)
  for (ch in chemins) {
    expect_false(grepl("^/|\\.\\.|://", ch))
    expect_true(file.exists(file.path(p$dossier, ch)), info = ch)
  }
  # Ressources reconnues par le descripteur seul (contrat § 7, regle 4).
  fichiers <- setdiff(list.files(p$dossier), "datapackage.json")
  expect_true(all(fichiers %in% chemins))
})

test_that("flux.csv a les colonnes du contrat, en snake_case sans accent", {
  skip_sans_export()
  p <- paquet_flux()
  obligatoires <- c("id_flux", "poste", "sens", "exercice", "date_evenement",
                    "montant_eur")
  expect_true(all(obligatoires %in% names(p$flux)))
  autorisees <- c("id_flux", "corrige_id", "reprise", "ndp", "poste", "sens",
                  "rubrique", "date_evenement", "exercice", "montant_eur",
                  "quantite", "unite", "essence", "ug_uuid", "reference",
                  "libelle", "dispositif_fiscal")
  expect_true(all(names(p$flux) %in% autorisees),
              info = paste(setdiff(names(p$flux), autorisees), collapse = ", "))
})

test_that("une ligne par entree du registre 7, et seulement du registre 7", {
  skip_sans_export()
  p <- paquet_flux()
  expect_equal(nrow(p$flux), 4L)
  expect_setequal(p$flux$id_flux, p$ids[1:4])
  expect_false(p$ids[5] %in% p$flux$id_flux)
})

test_that("id_flux est l'id de l'entree et reste stable d'un export a l'autre", {
  skip_sans_export()
  p <- paquet_flux()
  autre <- withr::local_tempdir()
  exporter_flux(p$con, p$foret, autre)
  expect_identical(lire_csv(file.path(autre, "flux.csv")), p$flux)
  expect_false(anyDuplicated(p$flux$id_flux) > 0L)
})

test_that("les montants sont positifs ou nuls, le sens vient du poste", {
  skip_sans_export()
  p <- paquet_flux()
  expect_true(all(as.numeric(p$flux$montant_eur) >= 0))
  sens_attendu <- SOMMIER_POSTES_COMPTABLES$sens[
    match(p$flux$poste, SOMMIER_POSTES_COMPTABLES$poste)]
  expect_equal(p$flux$sens, sens_attendu)
  expect_true(all(p$flux$sens %in% c("recette", "depense")))
})

test_that("les valeurs manquantes sont des champs vides, jamais NA ni null", {
  skip_sans_export()
  p <- paquet_flux()
  brut <- readLines(file.path(p$dossier, "flux.csv"), encoding = "UTF-8")
  expect_false(any(grepl("(^|,)(NA|null|NULL)(,|$)", brut)))
  impot <- p$flux[p$flux$poste == "impots_fonciers", ]
  expect_equal(impot$ug_uuid, "")   # echelle foret : ug_uuid vide
  expect_equal(impot$quantite, "")
  expect_equal(impot$unite, "")
})

test_that("CSV en UTF-8 sans BOM, separateur virgule, decimale point, dates ISO", {
  skip_sans_export()
  p <- paquet_flux()
  octets <- readBin(file.path(p$dossier, "flux.csv"), "raw", 3L)
  expect_false(identical(octets, as.raw(c(0xEF, 0xBB, 0xBF))))
  expect_match(readLines(file.path(p$dossier, "flux.csv"), 1L), "^id_flux,")
  expect_true(all(grepl("^\\d{4}-\\d{2}-\\d{2}$", p$flux$date_evenement)))
  vente <- p$flux[p$flux$id_flux == p$ids[4], ]
  expect_equal(as.numeric(vente$montant_eur), 18400)
  expect_equal(as.numeric(vente$quantite), 320)
  expect_equal(vente$unite, "m3")
})

test_that("date_evenement et exercice viennent de l'entree, exercice en entier", {
  skip_sans_export()
  p <- paquet_flux()
  v <- p$flux[p$flux$id_flux == p$ids[3], ]
  expect_equal(v$date_evenement, "2026-10-15")
  expect_equal(v$exercice, "2026")
})

test_that("les corrections sont exportees : corrige_id pointe l'entree remplacee", {
  skip_sans_export()
  p <- paquet_flux()
  # Les deux entrees sont dans le fichier : c'est le lecteur qui ecarte la
  # remplacee (contrat § 6). L'export ne reecrit rien.
  expect_true(p$ids[1] %in% p$flux$id_flux)
  expect_equal(p$flux$corrige_id[p$flux$id_flux == p$ids[4]], p$ids[1])
  expect_equal(p$flux$corrige_id[p$flux$id_flux == p$ids[1]], "")
})

test_that("reprise et ndp sont portes par ligne", {
  skip_sans_export()
  p <- paquet_flux()
  # Saisie au fil de l'eau : reprise false, ndp entier >= 0.
  expect_true(all(p$flux$reprise == "false"))
  expect_true(all(grepl("^\\d+$", p$flux$ndp)))
})

test_that("une entree de reprise est marquee reprise = true, avec son ndp", {
  skip_sans_export()
  con <- sauter_sans_base()
  withr::defer(DBI::dbDisconnect(con))
  sommier_init_schema(con)
  foret <- foret_creer(con, "Foret reprise", "privee", surface_ha = 50)
  sommier_ajouter(con, sommier_reprise(
    foret_id = foret, registre = 7L, date_evenement = "1998-05-10",
    auteur = "agent-01",
    payload = registre7_ecriture("bois_sur_pied", 1998, 9000, quantite = 150,
                                 unite = "m3"),
    source = reprise_source("registre_signe", "Sommier papier A50G, 1998")
  ))
  dossier <- withr::local_tempdir()
  exporter_flux(con, foret, dossier)
  flux <- lire_csv(file.path(dossier, "flux.csv"))
  expect_equal(flux$reprise, "true")
  expect_true(as.integer(flux$ndp) >= 1L)   # une reprise n'a jamais NDP 0
})

test_that("tiers n'est jamais exporte (donnee personnelle)", {
  skip_sans_export()
  p <- paquet_flux()
  expect_false("tiers" %in% names(p$flux))
  for (f in setdiff(list.files(p$dossier), character(0))) {
    tout <- paste(readLines(file.path(p$dossier, f), encoding = "UTF-8"),
                  collapse = "\n")
    expect_false(grepl("Dupont", tout, fixed = TRUE), info = f)
  }
})

test_that("ug_uuid est vide partout, et la correspondance couvre tout ug_uuid exporte", {
  skip_sans_export()
  p <- paquet_flux()
  # Registre 7 a l'echelle de la foret : rien a rattacher aujourd'hui.
  expect_true(all(p$flux$ug_uuid == ""))
  chemin <- file.path(p$dossier, "correspondance_ugf.csv")
  if (file.exists(chemin)) {
    corr <- lire_csv(chemin)
    expect_equal(names(corr), c("ug_uuid", "id_ugf"))
    expect_false(anyDuplicated(corr$ug_uuid) > 0L)
    expect_true(all(setdiff(unique(p$flux$ug_uuid), "") %in% corr$ug_uuid))
  }
})

test_that("une foret sans aucune entree de registre 7 s'exporte, flux vide", {
  skip_sans_export()
  con <- sauter_sans_base()
  withr::defer(DBI::dbDisconnect(con))
  sommier_init_schema(con)
  foret <- foret_creer(con, "Foret vide", "communal", surface_ha = 10)
  dossier <- withr::local_tempdir()
  exporter_flux(con, foret, dossier)
  expect_equal(nrow(lire_csv(file.path(dossier, "flux.csv"))), 0L)
  dp <- jsonlite::read_json(file.path(dossier, "datapackage.json"))
  expect_equal(dp$contrat$contrat_version, "1.0")
})

test_that("l'export ne modifie pas le registre (ajout seul, chaine intacte)", {
  skip_sans_export()
  p <- paquet_flux()
  avant <- sommier_lire(p$con, p$foret)
  exporter_flux(p$con, p$foret, withr::local_tempdir())
  apres <- sommier_lire(p$con, p$foret)
  expect_identical(avant, apres)
})

test_that("un identifiant de foret invalide est refuse", {
  skip_sans_export()
  con <- sauter_sans_base()
  withr::defer(DBI::dbDisconnect(con))
  sommier_init_schema(con)
  expect_error(exporter_flux(con, "pas-un-uuid", withr::local_tempdir()),
               "foret_id")
})

test_that("le paquet est lu sans erreur par nemeton::lire_paquet_flux()", {
  skip_sans_export()
  skip_if_not_installed("nemeton")
  skip_if_not("lire_paquet_flux" %in% getNamespaceExports("nemeton"),
              "lire_paquet_flux absent de cette version de nemeton")
  p <- paquet_flux()
  # Regime de TVA inconnu : l'avertissement attendu, aucune erreur.
  expect_warning(
    lu <- nemeton::lire_paquet_flux(p$dossier),
    class = "nemeton_vr_tva_inconnue"
  )
  expect_false(is.null(lu))
})

test_that("le lecteur de nemeton ecarte l'entree corrigee, seule la courante compte", {
  skip_sans_export()
  skip_if_not_installed("nemeton")
  skip_if_not("lire_paquet_flux" %in% getNamespaceExports("nemeton"),
              "lire_paquet_flux absent de cette version de nemeton")
  p <- paquet_flux()
  lu <- suppressWarnings(nemeton::lire_paquet_flux(p$dossier))
  flux <- if (is.list(lu) && !is.data.frame(lu) && !is.null(lu$flux)) lu$flux else lu
  skip_if_not(is.data.frame(flux) && "id_flux" %in% names(flux),
              "forme du resultat du lecteur non fixee par le contrat")
  expect_false(p$ids[1] %in% flux$id_flux)
  expect_true(p$ids[4] %in% flux$id_flux)
})

# ---------------------------------------------------------------------------
# Reprise de la mission 178 (relecture de la PR 95) : Table Schema, lots,
# regime de TVA, affouage. Sources : contrat-flux.md 1.0 rev. 4 (§ 1, 3, 4, 5, 7).
#
# NOMS A CONFIRMER (choix prudents, reversibles, une constante ou un argument) :
# * lots d'une vente : entrees `coupe_realisee` du registre 5 portant `vente_id`
#   (decision de Pascal, mission 180) ; essence au registre 7 : texte libre,
#   traduit par `correspondance_essences.csv` ;
# * regime de TVA : argument `regime_tva` de `foret_creer()`.
# `ug_uuid` au registre 7 : volontairement non teste (question ouverte, Pascal).
# ---------------------------------------------------------------------------

skip_sans_lots <- function() {
  skip_if_not("vente_id" %in% names(formals(registre5_coupe)),
              "lots (registre 5, `vente_id`) pas encore ajoutes (mission 12)")
}

skip_sans_regime_tva <- function() {
  skip_if_not("regime_tva" %in% names(formals(foret_creer)),
              "argument `regime_tva` de foret_creer() pas encore ajoute (mission 13)")
}

ressource <- function(dp, nom) {
  for (r in dp$resources) if (identical(r$name, nom)) return(r)
  NULL
}

champ_schema <- function(res, nom) {
  for (f in res$schema$fields) if (identical(f$name, nom)) return(f)
  NULL
}

est_requis <- function(f) isTRUE(f$constraints$required)

# Foret avec une vente a deux lots.
foret_lots <- function(con, regime = "communal") {
  foret <- foret_creer(con, "Foret des lots", regime, surface_ha = 80)
  mk <- function(payload, date, id) {
    sommier_ajouter(con, sommier_entree(
      foret_id = foret, registre = 7L, date_evenement = date,
      auteur = "agent-01", payload = payload, id = id))
  }
  ids <- sprintf("bbbbbbbb-bbbb-4ccc-8ddd-%012d", 1:2)
  mk(registre7_ecriture(
    "bois_sur_pied", 2026, 18400, quantite = 320, unite = "m3",
    essence = "QUPE"),
    "2026-03-12", ids[1])
  # Les lots vivent au registre 5 (decision de Pascal, mission 180) : une
  # entree par lot, liee a la vente par son identifiant ; la date d'exploitation
  # d'un lot s'inscrit sur son entree.
  lot <- function(volume, classe, date_exploitation, i) {
    sommier_ajouter(con, sommier_entree(
      foret_id = foret, registre = 5L, date_evenement = "2026-03-12",
      auteur = "agent-01", id = sprintf("cccccccc-bbbb-4ccc-8ddd-%012d", i),
      payload = registre5_coupe(
        "coupe_realisee", 2026, "vente sur pied", volume_m3 = volume,
        essence = "QUPE", vente_id = ids[1],
        classe_diametre_cm = classe, date_exploitation = date_exploitation)))
  }
  lot(200, 40, "2026-05-20", 1)
  lot(120, 50, NULL, 2)
  list(foret = foret, ids = ids)
}

paquet_lots <- function(env = parent.frame()) {
  con <- sauter_sans_base()
  withr::defer(DBI::dbDisconnect(con), envir = env)
  sommier_init_schema(con)
  f <- foret_lots(con)   # vente a deux lots ; l'affouage a son propre test
  dossier <- withr::local_tempdir(.local_envir = env)
  exporter_flux(con, f$foret, dossier)
  c(f, list(con = con, dossier = dossier,
            flux = lire_csv(file.path(dossier, "flux.csv")),
            dp = jsonlite::read_json(file.path(dossier, "datapackage.json"))))
}

# --- Table Schema ----------------------------------------------------------

test_that("flux et prelevements sont des ressources nommees ; flux a une cle primaire id_flux", {
  skip_sans_export()
  p <- paquet_flux()
  noms <- vapply(p$dp$resources, function(r) r$name, character(1))
  expect_true(all(c("flux", "prelevements") %in% noms))
  expect_false(anyDuplicated(noms) > 0L)
  expect_true(all(noms %in% c("flux", "prelevements", "correspondance_ugf",
                              "correspondance_essences")))
  expect_equal(ressource(p$dp, "flux")$path, "flux.csv")
  expect_equal(ressource(p$dp, "prelevements")$path, "prelevements.csv")
  expect_equal(unlist(ressource(p$dp, "flux")$schema$primaryKey), "id_flux")
})

test_that("flux : champs, types et required conformes au contrat", {
  skip_sans_export()
  p <- paquet_flux()
  res <- ressource(p$dp, "flux")
  attendu <- list(          # nom = c(type, required)
    id_flux = c("string", TRUE), corrige_id = c("string", FALSE),
    reprise = c("boolean", FALSE), ndp = c("integer", FALSE),
    poste = c("string", TRUE), sens = c("string", TRUE),
    rubrique = c("string", FALSE), date_evenement = c("date", TRUE),
    exercice = c("integer", TRUE), montant_eur = c("number", TRUE),
    quantite = c("number", FALSE), unite = c("string", FALSE),
    essence = c("string", FALSE), ug_uuid = c("string", FALSE),
    reference = c("string", FALSE), libelle = c("string", FALSE),
    dispositif_fiscal = c("string", FALSE)
  )
  noms <- vapply(res$schema$fields, function(f) f$name, character(1))
  # Chaque colonne du CSV est declaree, dans l'ordre du CSV.
  expect_equal(noms, names(p$flux))
  for (n in noms) {
    f <- champ_schema(res, n)
    expect_true(n %in% names(attendu), info = paste("champ hors contrat :", n))
    expect_equal(f$type, attendu[[n]][[1]], info = n)
    expect_equal(est_requis(f), attendu[[n]][[2]] == "TRUE", info = n)
  }
  expect_false("tiers" %in% noms)
})

test_that("flux : bornes de montant_eur, quantite, ndp et exercice dans le schema", {
  skip_sans_export()
  res <- ressource(paquet_flux()$dp, "flux")
  expect_gte(champ_schema(res, "montant_eur")$constraints$minimum, 0)
  expect_gte(champ_schema(res, "quantite")$constraints$minimum, 0)
  expect_gte(champ_schema(res, "ndp")$constraints$minimum, 0)
  expect_equal(champ_schema(res, "exercice")$constraints$minimum, 1500)
  expect_equal(champ_schema(res, "exercice")$constraints$maximum, 2999)
})

test_that("enum de sens, de poste et de dispositif_fiscal", {
  skip_sans_export()
  res <- ressource(paquet_flux()$dp, "flux")
  expect_setequal(unlist(champ_schema(res, "sens")$constraints$enum),
                  c("recette", "depense"))
  expect_setequal(unlist(champ_schema(res, "poste")$constraints$enum),
                  SOMMIER_POSTES_COMPTABLES$poste)
  expect_setequal(unlist(champ_schema(res, "dispositif_fiscal")$constraints$enum),
                  SOMMIER_DISPOSITIFS_FISCAUX)
})

test_that("prelevements : champs, types et required conformes au contrat", {
  skip_sans_export()
  res <- ressource(paquet_flux()$dp, "prelevements")
  attendu <- list(
    id_prelevement = c("string", TRUE), id_flux = c("string", FALSE),
    essence = c("string", TRUE), classe_diametre_cm = c("number", FALSE),
    volume_m3 = c("number", TRUE), date_exploitation = c("date", FALSE),
    ug_uuid = c("string", FALSE)
  )
  noms <- vapply(res$schema$fields, function(f) f$name, character(1))
  expect_equal(noms, names(attendu))
  for (n in noms) {
    f <- champ_schema(res, n)
    expect_equal(f$type, attendu[[n]][[1]], info = n)
    expect_equal(est_requis(f), attendu[[n]][[2]] == "TRUE", info = n)
  }
  expect_equal(unlist(res$schema$primaryKey), "id_prelevement")
})

test_that("cles etrangeres : lot -> flux, ug_uuid -> correspondance_ugf", {
  skip_sans_export()
  p <- paquet_flux()
  noms <- vapply(p$dp$resources, function(r) r$name, character(1))
  cle <- function(res, champ) {
    for (k in res$schema$foreignKeys) {
      if (identical(unlist(k$fields), champ)) return(k)
    }
    NULL
  }
  k <- cle(ressource(p$dp, "prelevements"), "id_flux")
  expect_false(is.null(k))
  expect_equal(k$reference$resource, "flux")
  expect_equal(unlist(k$reference$fields), "id_flux")
  # `ug_uuid` -> correspondance_ugf : exige des que la ressource est declaree ;
  # une cle vers une ressource non declaree serait un descripteur invalide.
  for (nom in c("flux", "prelevements")) {
    k <- cle(ressource(p$dp, nom), "ug_uuid")
    if ("correspondance_ugf" %in% noms) {
      expect_false(is.null(k), info = nom)
      expect_equal(k$reference$resource, "correspondance_ugf", info = nom)
      expect_equal(unlist(k$reference$fields), "ug_uuid", info = nom)
    } else {
      expect_true(is.null(k), info = nom)
    }
  }
})

test_that("correspondance_ugf, si declaree : name, champs required, cle primaire ug_uuid", {
  skip_sans_export()
  p <- paquet_flux()
  res <- ressource(p$dp, "correspondance_ugf")
  skip_if(is.null(res), "correspondance_ugf non declaree : aucun ug_uuid a rattacher")
  expect_equal(res$path, "correspondance_ugf.csv")
  expect_equal(vapply(res$schema$fields, function(f) f$name, character(1)),
               c("ug_uuid", "id_ugf"))
  expect_true(all(vapply(res$schema$fields, est_requis, logical(1))))
  expect_equal(unlist(res$schema$primaryKey), "ug_uuid")
})

# --- prelevements.csv ------------------------------------------------------

test_that("sans lot, prelevements.csv existe avec son en-tete seul", {
  skip_sans_export()
  p <- paquet_flux()
  chemin <- file.path(p$dossier, "prelevements.csv")
  expect_true(file.exists(chemin))
  expect_equal(readLines(chemin, encoding = "UTF-8"),
               "id_prelevement,id_flux,essence,classe_diametre_cm,volume_m3,date_exploitation,ug_uuid")
})

test_that("les lots d'une vente sont exportes, relies a la vente, avec volume et date", {
  skip_sans_export()
  skip_sans_lots()
  p <- paquet_lots()
  lots <- lire_csv(file.path(p$dossier, "prelevements.csv"))
  expect_equal(names(lots), c("id_prelevement", "id_flux", "essence",
                              "classe_diametre_cm", "volume_m3",
                              "date_exploitation", "ug_uuid"))
  expect_equal(nrow(lots), 2L)
  expect_false(anyDuplicated(lots$id_prelevement) > 0L)
  expect_true(all(nzchar(lots$id_prelevement)))
  # Lien vente <-> lot : id_flux = entree de la vente, presente dans flux.csv.
  expect_true(all(lots$id_flux == p$ids[1]))
  expect_true(all(lots$id_flux %in% p$flux$id_flux))
  expect_true(all(as.numeric(lots$volume_m3) > 0))
  expect_equal(sum(as.numeric(lots$volume_m3)), 320)       # = quantite de la vente
  expect_true(all(lots$essence == "QUPE"))
  # Date d'exploitation : ISO si exploite, vide sinon (= non exploite).
  expect_setequal(lots$date_exploitation, c("2026-05-20", ""))
  expect_equal(lots$volume_m3[lots$date_exploitation == ""], "120")
  expect_equal(lots$classe_diametre_cm[lots$date_exploitation == ""], "50")
})

test_that("la vente porte son essence et son volume dans flux.csv", {
  skip_sans_export()
  skip_sans_lots()
  p <- paquet_lots()
  v <- p$flux[p$flux$id_flux == p$ids[1], ]
  expect_equal(v$essence, "QUPE")
  expect_equal(as.numeric(v$quantite), 320)
  expect_equal(v$unite, "m3")
})

test_that("le lecteur de nemeton accepte les lots, sans avertissement de volume", {
  skip_sans_export()
  skip_sans_lots()
  skip_if_not_installed("nemeton")
  skip_if_not("lire_paquet_flux" %in% getNamespaceExports("nemeton"),
              "lire_paquet_flux absent de cette version de nemeton")
  p <- paquet_lots()
  avertissements <- character(0)
  lu <- withCallingHandlers(
    nemeton::lire_paquet_flux(p$dossier),
    warning = function(w) {
      avertissements <<- c(avertissements, class(w))
      invokeRestart("muffleWarning")
    })
  expect_false("nemeton_vr_contrat_volume_incoherent" %in% avertissements)
  expect_false("nemeton_vr_contrat_lot_hors_vente" %in% avertissements)
  expect_equal(nrow(lu$prelevements), 2L)
})

# --- Regime de TVA par foret ------------------------------------------------

test_that("le regime de TVA declare par la foret est porte dans le descripteur", {
  skip_sans_export()
  skip_sans_regime_tva()
  con <- sauter_sans_base()
  withr::defer(DBI::dbDisconnect(con))
  sommier_init_schema(con)
  for (valeur in c("ht", "ttc", "inconnu")) {
    foret <- foret_creer(con, paste("Foret", valeur), "privee", surface_ha = 5,
                         regime_tva = valeur)
    dossier <- withr::local_tempdir()
    exporter_flux(con, foret, dossier)
    dp <- jsonlite::read_json(file.path(dossier, "datapackage.json"))
    expect_equal(dp$contrat$regime_tva, valeur)
  }
})

test_that("une foret sans declaration est en regime_tva inconnu", {
  skip_sans_export()
  skip_sans_regime_tva()
  con <- sauter_sans_base()
  withr::defer(DBI::dbDisconnect(con))
  sommier_init_schema(con)
  foret <- foret_creer(con, "Foret sans declaration", "privee", surface_ha = 5)
  dossier <- withr::local_tempdir()
  exporter_flux(con, foret, dossier)
  dp <- jsonlite::read_json(file.path(dossier, "datapackage.json"))
  expect_equal(dp$contrat$regime_tva, "inconnu")
})

test_that("un regime de TVA hors liste est refuse, casse comprise", {
  skip_sans_regime_tva()
  con <- sauter_sans_base()
  withr::defer(DBI::dbDisconnect(con))
  sommier_init_schema(con)
  for (mauvais in c("HT", "TTC", "exonere", "")) {
    expect_error(
      foret_creer(con, "Foret refusee", "privee", surface_ha = 5,
                  regime_tva = mauvais),
      "regime_tva", info = mauvais)
  }
})

test_that("regime ht : le lecteur de nemeton ne signale plus la TVA inconnue", {
  skip_sans_export()
  skip_sans_regime_tva()
  skip_if_not_installed("nemeton")
  skip_if_not("lire_paquet_flux" %in% getNamespaceExports("nemeton"),
              "lire_paquet_flux absent de cette version de nemeton")
  con <- sauter_sans_base()
  withr::defer(DBI::dbDisconnect(con))
  sommier_init_schema(con)
  foret <- foret_creer(con, "Foret HT", "privee", surface_ha = 5,
                       regime_tva = "ht")
  sommier_ajouter(con, sommier_entree(
    foret_id = foret, registre = 7L, date_evenement = "2026-03-01",
    auteur = "agent-01", payload = registre7_ecriture("impots_fonciers", 2026, 100)))
  dossier <- withr::local_tempdir()
  exporter_flux(con, foret, dossier)
  classes <- character(0)
  withCallingHandlers(
    nemeton::lire_paquet_flux(dossier),
    warning = function(w) {
      classes <<- c(classes, class(w))
      invokeRestart("muffleWarning")
    })
  expect_false("nemeton_vr_tva_inconnue" %in% classes)
})

# --- Affouage (bois_delivres) ----------------------------------------------

test_that("bois_delivres : montant = taxe d'affouage encaissee, volume delivre en m3, date de delivrance", {
  skip_sans_export()
  con <- sauter_sans_base()
  withr::defer(DBI::dbDisconnect(con))
  sommier_init_schema(con)
  foret <- foret_creer(con, "Foret d'affouage", "communal", surface_ha = 80)
  id <- "cccccccc-bbbb-4ccc-8ddd-000000000001"
  sommier_ajouter(con, sommier_entree(
    foret_id = foret, registre = 7L, date_evenement = "2026-06-01",
    auteur = "agent-01", id = id,
    payload = registre7_ecriture("bois_delivres", 2026, 450, quantite = 30,
                                 unite = "m3")))
  dossier <- withr::local_tempdir()
  exporter_flux(con, foret, dossier)
  flux <- lire_csv(file.path(dossier, "flux.csv"))
  a <- flux[flux$id_flux == id, ]
  expect_equal(a$poste, "bois_delivres")
  expect_equal(a$sens, "recette")
  expect_equal(as.numeric(a$montant_eur), 450)      # taxe encaissee, pas une valeur estimee
  expect_equal(as.numeric(a$quantite), 30)          # volume delivre
  expect_equal(a$unite, "m3")
  expect_equal(a$date_evenement, "2026-06-01")      # date de delivrance
  expect_equal(a$exercice, "2026")
})
