#' Lier une unite de gestion au projet de l'application
#'
#' Pose l'identifiant d'unite de gestion du projet (`ug_id`, `ug_1`,
#' `ug_2`...) sur une unite du sommier. L'export des flux
#' ([sommier_exporter_flux()]) le met alors dans `id_ugf`, ce qui donne une
#' seule cle d'unite de bout en bout ; `numero_affichage` reste le libelle.
#'
#' La liaison porte sur l'unite de gestion, pas sur le registre : aucune entree
#' n'est reecrite et aucune empreinte ne change. Elle se corrige en la
#' reposant. Un identifiant de projet ne designe qu'une unite active par foret.
#'
#' @param con Connexion DBI.
#' @param ug_uuid UUID de l'unite de gestion.
#' @param ug_id Identifiant de l'unite dans le projet (texte non vide).
#' @return Invisiblement, `ug_id`.
#'
#' @seealso [ug_lier_projet_depuis()]
#' @export
ug_lier_projet <- function(con, ug_uuid, ug_id) {
  ug_uuid <- valider_uuid(ug_uuid, "ug_uuid")
  ug_id <- valider_texte(ug_id, "ug_id")
  n <- DBI::dbExecute(
    con, "UPDATE ug SET ug_id_projet = $1 WHERE uuid = $2",
    params = list(ug_id, ug_uuid)
  )
  if (n != 1L) {
    stop("Unite de gestion inconnue : ", ug_uuid, ".", call. = FALSE)
  }
  invisible(ug_id)
}

#' Lier les unites d'une foret a celles d'un projet
#'
#' Lit le `ugs.json` d'un projet (colonnes `ug_id` et `label`) et lie chaque
#' unite active de la foret dont le `numero_affichage` est egal au `label`
#' (comparaison exacte, espaces de bord ignores) : [ug_lier_projet()]. Rien
#' n'est devine : une unite sans libelle correspondant, ou un libelle qui
#' designe plusieurs unites, reste non lie et figure dans le resultat.
#'
#' @param con Connexion DBI.
#' @param foret_id UUID de la foret.
#' @param ugs Chemin d'un `ugs.json`, d'un repertoire de projet qui le
#'   contient, ou data.frame avec `ug_id` et `label`.
#' @return Invisiblement, un data.frame `ug_uuid`, `numero_affichage`,
#'   `ug_id`, `statut` (`lie`, `sans_correspondance`, `ambigu`).
#'
#' @seealso [ug_lier_projet()]
#' @export
ug_lier_projet_depuis <- function(con, foret_id, ugs) {
  foret_id <- valider_uuid(foret_id, "foret_id")
  ugs <- ug_projet_lire(ugs)
  actives <- DBI::dbGetQuery(
    con,
    "SELECT uuid::text AS ug_uuid, numero_affichage FROM ug
      WHERE foret_id = $1 AND date_fin IS NULL ORDER BY numero_affichage",
    params = list(foret_id)
  )
  res <- data.frame(ug_uuid = actives$ug_uuid,
                    numero_affichage = actives$numero_affichage,
                    ug_id = NA_character_, statut = "sans_correspondance",
                    stringsAsFactors = FALSE)
  cles <- trimws(ugs$label)
  for (i in seq_len(nrow(res))) {
    k <- which(cles == trimws(res$numero_affichage[[i]]))
    if (length(k) == 1L) {
      res$ug_id[[i]] <- ugs$ug_id[[k]]
      res$statut[[i]] <- "lie"
    } else if (length(k) > 1L) {
      res$statut[[i]] <- "ambigu"
    }
  }
  # Deux unites du sommier ne peuvent pas porter le meme identifiant de projet.
  doubles <- res$ug_id[!is.na(res$ug_id)]
  doubles <- unique(doubles[duplicated(doubles)])
  res$statut[res$ug_id %in% doubles] <- "ambigu"
  res$ug_id[res$statut != "lie"] <- NA_character_
  for (i in which(res$statut == "lie")) {
    ug_lier_projet(con, res$ug_uuid[[i]], res$ug_id[[i]])
  }
  invisible(res)
}

# `ugs.json` : un fichier, ou le repertoire d'un projet qui le contient ; ou
# un data.frame deja lu.
ug_projet_lire <- function(ugs) {
  if (is.character(ugs) && length(ugs) == 1L && !is.na(ugs)) {
    if (dir.exists(ugs)) ugs <- file.path(ugs, "ugs.json")
    if (!file.exists(ugs)) {
      stop("`ugs.json` introuvable : ", ugs, ".", call. = FALSE)
    }
    ugs <- jsonlite::fromJSON(ugs, simplifyDataFrame = TRUE)
  }
  if (!is.data.frame(ugs) || !all(c("ug_id", "label") %in% names(ugs))) {
    stop("`ugs` doit porter les colonnes `ug_id` et `label`.", call. = FALSE)
  }
  ugs <- ugs[!is.na(ugs$ug_id) & nzchar(ugs$ug_id), c("ug_id", "label"),
             drop = FALSE]
  ugs$ug_id <- as.character(ugs$ug_id)
  ugs$label <- as.character(ugs$label)
  ugs
}
