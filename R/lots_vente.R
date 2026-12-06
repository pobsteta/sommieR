# Un lot (registre 5, `vente_id`) renvoie a une vente du registre 7 de la meme
# foret : deja inscrite, ou ecrite plus tot dans le meme lot d'entrees. Le
# lien se verifie a l'ecriture ; apres, le registre est en ajout seul.
verifier_ventes_des_lots <- function(con, foret_id, entrees) {
  for (i in seq_along(entrees)) {
    e <- entrees[[i]]
    vente <- if (identical(as.integer(e$registre), 5L)) e$payload$vente_id
    if (is.null(vente)) next
    avant <- Filter(function(x) identical(as.integer(x$registre), 7L) &&
                      identical(x$id, vente), entrees[seq_len(i - 1L)])
    if (length(avant) > 0L) next
    ok <- DBI::dbGetQuery(
      con,
      "SELECT 1 FROM entree_sommier
        WHERE id = $1 AND foret_id = $2 AND registre = 7",
      params = list(vente, foret_id))
    if (nrow(ok) == 0L) {
      stop("sommier_ajouter(): `vente_id` ", vente, " ne designe aucune ",
           "entree du registre 7 de cette foret.", call. = FALSE)
    }
  }
  invisible(NULL)
}
