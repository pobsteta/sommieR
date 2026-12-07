#' Lier une unite de gestion au projet de l'application
#'
#' Pose l'identifiant d'unite de gestion du projet (`ug_id`, `ug_1`,
#' `ug_2`...) sur une unite **active** du sommier. L'export des flux
#' ([sommier_exporter_flux()]) le met alors dans `id_ugf`, ce qui donne une
#' seule cle d'unite de bout en bout ; `numero_affichage` reste le libelle.
#'
#' La liaison porte sur l'unite de gestion, pas sur le registre : aucune entree
#' n'est reecrite et aucune empreinte ne change. Elle se corrige en la
#' reposant, et se defait avec `ug_id_projet = NA`. Un identifiant de projet ne
#' designe qu'une unite active par foret : le poser sur une seconde unite est
#' refuse.
#'
#' @param con Connexion DBI.
#' @param ug_uuid UUID de l'unite de gestion (active).
#' @param ug_id_projet Identifiant de l'unite dans le projet (texte non vide),
#'   ou `NA` pour defaire le lien.
#' @return Invisiblement, `ug_id_projet` (`NA_character_` si le lien est
#'   defait).
#'
#' @seealso [ug_lier_projet_depuis()]
#' @export
ug_lier_projet <- function(con, ug_uuid, ug_id_projet) {
  ug_uuid <- valider_uuid(ug_uuid, "ug_uuid")
  defaire <- length(ug_id_projet) == 1L && is.na(ug_id_projet)
  if (!defaire) ug_id_projet <- valider_texte(ug_id_projet, "ug_id_projet")
  ug <- DBI::dbGetQuery(
    con, "SELECT foret_id::text AS foret_id, date_fin IS NULL AS active
            FROM ug WHERE uuid = $1",
    params = list(ug_uuid)
  )
  if (nrow(ug) != 1L) {
    stop("Unite de gestion inconnue : ", ug_uuid, ".", call. = FALSE)
  }
  if (!isTRUE(ug$active[[1L]])) {
    stop("Unite de gestion cloturee : ", ug_uuid,
         " ; on ne lie qu'une unite active.", call. = FALSE)
  }
  if (!defaire) {
    autre <- DBI::dbGetQuery(
      con,
      "SELECT uuid::text AS uuid FROM ug
        WHERE foret_id = $1 AND ug_id_projet = $2 AND date_fin IS NULL
          AND uuid <> $3",
      params = list(ug$foret_id[[1L]], ug_id_projet, ug_uuid)
    )
    if (nrow(autre)) {
      stop("L'identifiant de projet `", ug_id_projet, "` est deja porte par ",
           "l'unite active ", autre$uuid[[1L]], ".", call. = FALSE)
    }
  }
  DBI::dbExecute(
    con, "UPDATE ug SET ug_id_projet = $1 WHERE uuid = $2",
    params = list(if (defaire) NA_character_ else ug_id_projet, ug_uuid)
  )
  invisible(if (defaire) NA_character_ else ug_id_projet)
}

