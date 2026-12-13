#' Export du paquet de flux vers nemeton (contrat 1.0 ou 1.1)
#'
#' @description
#' Ecrit, dans un repertoire, le paquet de fichiers que `nemeton` lit pour
#' son bilan « Valeur & risque » (spec 076, contrat des flux 1.0, un
#' *Frictionless Data Package*) :
#'
#' * `flux.csv` : une ligne par entree du registre 7 ;
#' * `prelevements.csv` : une ligne par lot de bois d'une vente (registre 5,
#'   `vente_id`), l'en-tete seul s'il n'y en a pas ;
#' * `correspondance_ugf.csv` : `ug_uuid` et `id_ugf` pour chaque unite de
#'   gestion citee par un flux ou un lot ;
#' * `datapackage.json` : le descripteur, avec les schemas de tables et
#'   l'objet `contrat` (version, producteur, date d'export, foret, monnaie,
#'   regime de TVA, statut de la foret).
#'
#' * `sinistres.csv` (contrat 1.1, additif) : une ligne par sinistre du
#'   registre 8 ([registre8_sinistre()]), ecrit seulement s'il y a un sinistre
#'   ou si `sinistres_exhaustif` ou `annees_observees` est donne. Sans cela le
#'   paquet reste un paquet **1.0** valide, identique a celui d'avant.
#'
#' @details
#' Le contrat est un paquet de fichiers, pas une API : `sommieR` exporte sans
#' `nemeton`, qui ne depend pas de `sommieR`.
#'
#' **Toutes les entrees du registre 7 sont exportees**, y compris celles qu'une
#' correction a remplacees : `corrige_id` dit laquelle remplace laquelle et le
#' lecteur ecarte la remplacee (contrat § 6). Rien n'est corrige a l'export.
#' L'`id_flux` est l'`id` de l'entree de sommier, stable d'un export a
#' l'autre.
#'
#' **Sinistres.** `id_sinistre` est l'`id` de l'entree ; `corrige_id` celui de
#' l'entree remplacee ; toutes les entrees sont exportees, le lecteur ecarte la
#' remplacee. `exceptionnel` est un booleen (`true` / `false`, comme le
#' Table Schema). Le descripteur porte, sur la ressource `sinistres`, `exhaustif` et `annees_observees` (cette derniere
#' absente tant qu'elle n'est pas donnee : nemeton ne cale pas sans elle) ; le
#' `contrat_version` passe a `1.1`.
#'
#' **Lots.** Un lot est l'entree courante `coupe_realisee` du registre 5 qui
#' porte un `vente_id` ; son `id_prelevement` est l'`id` de cette entree. Si la
#' vente a ete corrigee depuis, `id_flux` designe la vente courante (le lecteur
#' ecarte la vente remplacee), pas celle que le lot citait.
#'
#' **`id_ugf`** vaut l'identifiant d'unite de gestion du projet de
#' l'application (`ug_id`, `ug_1`...) quand l'unite y a ete liee par
#' [ug_lier_projet()] ou [ug_lier_projet_depuis()] ; sinon, repli sur son
#' `numero_affichage`, et le descripteur (`contrat$ugf_sans_lien`) liste les
#' `ug_uuid` concernes. Le numero d'affichage peut changer au fil des
#' redecoupages (l'`ug_uuid`, jamais) ; il reste le libelle de l'unite.
#'
#' **`statut_foret`** se deduit du regime : `privee` pour une foret privee,
#' `publique` pour une foret domaniale ou communale. **`regime_tva`** est celui
#' declare par [foret_regime_tva_definir()] (`inconnu` par defaut, jamais
#' deduit).
#'
#' **`essence`** porte le code a quatre lettres du referentiel
#' ([sommier_essences()]) quand le libelle ou le code saisi y figure, y compris
#' pour une entree ecrite avant avec le libelle ; sinon le texte libre, tel
#' que saisi, qui n'a pas de prix cote lecteur (`correspondance_essences.csv`
#' n'est pas produite par cette version). Aucun code n'est invente.
#' **`tiers`** n'est jamais exporte (donnee personnelle).
#'
#' @param con Connexion DBI.
#' @param foret_id UUID de la foret.
#' @param chemin Repertoire de sortie, cree s'il n'existe pas. Les fichiers y
#'   sont ecrits, en remplacant ceux du meme nom.
#' @param exporte_le Date-heure de l'export (defaut : maintenant), pour un
#'   export reproductible en test.
#' @param sinistres_exhaustif Le proprietaire declare-t-il tous ses sinistres ?
#'   (`TRUE` ou `FALSE`) ; `NULL` (defaut) : non declare, ecrit `false` au
#'   descripteur. Declare `TRUE` sans aucun sinistre, il dit « aucun sinistre ».
#' @param annees_observees Nombre d'annees couvertes par l'historique des
#'   sinistres (entier >= 1), obligatoire pour que nemeton cale ses
#'   probabilites ; `NULL` (defaut) : absent du descripteur, pas de calage.
#'   `sinistres_exhaustif` et `annees_observees` sont des arguments de l'export,
#'   pas des donnees du registre : ils n'ont aucune valeur probante.
#' @return Invisiblement, les chemins des fichiers ecrits (vecteur nomme
#'   `flux`, `prelevements`, `correspondance_ugf`, `datapackage`, et
#'   `sinistres` s'il est ecrit).
#'
#' @seealso [foret_regime_tva()], [registre7_ecriture()], [registre5_coupe()]
#' @export
sommier_exporter_flux <- function(con, foret_id, chemin,
                                  exporte_le = Sys.time(),
                                  sinistres_exhaustif = NULL,
                                  annees_observees = NULL) {
  foret_id <- valider_uuid(foret_id, "foret_id")
  if (!is.null(sinistres_exhaustif) &&
      (!is.logical(sinistres_exhaustif) || length(sinistres_exhaustif) != 1L ||
       is.na(sinistres_exhaustif))) {
    stop("`sinistres_exhaustif` doit valoir TRUE, FALSE ou NULL.",
         call. = FALSE)
  }
  if (!is.null(annees_observees)) {
    annees_observees <- valider_entier(annees_observees, "annees_observees",
                                       min = 1)
  }
  if (!is.character(chemin) || length(chemin) != 1L || is.na(chemin) ||
      !nzchar(chemin)) {
    stop("`chemin` doit etre un chemin de repertoire.", call. = FALSE)
  }
  foret <- DBI::dbGetQuery(
    con, "SELECT regime, regime_tva FROM foret WHERE id = $1",
    params = list(foret_id)
  )
  if (nrow(foret) != 1L) {
    stop("Foret inconnue : ", foret_id, ".", call. = FALSE)
  }
  entrees <- DBI::dbGetQuery(
    con,
    "SELECT id::text AS id, corrige_id::text AS corrige_id,
            ug_uuid::text AS ug_uuid,
            to_char(date_evenement, 'YYYY-MM-DD') AS date_evenement,
            ndp, payload::text AS payload
       FROM entree_sommier
      WHERE foret_id = $1 AND registre = 7
      ORDER BY seq",
    params = list(foret_id)
  )
  flux <- vr_flux_depuis_entrees(entrees)

  lots <- DBI::dbGetQuery(
    con,
    "SELECT id::text AS id, ug_uuid::text AS ug_uuid, payload::text AS payload
       FROM v_entree_courante
      WHERE foret_id = $1 AND registre = 5
        AND jsonb_exists(payload, 'vente_id')
      ORDER BY seq",
    params = list(foret_id)
  )
  prelevements <- vr_prelevements_depuis_lots(lots, entrees)

  sin <- DBI::dbGetQuery(
    con,
    "SELECT id::text AS id, corrige_id::text AS corrige_id,
            ug_uuid::text AS ug_uuid,
            to_char(date_evenement, 'YYYY-MM-DD') AS date_evenement,
            payload::text AS payload
       FROM entree_sommier
      WHERE foret_id = $1 AND registre = 8
        AND payload ->> 'type_entree' = 'sinistre'
      ORDER BY seq",
    params = list(foret_id)
  )
  # Un paquet sans sinistre et sans declaration reste un paquet 1.0 ; le
  # fichier existe des qu'il y a un sinistre ou une declaration (un fichier
  # vide declare exhaustif dit « aucun sinistre »).
  avec_sinistres <- nrow(sin) > 0L || !is.null(sinistres_exhaustif) ||
    !is.null(annees_observees)
  sinistres <- if (avec_sinistres) vr_sinistres_depuis_entrees(sin)

  ugs <- unique(c(flux$ug_uuid, prelevements$ug_uuid, sinistres$ug_uuid))
  ugs <- ugs[nzchar(ugs)]
  sans_lien <- character()
  correspondance <- data.frame(ug_uuid = character(), id_ugf = character(),
                               stringsAsFactors = FALSE)
  if (length(ugs)) {
    # Une requete par unite : la liste est courte et le texte est lie, jamais
    # colle dans le SQL.
    correspondance <- do.call(rbind, lapply(ugs, function(u) {
      DBI::dbGetQuery(
        con,
        "SELECT uuid::text AS ug_uuid,
                COALESCE(ug_id_projet, numero_affichage) AS id_ugf,
                (ug_id_projet IS NULL) AS sans_lien
           FROM ug WHERE uuid = $1 AND foret_id = $2",
        params = list(u, foret_id)
      )
    }))
    manquantes <- setdiff(ugs, correspondance$ug_uuid)
    if (length(manquantes)) {
      stop("Unite de gestion inconnue de cette foret : ",
           paste(manquantes, collapse = ", "), ".", call. = FALSE)
    }
    correspondance <- correspondance[order(correspondance$ug_uuid), ,
                                     drop = FALSE]
    sans_lien <- correspondance$ug_uuid[correspondance$sans_lien]
    correspondance$sans_lien <- NULL
  }

  descripteur <- vr_descripteur(
    foret_id = foret_id,
    regime_tva = as.character(foret$regime_tva[[1L]]),
    statut_foret = if (foret$regime[[1L]] == "privee") "privee" else "publique",
    exporte_le = exporte_le,
    ugf_sans_lien = sans_lien,
    avec_sinistres = avec_sinistres,
    sinistres_exhaustif = isTRUE(sinistres_exhaustif),
    annees_observees = annees_observees
  )

  dir.create(chemin, recursive = TRUE, showWarnings = FALSE)
  chemins <- c(
    flux = file.path(chemin, "flux.csv"),
    prelevements = file.path(chemin, "prelevements.csv"),
    correspondance_ugf = file.path(chemin, "correspondance_ugf.csv"),
    datapackage = file.path(chemin, "datapackage.json")
  )
  vr_ecrire_csv(flux, chemins[["flux"]])
  vr_ecrire_csv(prelevements, chemins[["prelevements"]])
  vr_ecrire_csv(correspondance, chemins[["correspondance_ugf"]])
  if (avec_sinistres) {
    chemins[["sinistres"]] <- file.path(chemin, "sinistres.csv")
    vr_ecrire_csv(sinistres, chemins[["sinistres"]])
  } else if (file.exists(file.path(chemin, "sinistres.csv"))) {
    # Un ancien export ne doit pas laisser un fichier que le descripteur ne
    # declare plus (une ressource n'existe que declaree, contrat § 7).
    unlink(file.path(chemin, "sinistres.csv"))
  }
  writeLines(
    jsonlite::toJSON(descripteur, auto_unbox = TRUE, pretty = TRUE,
                     null = "null"),
    chemins[["datapackage"]], useBytes = TRUE
  )
  invisible(chemins)
}

