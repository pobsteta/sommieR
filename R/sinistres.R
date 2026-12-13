#' Alea d'un sinistre
#'
#' Les quatre alea du contrat des flux 1.1 (`sinistres.csv`, colonne `alea`).
#'
#' @export
SOMMIER_ALEAS_SINISTRE <- c("incendie", "tempete", "secheresse_sanitaire",
                            "autre")

# Alea dont la perte est dite exceptionnelle (catastrophique) par defaut
# (D46 : tempete, incendie, crise de scolytes = secheresse_sanitaire).
SOMMIER_ALEAS_SINISTRE_EXCEPTIONNELS <- c("incendie", "tempete",
                                          "secheresse_sanitaire")

#' Modes de vente du bois sinistre
#' @export
SOMMIER_MODES_VENTE_SINISTRE <- c("sur_pied", "faconne")

#' Payload du registre 8 - sinistre
#'
#' @description
#' Un sinistre subi par la foret (tempete, incendie, secheresse et
#' sanitaire...), enregistre pour le calage du risque du bilan « Valeur &
#' risque » de nemeton. C'est une entree du registre 8 (evenements) : elle a
#' les memes garanties que les autres (ajout seul, chaine de hachages,
#' correction par une **nouvelle entree** portant `corrige_id`, jamais
#' d'effacement). La date du sinistre est la `date_evenement` de
#' [sommier_entree()] ; l'exercice est son annee.
#'
#' @details
#' **Identifiant.** Il n'y a pas de numero a saisir : l'`id_sinistre` du
#' contrat est l'`id` de l'entree, et `corrige_id` du contrat est le
#' `corrige_id` de l'entree. Une correction remplace l'entree d'origine ; une
#' entree ne se corrige qu'une fois (la derniere version corrige la
#' precedente).
#'
#' **Rattachement.** Sans `ug_uuid` dans [sommier_entree()], le sinistre
#' concerne la foret entiere ; avec, une unite de gestion de cette foret.
#'
#' @param alea L'un de [SOMMIER_ALEAS_SINISTRE].
#' @param volume_sinistre_m3 Volume sinistre, en m3 (positif ou nul).
#' @param exceptionnel `TRUE` pour une perte catastrophique, `FALSE` pour une
#'   perte naturelle. Par defaut (`NULL`), selon la decision D46 de la spec
#'   du lot 3 : `TRUE` pour `tempete`, `incendie` et `secheresse_sanitaire`
#'   (qui couvre les crises de scolytes), `FALSE` pour `autre`. Le
#'   gestionnaire peut forcer l'une ou l'autre valeur ; la valeur retenue
#'   est ecrite dans l'entree.
#' @param id_evenement Identifiant libre qui regroupe une crise sur plusieurs
#'   exercices (facultatif).
#' @param essence Essence (facultatif), en texte libre : l'export la traduit
#'   en code a quatre lettres quand le referentiel la connait
#'   ([sommier_essences()]).
#' @param surface_ha Surface sinistree, en hectares (facultatif).
#' @param volume_recupere_m3 Volume recupere, en m3 (facultatif, entre 0 et
#'   `volume_sinistre_m3`).
#' @param mode_vente L'un de [SOMMIER_MODES_VENTE_SINISTRE] (facultatif).
#' @param valeur_recuperee_eur Valeur du bois recupere, en euros HT
#'   (facultatif).
#' @param indemnite_assurance_eur Indemnite d'assurance, en euros HT
#'   (facultatif).
#' @param id_flux `id` de l'entree du registre 7 qui porte la vente du bois
#'   sinistre (facultatif). [sommier_ajouter()] verifie qu'elle existe, dans
#'   la meme foret.
#' @param commentaire Commentaire libre (facultatif).
#'
#' @return Une liste nommee, prete a etre passee a [sommier_entree()]
#'   (`registre = 8`).
#'
#' @seealso [sommier_exporter_flux()]
#'
#' @examples
#' registre8_sinistre(
#'   alea = "tempete", volume_sinistre_m3 = 850,
#'   id_evenement = "lothar-1999", essence = "PIAB", surface_ha = 12
#' )
#' # une tempete est exceptionnelle par defaut ; on peut le forcer
#' registre8_sinistre("tempete", 40, exceptionnel = FALSE)
#'
#' @export
registre8_sinistre <- function(alea,
                               volume_sinistre_m3,
                               exceptionnel = NULL,
                               id_evenement = NULL,
                               essence = NULL,
                               surface_ha = NULL,
                               volume_recupere_m3 = NULL,
                               mode_vente = NULL,
                               valeur_recuperee_eur = NULL,
                               indemnite_assurance_eur = NULL,
                               id_flux = NULL,
                               commentaire = NULL) {
  alea <- valider_choix(alea, "alea", SOMMIER_ALEAS_SINISTRE)
  if (is.null(exceptionnel)) {
    exceptionnel <- alea %in% SOMMIER_ALEAS_SINISTRE_EXCEPTIONNELS
  } else if (!is.logical(exceptionnel) || length(exceptionnel) != 1L ||
             is.na(exceptionnel)) {
    stop("`exceptionnel` doit valoir TRUE, FALSE ou NULL.", call. = FALSE)
  }
  volume <- valider_nombre(volume_sinistre_m3, "volume_sinistre_m3", min = 0)
  compacter(list(
    type_entree             = "sinistre",
    id_evenement            = si_present(id_evenement, valider_texte,
                                         "id_evenement"),
    alea                    = alea,
    exceptionnel            = exceptionnel,
    essence                 = si_present(essence, valider_texte, "essence"),
    surface_ha              = si_present(surface_ha, valider_nombre,
                                         "surface_ha", min = 0),
    volume_sinistre_m3      = volume,
    volume_recupere_m3      = si_present(volume_recupere_m3, valider_nombre,
                                         "volume_recupere_m3", min = 0,
                                         max = volume),
    mode_vente              = si_present(mode_vente, valider_choix,
                                         "mode_vente",
                                         choix = SOMMIER_MODES_VENTE_SINISTRE),
    valeur_recuperee_eur    = si_present(valeur_recuperee_eur, valider_nombre,
                                         "valeur_recuperee_eur", min = 0),
    indemnite_assurance_eur = si_present(indemnite_assurance_eur,
                                         valider_nombre,
                                         "indemnite_assurance_eur", min = 0),
    id_flux                 = si_present(id_flux, valider_uuid, "id_flux"),
    commentaire             = si_present(commentaire, valider_texte,
                                         "commentaire")
  ))
}

