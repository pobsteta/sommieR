# Postes dont un lot peut etre le detail : les sorties de bois du contrat 1.0
# (revision 4, § 7). Un lot vers une depense n'a pas de sens.
POSTES_AVEC_LOTS <- c("bois_sur_pied", "bois_faconnes", "bois_delivres")

# Un lot (registre 5, `vente_id`) renvoie a une vente du registre 7 de la meme
# foret, dont le poste est une sortie de bois : deja inscrite, ou ecrite plus
# tot dans le meme lot d'entrees. Le lien se verifie a l'ecriture ; apres, le
# registre est en ajout seul.
verifier_ventes_des_lots <- function(con, foret_id, entrees) {
  for (i in seq_along(entrees)) {
    e <- entrees[[i]]
    vente <- if (identical(as.integer(e$registre), 5L)) e$payload$vente_id
    if (is.null(vente)) next
    avant <- Filter(function(x) identical(as.integer(x$registre), 7L) &&
                      identical(x$id, vente), entrees[seq_len(i - 1L)])
    if (length(avant) > 0L) {
      poste <- avant[[1L]]$payload$poste
    } else {
      ok <- DBI::dbGetQuery(
        con,
        "SELECT payload ->> 'poste' AS poste FROM entree_sommier
          WHERE id = $1 AND foret_id = $2 AND registre = 7",
        params = list(vente, foret_id))
      if (nrow(ok) == 0L) {
        stop("sommier_ajouter(): `vente_id` ", vente, " ne designe aucune ",
             "entree du registre 7 de cette foret.", call. = FALSE)
      }
      poste <- ok$poste[[1L]]
    }
    if (!poste %in% POSTES_AVEC_LOTS) {
      stop("sommier_ajouter(): `vente_id` ", vente, " vise le poste `", poste,
           "` : un lot ne detaille qu'une vente (",
           paste(POSTES_AVEC_LOTS, collapse = ", "), ").", call. = FALSE)
    }
  }
  invisible(NULL)
}