# Colonnes de flux.csv et de prelevements.csv, dans l'ordre du contrat § 3, 4.
COLONNES_FLUX_VR <- c(
  "id_flux", "corrige_id", "reprise", "ndp", "poste", "sens", "rubrique",
  "date_evenement", "exercice", "montant_eur", "quantite", "unite", "essence",
  "ug_uuid", "reference", "libelle", "dispositif_fiscal"
)
COLONNES_SINISTRES_VR <- c(
  "id_sinistre", "id_evenement", "date_evenement", "alea", "exceptionnel",
  "ug_uuid", "essence", "surface_ha", "volume_sinistre_m3",
  "volume_recupere_m3", "mode_vente", "valeur_recuperee_eur",
  "indemnite_assurance_eur", "id_flux", "corrige_id", "commentaire"
)
COLONNES_PRELEVEMENTS_VR <- c(
  "id_prelevement", "id_flux", "essence", "classe_diametre_cm", "volume_m3",
  "date_exploitation", "ug_uuid"
)

vr_table_vide <- function(colonnes) {
  as.data.frame(
    matrix(character(), nrow = 0L, ncol = length(colonnes),
           dimnames = list(NULL, colonnes)),
    stringsAsFactors = FALSE
  )
}

vr_texte <- function(x) {
  if (is.null(x) || length(x) == 0L || is.na(x)) "" else as.character(x)
}

