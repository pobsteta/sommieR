# Postes dont un lot peut etre le detail : les sorties de bois du contrat 1.0
# (revision 4, § 7). Un lot vers une depense n'a pas de sens.
POSTES_AVEC_LOTS <- c("bois_sur_pied", "bois_faconnes", "bois_delivres")

# Version courante d'une entree : celle qui la remplace (`corrige_id`), de
# proche en proche. `avant` : les entrees du meme lot d'ecriture, deja
# passees. Rend list(id, poste, registre) de la derniere version, ou NULL si
# `id` ne designe rien dans cette foret.
version_courante <- function(con, foret_id, id, avant = list()) {
  poste_de <- function(x) x$payload$poste
  courant <- NULL
  vus <- character()
  repeat {
    vus <- c(vus, id)
    local <- Filter(function(x) identical(x$id, id), avant)
    if (length(local) > 0L) {
      courant <- list(id = id, registre = as.integer(local[[1L]]$registre),
                      poste = poste_de(local[[1L]]))
    } else {
      ok <- DBI::dbGetQuery(
        con,
        "SELECT registre, payload ->> 'poste' AS poste FROM entree_sommier
          WHERE id = $1 AND foret_id = $2",
        params = list(id, foret_id))
      if (nrow(ok) == 0L) {
        return(courant)
      }
      courant <- list(id = id, registre = as.integer(ok$registre[[1L]]),
                      poste = ok$poste[[1L]])
    }
    suiv <- Filter(function(x) identical(x$corrige_id, id), avant)
    if (length(suiv) > 0L) {
      suivant <- suiv[[1L]]$id
    } else {
      s <- DBI::dbGetQuery(
        con,
        "SELECT id::text AS id FROM entree_sommier
          WHERE corrige_id = $1 AND foret_id = $2 ORDER BY seq LIMIT 1",
        params = list(id, foret_id))
      if (nrow(s) == 0L) {
        return(courant)
      }
      suivant <- s$id[[1L]]
    }
    if (suivant %in% vus) {
      return(courant)
    }
    id <- suivant
  }
}

# Un lot (registre 5, `vente_id`) renvoie a une vente du registre 7 de la meme
# foret, dont le poste est une sortie de bois : deja inscrite, ou ecrite plus
# tot dans le meme lot d'entrees. Le poste se lit sur la **version courante**
# de la vente (chaine `corrige_id`), pas sur l'entree d'origine : une vente
# corrigee en depense ne peut plus recevoir de lot. Le lien se verifie a
# l'ecriture ; apres, le registre est en ajout seul.
verifier_ventes_des_lots <- function(con, foret_id, entrees) {
  for (i in seq_along(entrees)) {
    e <- entrees[[i]]
    vente <- if (identical(as.integer(e$registre), 5L)) e$payload$vente_id
    if (is.null(vente)) next
    cour <- version_courante(con, foret_id, vente, entrees[seq_len(i - 1L)])
    if (is.null(cour) || !identical(cour$registre, 7L)) {
      stop("sommier_ajouter(): `vente_id` ", vente, " ne designe aucune ",
           "entree du registre 7 de cette foret.", call. = FALSE)
    }
    poste <- cour$poste
    if (is.null(poste) || is.na(poste) || !nzchar(poste)) {
      stop("sommier_ajouter(): `vente_id` ", vente, " : la version courante ",
           "de la vente (", cour$id, ") n'a pas de poste ; un lot ne ",
           "detaille qu'une vente (", paste(POSTES_AVEC_LOTS, collapse = ", "),
           ").", call. = FALSE)
    }
    if (!poste %in% POSTES_AVEC_LOTS) {
      stop("sommier_ajouter(): `vente_id` ", vente, " vise le poste `", poste,
           "`", if (!identical(cour$id, vente)) {
             paste0(" (version courante ", cour$id, ", la vente a ete corrigee)")
           }, " : un lot ne detaille qu'une vente (",
           paste(POSTES_AVEC_LOTS, collapse = ", "), ").", call. = FALSE)
    }
  }
  invisible(NULL)
}

# L'unite de gestion d'une entree appartient a la foret de l'entree : sur les
# registres mixtes (2, 3, 5 a 9), un `ug_uuid` d'une autre foret est refuse.
verifier_ug_des_entrees <- function(con, foret_id, entrees) {
  for (e in entrees) {
    ug <- e$ug_uuid
    if (is.null(ug) || is.na(ug) || !nzchar(ug)) next
    ok <- DBI::dbGetQuery(
      con, "SELECT 1 FROM ug WHERE uuid = $1 AND foret_id = $2",
      params = list(ug, foret_id))
    if (nrow(ok) == 0L) {
      stop("sommier_ajouter(): `ug_uuid` ", ug, " (registre ", e$registre,
           ") n'appartient pas a la foret ", foret_id, " : une unite de ",
           "gestion d'une autre foret (ou inconnue) est refusee.",
           call. = FALSE)
    }
  }
  invisible(NULL)
}

# Une entree ne se corrige qu'une fois ; on corrige la derniere version. Une
# deuxieme correction de la meme entree (deja inscrite, ou plus haut dans le
# meme lot) est refusee : le lecteur ne saurait pas laquelle fait foi.
verifier_corrections_uniques <- function(con, foret_id, entrees) {
  vus <- character()
  for (e in entrees) {
    cible <- e$corrige_id
    if (is.null(cible) || is.na(cible) || !nzchar(cible)) next
    deja <- DBI::dbGetQuery(
      con,
      "SELECT id::text AS id FROM entree_sommier
        WHERE corrige_id = $1 AND foret_id = $2 LIMIT 1",
      params = list(cible, foret_id))
    if (nrow(deja) > 0L || cible %in% vus) {
      stop("sommier_ajouter(): l'entree ", cible, " est deja corrigee",
           if (nrow(deja) > 0L) paste0(" par ", deja$id[[1L]]), " : une ",
           "entree ne se corrige qu'une fois, corriger la derniere version.",
           call. = FALSE)
    }
    vus <- c(vus, cible)
  }
  invisible(NULL)
}