#' Lier les unites d'une foret a celles d'un projet
#'
#' Lit le `ugs.json` d'un projet (colonne `ug_id`, plus la colonne
#' d'appariement) et lie chaque unite active de la foret dont le
#' `numero_affichage` est egal a la valeur de cette colonne (comparaison
#' exacte, espaces de bord ignores). Rien n'est devine : une unite sans valeur
#' correspondante, ou une valeur qui designe plusieurs unites, reste non liee.
#'
#' **Colonne d'appariement.** Par defaut `onf_parcelle` si elle existe et
#' n'est pas vide dans `ugs.json` (le numero de parcelle ONF, comme
#' `numero_affichage`), sinon `label`. Le rapport dit la colonne employee
#' (attribut `colonne`).
#'
#' **Relier de nouveau remplace tout.** Le tout se fait dans une transaction :
#' les liens des unites actives de la foret sont d'abord retires, puis reposes
#' d'apres ce `ugs.json` (un echange `ug_1` / `ug_2` passe donc sans heurter
#' l'unicite). Une unite qui avait un lien et n'en retrouve pas (renumerotation,
#' disparition) est rapportee `lien_retire` avec son ancien `ug_id` : elle
#' retombe dans `contrat$ugf_sans_lien` a l'export, l'ecart reste visible.
#' Aucune entree du registre n'est touchee.
#'
#' @param con Connexion DBI.
#' @param foret_id UUID de la foret.
#' @param ugs Chemin d'un `ugs.json`, d'un repertoire de projet qui le
#'   contient, ou data.frame avec `ug_id` et la colonne d'appariement.
#' @param colonne Colonne d'appariement (defaut : voir details).
#' @return Invisiblement, un data.frame `ug_uuid`, `numero_affichage`,
#'   `ug_id`, `ancien_ug_id`, `statut` (`lie`, `sans_correspondance`,
#'   `ambigu`, `lien_retire`), avec l'attribut `colonne`.
#'
#' @seealso [ug_lier_projet()]
#' @export
ug_lier_projet_depuis <- function(con, foret_id, ugs, colonne = NULL) {
  foret_id <- valider_uuid(foret_id, "foret_id")
  ugs <- ug_projet_lire(ugs)
  colonne <- ug_projet_colonne(ugs, colonne)
  cles <- trimws(as.character(ugs[[colonne]]))

  DBI::dbWithTransaction(con, {
    actives <- DBI::dbGetQuery(
      con,
      "SELECT uuid::text AS ug_uuid, numero_affichage,
              ug_id_projet AS ancien_ug_id
         FROM ug WHERE foret_id = $1 AND date_fin IS NULL
        ORDER BY numero_affichage",
      params = list(foret_id)
    )
    res <- data.frame(ug_uuid = actives$ug_uuid,
                      numero_affichage = actives$numero_affichage,
                      ug_id = NA_character_,
                      ancien_ug_id = actives$ancien_ug_id,
                      statut = "sans_correspondance",
                      stringsAsFactors = FALSE)
    for (i in seq_len(nrow(res))) {
      k <- which(cles == trimws(res$numero_affichage[[i]]))
      if (length(k) == 1L) {
        res$ug_id[[i]] <- ugs$ug_id[[k]]
        res$statut[[i]] <- "lie"
      } else if (length(k) > 1L) {
        res$statut[[i]] <- "ambigu"
      }
    }
    # Un meme identifiant de projet ne peut aller qu'a une seule unite.
    doubles <- res$ug_id[!is.na(res$ug_id)]
    doubles <- unique(doubles[duplicated(doubles)])
    res$statut[res$ug_id %in% doubles] <- "ambigu"
    res$ug_id[res$statut != "lie"] <- NA_character_

    # Retrait d'abord, pose ensuite : un echange de numeros ne heurte pas
    # l'index unique, et un lien perime ne survit pas.
    DBI::dbExecute(
      con,
      "UPDATE ug SET ug_id_projet = NULL
        WHERE foret_id = $1 AND date_fin IS NULL AND ug_id_projet IS NOT NULL",
      params = list(foret_id)
    )
    for (i in which(res$statut == "lie")) {
      DBI::dbExecute(
        con, "UPDATE ug SET ug_id_projet = $1 WHERE uuid = $2",
        params = list(res$ug_id[[i]], res$ug_uuid[[i]])
      )
    }
    retire <- res$statut != "lie" & !is.na(res$ancien_ug_id)
    res$statut[retire] <- "lien_retire"
  })
  attr(res, "colonne") <- colonne
  invisible(res)
}

# `ugs.json` : un fichier, ou le repertoire d'un projet qui le contient ; ou
# un data.frame deja lu. Toutes les colonnes sont gardees (appariement).
ug_projet_lire <- function(ugs) {
  if (is.character(ugs) && length(ugs) == 1L && !is.na(ugs)) {
    if (dir.exists(ugs)) ugs <- file.path(ugs, "ugs.json")
    if (!file.exists(ugs)) {
      stop("`ugs.json` introuvable : ", ugs, ".", call. = FALSE)
    }
    ugs <- jsonlite::fromJSON(ugs, simplifyDataFrame = TRUE)
  }
  if (!is.data.frame(ugs) || !"ug_id" %in% names(ugs)) {
    stop("`ugs` doit porter la colonne `ug_id`.", call. = FALSE)
  }
  ugs <- ugs[!is.na(ugs$ug_id) & nzchar(as.character(ugs$ug_id)), ,
             drop = FALSE]
  ugs$ug_id <- as.character(ugs$ug_id)
  ugs
}

# Colonne d'appariement : celle demandee, sinon `onf_parcelle` si elle porte
# au moins une valeur, sinon `label`.
ug_projet_colonne <- function(ugs, colonne = NULL) {
  if (!is.null(colonne)) {
    if (!is.character(colonne) || length(colonne) != 1L ||
        !colonne %in% names(ugs)) {
      stop("`colonne` doit nommer une colonne de `ugs.json` (",
           paste(names(ugs), collapse = ", "), ").", call. = FALSE)
    }
    return(colonne)
  }
  if ("onf_parcelle" %in% names(ugs)) {
    v <- trimws(as.character(ugs$onf_parcelle))
    if (any(!is.na(v) & nzchar(v))) return("onf_parcelle")
  }
  if (!"label" %in% names(ugs)) {
    stop("`ugs` doit porter `label` ou `onf_parcelle` pour l'appariement.",
         call. = FALSE)
  }
  "label"
}