vr_nombre <- function(x) {
  if (is.null(x) || length(x) == 0L || is.na(x)) {
    ""
  } else {
    format(as.numeric(x), scientific = FALSE, trim = TRUE, digits = 15)
  }
}

# Les entrees du registre 7 (id, corrige_id, ug_uuid, date_evenement, ndp,
# payload en JSON) deviennent la table `flux.csv`. Toutes les colonnes sont du
# texte : un champ vide est une valeur manquante (contrat § 1).
vr_flux_depuis_entrees <- function(entrees) {
  if (nrow(entrees) == 0L) {
    return(vr_table_vide(COLONNES_FLUX_VR))
  }
  # Une entree corrigee deux fois (ecriture anterieure au refus de la mission
  # 194) donnerait un paquet que nemeton refuse en bloc : l'export le dit,
  # avec les entrees en cause, au lieu de l'ecrire.
  cibles <- entrees$corrige_id[!is.na(entrees$corrige_id) &
                                 nzchar(entrees$corrige_id)]
  doubles <- unique(cibles[duplicated(cibles)])
  if (length(doubles)) {
    stop("Export impossible : des entrees du registre 7 sont corrigees plus ",
         "d'une fois (", paste(doubles, collapse = ", "), "). Une entree ne ",
         "se corrige qu'une fois, la derniere version corrigeant la ",
         "precedente ; le paquet serait refuse en bloc par nemeton.",
         call. = FALSE)
  }
  lignes <- lapply(seq_len(nrow(entrees)), function(i) {
    p <- jsonlite::fromJSON(entrees$payload[[i]], simplifyVector = FALSE)
    poste <- vr_texte(p$poste)
    connu <- SOMMIER_POSTES_COMPTABLES[SOMMIER_POSTES_COMPTABLES$poste == poste, ]
    sens <- vr_texte(p$sens)
    rubrique <- vr_texte(p$rubrique)
    if (nrow(connu) == 1L) {
      if (!nzchar(sens)) sens <- connu$sens[[1L]]
      if (!nzchar(rubrique)) rubrique <- connu$rubrique[[1L]]
    }
    if (!nzchar(poste) || !nzchar(sens)) {
      stop("L'entree ", entrees$id[[i]], " n'a pas de poste ou de sens : ",
           "elle ne peut pas etre exportee en flux.", call. = FALSE)
    }
    data.frame(
      id_flux = entrees$id[[i]],
      corrige_id = vr_texte(entrees$corrige_id[[i]]),
      reprise = if (is.null(p$reprise)) "false" else "true",
      ndp = vr_nombre(entrees$ndp[[i]]),
      poste = poste,
      sens = sens,
      rubrique = rubrique,
      date_evenement = vr_texte(entrees$date_evenement[[i]]),
      exercice = vr_nombre(p$exercice),
      montant_eur = vr_nombre(p$montant_eur),
      quantite = vr_nombre(p$quantite),
      unite = vr_texte(p$unite),
      # Telle que saisie : aucun code n'est invente (voir l'aide).
      essence = essence_vers_code(vr_texte(p$essence)),
      ug_uuid = vr_texte(entrees$ug_uuid[[i]]),
      reference = vr_texte(p$reference),
      libelle = vr_texte(p$libelle),
      dispositif_fiscal = vr_texte(p$dispositif_fiscal),
      stringsAsFactors = FALSE
    )
  })
  do.call(rbind, lignes)[, COLONNES_FLUX_VR, drop = FALSE]
}