# A l'ecriture : (1) `id_flux` renvoie a une entree du registre 7 de la meme
# foret (deja inscrite, ou ecrite plus tot dans le meme lot) ; (2) la
# correction ne passe pas d'un type a l'autre : un sinistre ne corrige qu'un
# sinistre, et aucune entree qui n'est pas un sinistre n'en corrige un (sinon
# le sinistre sortirait de la vue courante en restant dans `sinistres.csv`).
# Le lien se verifie a l'ecriture ; apres, le registre est en ajout seul.
verifier_sinistres <- function(con, foret_id, entrees) {
  est_sinistre <- function(e) {
    identical(as.integer(e$registre), 8L) &&
      identical(e$payload$type_entree, "sinistre")
  }
  for (i in seq_along(entrees)) {
    e <- entrees[[i]]
    sin <- est_sinistre(e)
    flux <- if (sin) e$payload$id_flux
    if (!is.null(flux)) {
      cour <- version_courante(con, foret_id, flux, entrees[seq_len(i - 1L)])
      if (is.null(cour) || !identical(cour$registre, 7L)) {
        stop("sommier_ajouter(): `id_flux` ", flux, " ne designe aucune ",
             "entree du registre 7 de cette foret.", call. = FALSE)
      }
    }
    cible <- e$corrige_id
    if (is.null(cible) || is.na(cible) || !nzchar(cible)) next
    avant <- Filter(function(x) identical(x$id, cible),
                    entrees[seq_len(i - 1L)])
    if (length(avant)) {
      existe <- TRUE
      cible_sin <- est_sinistre(avant[[1L]])
    } else {
      r <- DBI::dbGetQuery(
        con,
        "SELECT registre, payload ->> 'type_entree' AS type_entree
           FROM entree_sommier WHERE id = $1 AND foret_id = $2",
        params = list(cible, foret_id))
      existe <- nrow(r) == 1L
      cible_sin <- existe && identical(as.integer(r$registre[[1L]]), 8L) &&
        identical(r$type_entree[[1L]], "sinistre")
    }
    if (sin && !cible_sin) {
      stop("sommier_ajouter(): un sinistre ne corrige qu'un sinistre de ",
           "cette foret (`corrige_id` ", cible, ").", call. = FALSE)
    }
    if (!sin && cible_sin) {
      stop("sommier_ajouter(): seule une entree `sinistre` peut corriger un ",
           "sinistre (`corrige_id` ", cible, ").", call. = FALSE)
    }
  }
  invisible(NULL)
}