# Les entrees `sinistre` du registre 8 deviennent la table `sinistres.csv`
# (contrat 1.1). `id_sinistre` est l'id de l'entree, `corrige_id` celui de
# l'entree remplacee ; toutes les entrees sont exportees, corrigees comprises,
# le lecteur ecarte la remplacee (comme pour `flux.csv`).
vr_sinistres_depuis_entrees <- function(entrees) {
  if (nrow(entrees) == 0L) {
    return(vr_table_vide(COLONNES_SINISTRES_VR))
  }
  cibles <- entrees$corrige_id[!is.na(entrees$corrige_id) &
                                 nzchar(entrees$corrige_id)]
  doubles <- unique(cibles[duplicated(cibles)])
  if (length(doubles)) {
    stop("Export impossible : des sinistres sont corriges plus d'une fois (",
         paste(doubles, collapse = ", "), ").", call. = FALSE)
  }
  lignes <- lapply(seq_len(nrow(entrees)), function(i) {
    p <- jsonlite::fromJSON(entrees$payload[[i]], simplifyVector = FALSE)
    data.frame(
      id_sinistre = entrees$id[[i]],
      id_evenement = vr_texte(p$id_evenement),
      date_evenement = vr_texte(entrees$date_evenement[[i]]),
      alea = vr_texte(p$alea),
      exceptionnel = if (isTRUE(p$exceptionnel)) "true" else "false",
      ug_uuid = vr_texte(entrees$ug_uuid[[i]]),
      essence = essence_vers_code(vr_texte(p$essence)),
      surface_ha = vr_nombre(p$surface_ha),
      volume_sinistre_m3 = vr_nombre(p$volume_sinistre_m3),
      volume_recupere_m3 = vr_nombre(p$volume_recupere_m3),
      mode_vente = vr_texte(p$mode_vente),
      valeur_recuperee_eur = vr_nombre(p$valeur_recuperee_eur),
      indemnite_assurance_eur = vr_nombre(p$indemnite_assurance_eur),
      id_flux = vr_texte(p$id_flux),
      corrige_id = vr_texte(entrees$corrige_id[[i]]),
      commentaire = vr_texte(p$commentaire),
      stringsAsFactors = FALSE
    )
  })
  do.call(rbind, lignes)[, COLONNES_SINISTRES_VR, drop = FALSE]
}

# Entree courante de la chaine de corrections qui part de `id` : la vente
# corrigee est remplacee par celle qui la corrige, de proche en proche.
vr_vente_courante <- function(id, entrees) {
  suivant <- stats::setNames(entrees$id, entrees$corrige_id)
  suivant <- suivant[!is.na(names(suivant))]
  vu <- id
  while (!is.na(s <- unname(suivant[id])) && !(s %in% vu)) {
    vu <- c(vu, s)
    id <- s
  }
  id
}

# Les lots (entrees courantes du registre 5 portant `vente_id`) deviennent la
# table `prelevements.csv`. `entrees` : les entrees du registre 7, pour
# retrouver la vente courante et ecarter un lot dont la vente n'y est pas.
vr_prelevements_depuis_lots <- function(lots, entrees) {
  if (nrow(lots) == 0L) {
    return(vr_table_vide(COLONNES_PRELEVEMENTS_VR))
  }
  lignes <- lapply(seq_len(nrow(lots)), function(i) {
    p <- jsonlite::fromJSON(lots$payload[[i]], simplifyVector = FALSE)
    data.frame(
      id_prelevement = lots$id[[i]],
      id_flux = vr_vente_courante(vr_texte(p$vente_id), entrees),
      essence = essence_vers_code(vr_texte(p$essence)),
      classe_diametre_cm = vr_nombre(p$classe_diametre_cm),
      volume_m3 = vr_nombre(p$volume_m3),
      date_exploitation = vr_texte(p$date_exploitation),
      ug_uuid = vr_texte(lots$ug_uuid[[i]]),
      stringsAsFactors = FALSE
    )
  })
  res <- do.call(rbind, lignes)[, COLONNES_PRELEVEMENTS_VR, drop = FALSE]
  res[res$id_flux %in% entrees$id, , drop = FALSE]
}

# CSV du contrat § 1 : UTF-8 sans BOM, `,`, decimale `.`, en-tete snake_case
# sans guillemets, manquant = champ vide, fins de ligne `\n`. Un champ n'est
# entre guillemets que s'il contient `,`, `"` ou un saut de ligne (RFC 4180).
vr_ecrire_csv <- function(x, chemin) {
  champ <- function(v) {
    v[is.na(v)] <- ""
    besoin <- grepl("[,\"\r\n]", v)
    v[besoin] <- paste0("\"", gsub("\"", "\"\"", v[besoin], fixed = TRUE), "\"")
    v
  }
  lignes <- c(
    paste(names(x), collapse = ","),
    if (nrow(x)) {
      do.call(paste, c(lapply(x, function(col) champ(as.character(col))),
                       sep = ","))
    }
  )
  con <- file(chemin, open = "wb")
  on.exit(close(con))
  writeBin(charToRaw(enc2utf8(paste0(paste(lignes, collapse = "\n"), "\n"))),
           con)
}

# Un champ Table Schema.
champ_vr <- function(nom, type, ..., obligatoire = FALSE, description = NULL) {
  contraintes <- list(...)
  if (obligatoire) contraintes <- c(list(required = TRUE), contraintes)
  champ <- list(name = nom, type = type)
  if (!is.null(description)) champ$description <- description
  if (length(contraintes)) champ$constraints <- contraintes
  champ
}

# Le descripteur `datapackage.json` : ressources, Table Schema et objet
# `contrat` (contrat § 1 a 4).
vr_descripteur <- function(foret_id, regime_tva, statut_foret, exporte_le,
                           ugf_sans_lien = character(),
                           avec_sinistres = FALSE,
                           sinistres_exhaustif = FALSE,
                           annees_observees = NULL) {
  vers_ugf <- list(list(
    fields = "ug_uuid",
    reference = list(resource = "correspondance_ugf", fields = "ug_uuid")
  ))
  schema_flux <- list(
    fields = list(
      champ_vr("id_flux", "string", obligatoire = TRUE,
               description = "entree_sommier.id de l'entree courante"),
      champ_vr("corrige_id", "string",
               description = "entree que celle-ci remplace"),
      champ_vr("reprise", "boolean"),
      champ_vr("ndp", "integer", minimum = 0),
      champ_vr("poste", "string", obligatoire = TRUE,
               enum = as.list(SOMMIER_POSTES_COMPTABLES$poste)),
      champ_vr("sens", "string", obligatoire = TRUE,
               enum = list("recette", "depense")),
      champ_vr("rubrique", "string"),
      champ_vr("date_evenement", "date", obligatoire = TRUE,
               description = paste("date de la piece comptable (pour",
                                   "bois_delivres : date de delivrance)")),
      champ_vr("exercice", "integer", obligatoire = TRUE,
               minimum = 1500, maximum = 2999),
      champ_vr("montant_eur", "number", obligatoire = TRUE, minimum = 0,
               description = "toujours positif ou nul ; le sens vient de `sens`"),
      champ_vr("quantite", "number", minimum = 0),
      champ_vr("unite", "string"),
      champ_vr("essence", "string",
               description = paste("code a quatre lettres du referentiel quand le libelle",
                                   "saisi est connu, sinon texte libre tel que saisi",
                                   "(sans prix cote lecteur)")),
      champ_vr("ug_uuid", "string", description = "vide = echelle foret"),
      champ_vr("reference", "string"),
      champ_vr("libelle", "string"),
      champ_vr("dispositif_fiscal", "string",
               enum = as.list(SOMMIER_DISPOSITIFS_FISCAUX))
    ),
    primaryKey = "id_flux",
    foreignKeys = vers_ugf
  )
  schema_prelevements <- list(
    fields = list(
      champ_vr("id_prelevement", "string", obligatoire = TRUE),
      champ_vr("id_flux", "string",
               description = "vente du registre 7 dont le lot est le detail"),
      champ_vr("essence", "string", obligatoire = TRUE),
      champ_vr("classe_diametre_cm", "number"),
      champ_vr("volume_m3", "number", obligatoire = TRUE,
               description = "bois fort tige, strictement positif"),
      champ_vr("date_exploitation", "date",
               description = "vide = lot non exploite"),
      champ_vr("ug_uuid", "string")
    ),
    primaryKey = "id_prelevement",
    foreignKeys = c(
      list(list(fields = "id_flux",
                reference = list(resource = "flux", fields = "id_flux"))),
      vers_ugf
    )
  )
  schema_ugf <- list(
    fields = list(
      champ_vr("ug_uuid", "string", obligatoire = TRUE),
      champ_vr("id_ugf", "string", obligatoire = TRUE,
               description = paste("ug_id du projet de l'application ; repli sur",
                                   "le numero d'affichage si l'unite n'est pas liee"))
    ),
    primaryKey = "ug_uuid"
  )
  schema_sinistres <- list(
    fields = list(
      champ_vr("id_sinistre", "string", obligatoire = TRUE,
               description = "entree_sommier.id de l'entree du registre 8"),
      champ_vr("id_evenement", "string",
               description = "regroupe une crise sur plusieurs exercices"),
      champ_vr("date_evenement", "date", obligatoire = TRUE,
               description = "l'exercice est l'annee"),
      champ_vr("alea", "string", obligatoire = TRUE,
               enum = as.list(SOMMIER_ALEAS_SINISTRE)),
      champ_vr("exceptionnel", "boolean", obligatoire = TRUE,
               description = "true : perte catastrophique ; false : perte naturelle"),
      champ_vr("ug_uuid", "string", description = "vide = echelle foret"),
      champ_vr("essence", "string",
               description = "code a quatre lettres quand le libelle est connu"),
      champ_vr("surface_ha", "number", minimum = 0),
      champ_vr("volume_sinistre_m3", "number", obligatoire = TRUE, minimum = 0),
      champ_vr("volume_recupere_m3", "number", minimum = 0,
               description = "au plus le volume sinistre"),
      champ_vr("mode_vente", "string", enum = as.list(SOMMIER_MODES_VENTE_SINISTRE)),
      champ_vr("valeur_recuperee_eur", "number", minimum = 0,
               description = "HT"),
      champ_vr("indemnite_assurance_eur", "number", minimum = 0,
               description = "HT"),
      champ_vr("id_flux", "string",
               description = "flux de vente du bois sinistre, s'il existe"),
      champ_vr("corrige_id", "string",
               description = "id_sinistre de l'entree remplacee"),
      champ_vr("commentaire", "string")
    ),
    primaryKey = "id_sinistre",
    foreignKeys = c(
      vers_ugf,
      list(list(fields = "id_flux",
                reference = list(resource = "flux", fields = "id_flux")))
    )
  )
  ressource <- function(nom, schema) {
    list(
      name = nom, path = paste0(nom, ".csv"),
      profile = "tabular-data-resource", format = "csv",
      mediatype = "text/csv", encoding = "utf-8", schema = schema
    )
  }
  ressources <- list(ressource("flux", schema_flux),
                     ressource("prelevements", schema_prelevements),
                     ressource("correspondance_ugf", schema_ugf))
  if (avec_sinistres) {
    r <- ressource("sinistres", schema_sinistres)
    r$exhaustif <- isTRUE(sinistres_exhaustif)
    if (!is.null(annees_observees)) r$annees_observees <- annees_observees
    ressources <- c(ressources, list(r))
  }
  list(
    name = "sommier-flux",
    title = paste0("Flux du registre 7 du sommier (contrat des flux ",
                   if (avec_sinistres) "1.1" else "1.0", ")"),
    profile = "tabular-data-package",
    resources = ressources,
    contrat = list(
      contrat_version = if (avec_sinistres) "1.1" else "1.0",
      producteur = paste("sommieR",
                         as.character(utils::packageVersion("sommieR"))),
      exporte_le = format(as.POSIXct(exporte_le, tz = "UTC"),
                          "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"),
      foret_id = foret_id,
      monnaie = "EUR",
      regime_tva = regime_tva,
      statut_foret = statut_foret,
      ugf_sans_lien = as.list(as.character(ugf_sans_lien))
    )
  )
}
