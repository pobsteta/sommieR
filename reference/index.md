# Package index

## Écrire et lire le sommier

Le cycle de vie d’une entrée : construction, chaînage, écriture,
relecture.

- [`sommier_entree()`](https://pobsteta.github.io/sommieR/reference/sommier_entree.md)
  : Construction d'une entree de sommier
- [`sommier_ajouter()`](https://pobsteta.github.io/sommieR/reference/sommier_ajouter.md)
  : Ecriture d'entrees dans le sommier
- [`sommier_lire()`](https://pobsteta.github.io/sommieR/reference/sommier_lire.md)
  : Lecture des entrees d'un sommier
- [`sommier_chainer()`](https://pobsteta.github.io/sommieR/reference/sommier_chainer.md)
  : Chainage d'une suite d'entrees hors base
- [`entrees_en_data_frame()`](https://pobsteta.github.io/sommieR/reference/entrees_en_data_frame.md)
  : Conversion d'entrees en data.frame

## Registres

Les neuf registres du sommier unifié et les constructeurs de payload des
registres ouverts à l’écriture.

- [`SOMMIER_REGISTRES`](https://pobsteta.github.io/sommieR/reference/SOMMIER_REGISTRES.md)
  : Les neuf registres du sommier unifie
- [`SOMMIER_REGISTRES_OUVERTS`](https://pobsteta.github.io/sommieR/reference/SOMMIER_REGISTRES_OUVERTS.md)
  : Registres ouverts a l'ecriture dans cette version
- [`SOMMIER_SCHEMA_VERSIONS`](https://pobsteta.github.io/sommieR/reference/SOMMIER_SCHEMA_VERSIONS.md)
  : Versions de schema des payloads
- [`valider_payload()`](https://pobsteta.github.io/sommieR/reference/valider_payload.md)
  : Validation d'un payload selon son registre

## Registre 1 — validations

Imprimé A10 : visas annuels, arrêtés, délibérations, agréments.

- [`registre1_validation()`](https://pobsteta.github.io/sommieR/reference/registre1_validation.md)
  : Payload du registre 1 - validations
- [`SOMMIER_TYPES_VALIDATION`](https://pobsteta.github.io/sommieR/reference/SOMMIER_TYPES_VALIDATION.md)
  : Types d'acte du registre 1
- [`SOMMIER_AUTORITES`](https://pobsteta.github.io/sommieR/reference/SOMMIER_AUTORITES.md)
  : Autorites de validation

## Registre 2 — foncier et limites

Imprimé A40 : délimitation, bornage, acquisitions, servitudes.

- [`registre2_foncier()`](https://pobsteta.github.io/sommieR/reference/registre2_foncier.md)
  : Payload du registre 2 - foncier et limites (imprime A40)
- [`SOMMIER_TYPES_FONCIER`](https://pobsteta.github.io/sommieR/reference/SOMMIER_TYPES_FONCIER.md)
  : Types d'entree du registre 2 (foncier et limites)
- [`SOMMIER_ETATS_LIMITE`](https://pobsteta.github.io/sommieR/reference/SOMMIER_ETATS_LIMITE.md)
  : Etats constates d'un element de limite
- [`SOMMIER_ETATS_PAR_FORME`](https://pobsteta.github.io/sommieR/reference/SOMMIER_ETATS_PAR_FORME.md)
  : Etats d'un element de limite, selon sa forme

## Registre 3 — droits et concessions

Imprimé A50C, et l’affouage propre à la forêt communale.

- [`registre3_droit()`](https://pobsteta.github.io/sommieR/reference/registre3_droit.md)
  : Payload du registre 3 - droits et concessions (imprime A50C)
- [`registre3_affouage()`](https://pobsteta.github.io/sommieR/reference/registre3_affouage.md)
  : Payload du registre 3 - affouage
- [`SOMMIER_TYPES_DROIT`](https://pobsteta.github.io/sommieR/reference/SOMMIER_TYPES_DROIT.md)
  : Types d'entree du registre 3 (droits et concessions)

## Registre 4 — infrastructures

Imprimés A50D et A50D bis, ouvrages DFCI compris.

- [`registre4_voirie()`](https://pobsteta.github.io/sommieR/reference/registre4_voirie.md)
  : Payload du registre 4 - voirie forestiere (imprimes A50D et A50D
  bis)
- [`registre4_equipement()`](https://pobsteta.github.io/sommieR/reference/registre4_equipement.md)
  : Payload du registre 4 - equipement ou ouvrage DFCI
- [`sommier_densite_voirie()`](https://pobsteta.github.io/sommieR/reference/sommier_densite_voirie.md)
  : Densite de la voirie forestiere (imprime A50D)
- [`SOMMIER_TYPES_INFRASTRUCTURE`](https://pobsteta.github.io/sommieR/reference/SOMMIER_TYPES_INFRASTRUCTURE.md)
  : Types d'entree du registre 4 (infrastructures)
- [`SOMMIER_REVETEMENTS`](https://pobsteta.github.io/sommieR/reference/SOMMIER_REVETEMENTS.md)
  : Natures de revetement de la voirie forestiere (imprime A50D)
- [`SOMMIER_USAGES_VOIRIE`](https://pobsteta.github.io/sommieR/reference/SOMMIER_USAGES_VOIRIE.md)
  : Usages de la voirie forestiere (imprime A50D bis)

## Registre 5 — coupes et récoltes

Imprimés A50E, A50F et A50I.

- [`registre5_coupe()`](https://pobsteta.github.io/sommieR/reference/registre5_coupe.md)
  : Payload du registre 5 - coupes et recoltes
- [`SOMMIER_TYPES_COUPE`](https://pobsteta.github.io/sommieR/reference/SOMMIER_TYPES_COUPE.md)
  : Types d'entree du registre 5 (coupes et recoltes)
- [`SOMMIER_TYPES_MARTELES`](https://pobsteta.github.io/sommieR/reference/SOMMIER_TYPES_MARTELES.md)
  : Types d'entree imputables a la balance de possibilite

## Registre 6 — travaux

Imprimés A50J, A50J bis et A50H : l’intervention codée et localisée, et
le suivi des plantations sur placettes permanentes.

- [`registre6_travaux()`](https://pobsteta.github.io/sommieR/reference/registre6_travaux.md)
  : Payload du registre 6 - travaux
- [`registre6_placette()`](https://pobsteta.github.io/sommieR/reference/registre6_placette.md)
  : Payload du registre 6 - placette de suivi
- [`registre6_controle()`](https://pobsteta.github.io/sommieR/reference/registre6_controle.md)
  : Payload du registre 6 - controle d'une placette
- [`registre6_plant()`](https://pobsteta.github.io/sommieR/reference/registre6_plant.md)
  : Payload du registre 6 - plant pointe
- [`sommier_pointer_plant()`](https://pobsteta.github.io/sommieR/reference/sommier_pointer_plant.md)
  : Pointer un plant
- [`registre6_depuis_payload()`](https://pobsteta.github.io/sommieR/reference/registre6_depuis_payload.md)
  : Relecture d'un payload du registre 6
- [`sommier_installer_placette()`](https://pobsteta.github.io/sommieR/reference/sommier_installer_placette.md)
  : Installer une placette de suivi
- [`sommier_controler_placette()`](https://pobsteta.github.io/sommieR/reference/sommier_controler_placette.md)
  : Controler une placette de suivi
- [`sommier_suivi_plantations()`](https://pobsteta.github.io/sommieR/reference/sommier_suivi_plantations.md)
  : Suivi des plantations
- [`sommier_bilan_travaux()`](https://pobsteta.github.io/sommieR/reference/sommier_bilan_travaux.md)
  : Bilan des travaux : cout a l'hectare et ecart au prevu
- [`sommier_actions_realisees()`](https://pobsteta.github.io/sommieR/reference/sommier_actions_realisees.md)
  : Le realise des travaux, rendu au plan d'action de nemetonshiny
- [`sommier_lire_programme_travaux()`](https://pobsteta.github.io/sommieR/reference/sommier_lire_programme_travaux.md)
  : Lire le programme de travaux de nemetonshiny
- [`SOMMIER_SEUIL_REPRISE_PCT`](https://pobsteta.github.io/sommieR/reference/SOMMIER_SEUIL_REPRISE_PCT.md)
  : Seuil de reprise d'une plantation
- [`sommier_projet_qfield_travaux()`](https://pobsteta.github.io/sommieR/reference/sommier_projet_qfield_travaux.md)
  : Projet QField pour les travaux et le suivi des plantations
- [`sommier_importer_qfield_travaux()`](https://pobsteta.github.io/sommieR/reference/sommier_importer_qfield_travaux.md)
  : Import d'une tournee de travaux et de suivi des plantations
- [`SOMMIER_CODES_TRAVAUX`](https://pobsteta.github.io/sommieR/reference/SOMMIER_CODES_TRAVAUX.md)
  : Codes des travaux sylvicoles
- [`SOMMIER_TYPES_TRAVAUX`](https://pobsteta.github.io/sommieR/reference/SOMMIER_TYPES_TRAVAUX.md)
  : Types d'entree du registre 6
- [`SOMMIER_ETATS_PLANT`](https://pobsteta.github.io/sommieR/reference/SOMMIER_ETATS_PLANT.md)
  : Etats d'un plant a un controle
- [`SOMMIER_METHODES_POINTAGE`](https://pobsteta.github.io/sommieR/reference/SOMMIER_METHODES_POINTAGE.md)
  : Methodes de pointage d'un plant
- [`SOMMIER_GROUPES_CAUSE_PLANT`](https://pobsteta.github.io/sommieR/reference/SOMMIER_GROUPES_CAUSE_PLANT.md)
  : Groupes de causes d'une atteinte ou d'une mort de plant
- [`SOMMIER_EXECUTIONS_TRAVAUX`](https://pobsteta.github.io/sommieR/reference/SOMMIER_EXECUTIONS_TRAVAUX.md)
  : Modes d'execution des travaux
- [`SOMMIER_PREVUS_TRAVAUX`](https://pobsteta.github.io/sommieR/reference/SOMMIER_PREVUS_TRAVAUX.md)
  : Travaux prevus, reportes ou non prevus
- [`SOMMIER_CONCURRENCES`](https://pobsteta.github.io/sommieR/reference/SOMMIER_CONCURRENCES.md)
  : Niveaux de concurrence d'une plantation
- [`SOMMIER_DEFINITIONS_CONCURRENCE`](https://pobsteta.github.io/sommieR/reference/SOMMIER_DEFINITIONS_CONCURRENCE.md)
  : Definition de terrain des niveaux de concurrence
- [`sommier_niveau_concurrence()`](https://pobsteta.github.io/sommieR/reference/sommier_niveau_concurrence.md)
  : Niveau de concurrence d'une placette, depuis les plants

## Registre 7 — comptabilité

Imprimé A50G, budget prévisionnel et bilan financier.

- [`registre7_ecriture()`](https://pobsteta.github.io/sommieR/reference/registre7_ecriture.md)
  : Payload du registre 7 - comptabilite
- [`SOMMIER_POSTES_COMPTABLES`](https://pobsteta.github.io/sommieR/reference/SOMMIER_POSTES_COMPTABLES.md)
  : Postes comptables du registre 7 (imprime A50G)
- [`SOMMIER_DISPOSITIFS_FISCAUX`](https://pobsteta.github.io/sommieR/reference/SOMMIER_DISPOSITIFS_FISCAUX.md)
  : Dispositifs fiscaux de la foret privee
- [`budget_definir()`](https://pobsteta.github.io/sommieR/reference/budget_definir.md)
  : Fixation du budget previsionnel
- [`sommier_bilan_financier()`](https://pobsteta.github.io/sommieR/reference/sommier_bilan_financier.md)
  : Bilan financier (imprime A50G)
- [`sommier_exporter_flux()`](https://pobsteta.github.io/sommieR/reference/sommier_exporter_flux.md)
  : Export du paquet de flux vers nemeton (contrat 1.0 ou 1.1)
- [`sommier_execution_budgetaire()`](https://pobsteta.github.io/sommieR/reference/sommier_execution_budgetaire.md)
  : Execution budgetaire

## Registre 8 — évènements et faune

Imprimés A50K et A50L, équilibre forêt-gibier, et détections issues de
la télédétection.

- [`registre8_phenomene()`](https://pobsteta.github.io/sommieR/reference/registre8_phenomene.md)
  : Payload du registre 8 - phenomene (imprime A50K)
- [`registre8_tableau_chasse()`](https://pobsteta.github.io/sommieR/reference/registre8_tableau_chasse.md)
  : Payload du registre 8 - tableau de chasse (imprime A50L)
- [`registre8_equilibre_gibier()`](https://pobsteta.github.io/sommieR/reference/registre8_equilibre_gibier.md)
  : Payload du registre 8 - equilibre foret-gibier
- [`registre8_detection()`](https://pobsteta.github.io/sommieR/reference/registre8_detection.md)
  : Payload du registre 8 - detection par teledetection
- [`registre8_sinistre()`](https://pobsteta.github.io/sommieR/reference/registre8_sinistre.md)
  : Payload du registre 8 - sinistre
- [`SOMMIER_ALEAS_SINISTRE`](https://pobsteta.github.io/sommieR/reference/SOMMIER_ALEAS_SINISTRE.md)
  : Alea d'un sinistre
- [`SOMMIER_MODES_VENTE_SINISTRE`](https://pobsteta.github.io/sommieR/reference/SOMMIER_MODES_VENTE_SINISTRE.md)
  : Modes de vente du bois sinistre
- [`registre8_suite_detection()`](https://pobsteta.github.io/sommieR/reference/registre8_suite_detection.md)
  : Payload du registre 8 - suite donnee a une detection
- [`SOMMIER_TYPES_EVENEMENT`](https://pobsteta.github.io/sommieR/reference/SOMMIER_TYPES_EVENEMENT.md)
  : Types d'entree du registre 8
- [`SOMMIER_NATURES_PHENOMENE`](https://pobsteta.github.io/sommieR/reference/SOMMIER_NATURES_PHENOMENE.md)
  : Natures de phenomene (imprime A50K)
- [`sommier_importer_detections()`](https://pobsteta.github.io/sommieR/reference/sommier_importer_detections.md)
  : Import de detections par teledetection
- [`sommier_valider_detection()`](https://pobsteta.github.io/sommieR/reference/sommier_valider_detection.md)
  : Suite donnee a une detection apres passage sur le terrain

## Registre 9 — patrimoine remarquable

Série A50 r/\* : arbres, peuplements, vestiges, espèces protégées,
habitats — et ce qu’ils apportent à l’IBP.

- [`registre9_arbre()`](https://pobsteta.github.io/sommieR/reference/registre9_arbre.md)
  : Payload du registre 9 - arbre remarquable (imprime A50 r/a)
- [`registre9_peuplement()`](https://pobsteta.github.io/sommieR/reference/registre9_peuplement.md)
  : Payload du registre 9 - peuplement remarquable (imprime A50 r/p)
- [`registre9_vestige()`](https://pobsteta.github.io/sommieR/reference/registre9_vestige.md)
  : Payload du registre 9 - vestige ou element culturel (imprime A50
  r/c)
- [`registre9_espece()`](https://pobsteta.github.io/sommieR/reference/registre9_espece.md)
  : Payload du registre 9 - espece protegee (imprimes A50 r/e et r/s)
- [`registre9_habitat()`](https://pobsteta.github.io/sommieR/reference/registre9_habitat.md)
  : Payload du registre 9 - habitat remarquable (imprime A50 r/h)
- [`sommier_elements_ibp()`](https://pobsteta.github.io/sommieR/reference/sommier_elements_ibp.md)
  : Elements du sommier utiles a l'IBP
- [`sommier_taxref()`](https://pobsteta.github.io/sommieR/reference/sommier_taxref.md)
  : Referentiel taxonomique TAXREF
- [`sommier_especes_observees()`](https://pobsteta.github.io/sommieR/reference/sommier_especes_observees.md)
  : Especes observees dans la foret et a ses abords
- [`sommier_essences()`](https://pobsteta.github.io/sommieR/reference/sommier_essences.md)
  : Codes d'essence a quatre lettres proposes a la saisie
- [`sommier_statuts_taxref()`](https://pobsteta.github.io/sommieR/reference/sommier_statuts_taxref.md)
  : Statuts des especes : la BDC Statuts de TAXREF
- [`sommier_sensibilite()`](https://pobsteta.github.io/sommieR/reference/sommier_sensibilite.md)
  : Referentiel de sensibilite des especes (SINP)
- [`SOMMIER_TYPES_REMARQUABLE`](https://pobsteta.github.io/sommieR/reference/SOMMIER_TYPES_REMARQUABLE.md)
  : Types de fiche du patrimoine remarquable (serie A50 r/\*)
- [`SOMMIER_ETATS_SANITAIRES`](https://pobsteta.github.io/sommieR/reference/SOMMIER_ETATS_SANITAIRES.md)
  : Etats sanitaires releves sur un sujet remarquable
- [`SOMMIER_SEUIL_TGB_CM`](https://pobsteta.github.io/sommieR/reference/SOMMIER_SEUIL_TGB_CM.md)
  : Seuil de circonference des tres gros bois

## Reprise de l’existant

Faire entrer ce qui précède le sommier sans faire mentir la chaîne : une
transcription cite sa pièce, porte un NDP supérieur à 0, et se date du
jour où elle est écrite.

- [`sommier_reprise()`](https://pobsteta.github.io/sommieR/reference/sommier_reprise.md)
  : Construction d'une entree transcrite depuis l'existant
- [`sommier_reprendre()`](https://pobsteta.github.io/sommieR/reference/sommier_reprendre.md)
  : Ecriture d'une reprise dans le sommier
- [`reprise_source()`](https://pobsteta.github.io/sommieR/reference/reprise_source.md)
  : Piece dont une reprise est tiree
- [`valider_reprise()`](https://pobsteta.github.io/sommieR/reference/valider_reprise.md)
  : Validation d'un bloc de reprise
- [`sommier_provenance()`](https://pobsteta.github.io/sommieR/reference/sommier_provenance.md)
  : Ce qui a ete constate, ce qui a ete transcrit
- [`SOMMIER_SOURCES_REPRISE`](https://pobsteta.github.io/sommieR/reference/SOMMIER_SOURCES_REPRISE.md)
  : Provenances usuelles d'une reprise, et le NDP qu'elles portent
- [`sommier_reprendre_travaux()`](https://pobsteta.github.io/sommieR/reference/sommier_reprendre_travaux.md)
  : Reprise d'un sommier de travaux tenu sous tableur
- [`SOMMIER_COLONNES_TABLEUR_TRAVAUX`](https://pobsteta.github.io/sommieR/reference/SOMMIER_COLONNES_TABLEUR_TRAVAUX.md)
  : Colonnes d'un sommier de travaux tenu sous tableur

## Jeu de démonstration

Un sommier complet et cohérent sur les neuf registres, pour la prise en
main. Les écritures sont fictives, la géométrie vient de la fixture
Couchey de nemetonshiny.

- [`sommier_demo_couchey()`](https://pobsteta.github.io/sommieR/reference/sommier_demo_couchey.md)
  : Jeu de demonstration : foret communale de Couchey
- [`SOMMIER_PARCELLES_COUCHEY`](https://pobsteta.github.io/sommieR/reference/SOMMIER_PARCELLES_COUCHEY.md)
  : Parcelles du jeu de demonstration
- [`NOM_FORET_DEMO`](https://pobsteta.github.io/sommieR/reference/NOM_FORET_DEMO.md)
  : Nom de la foret du jeu de demonstration
- [`NOM_FORET_DEMO_MARSANNAY`](https://pobsteta.github.io/sommieR/reference/NOM_FORET_DEMO_MARSANNAY.md)
  : Nom de la foret du jeu de demonstration de Marsannay
- [`SOMMIER_PARCELLES_MARSANNAY`](https://pobsteta.github.io/sommieR/reference/SOMMIER_PARCELLES_MARSANNAY.md)
  : Parcelles du jeu de demonstration de Marsannay
- [`sommier_demo_marsannay()`](https://pobsteta.github.io/sommieR/reference/sommier_demo_marsannay.md)
  : Jeu de demonstration : foret communale de Marsannay-la-Cote

## Exports réglementaires et cartographiques

Le sommier comme source des documents de gestion, et le partage
vérifiable.

- [`sommier_gestion_anterieure()`](https://pobsteta.github.io/sommieR/reference/sommier_gestion_anterieure.md)
  : Gestion anterieure : coupes, travaux, evenements et comptes
- [`sommier_rapport_markdown()`](https://pobsteta.github.io/sommieR/reference/sommier_rapport_markdown.md)
  : Rendu Markdown de la gestion anterieure
- [`SOMMIER_REFERENTIELS`](https://pobsteta.github.io/sommieR/reference/SOMMIER_REFERENTIELS.md)
  : Referentiels d'export de la gestion anterieure
- [`sommier_exporter_sig()`](https://pobsteta.github.io/sommieR/reference/sommier_exporter_sig.md)
  : Export cartographique des unites de gestion
- [`SOMMIER_FORMATS_SIG`](https://pobsteta.github.io/sommieR/reference/SOMMIER_FORMATS_SIG.md)
  : Formats d'export cartographique
- [`SOMMIER_COUCHES_SIG`](https://pobsteta.github.io/sommieR/reference/SOMMIER_COUCHES_SIG.md)
  : Couches d'export cartographique
- [`sommier_rapport_quarto()`](https://pobsteta.github.io/sommieR/reference/sommier_rapport_quarto.md)
  : Bilan de gestion en Quarto
- [`SOMMIER_FORMATS_QUARTO`](https://pobsteta.github.io/sommieR/reference/SOMMIER_FORMATS_QUARTO.md)
  : Formats de rendu Quarto
- [`sommier_registre()`](https://pobsteta.github.io/sommieR/reference/sommier_registre.md)
  : Sommier : le registre, ecriture par ecriture
- [`sommier_registre_quarto()`](https://pobsteta.github.io/sommieR/reference/sommier_registre_quarto.md)
  : Sommier imprime en Quarto

## Cartographie

Ce que le sommier sait porter sur une carte : les contours des unités de
gestion, en vigueur à une date, et les indicateurs qui s’y rattachent.

- [`sommier_couche_ug()`](https://pobsteta.github.io/sommieR/reference/sommier_couche_ug.md)
  : Couche cartographique des unites de gestion
- [`sommier_geometrie_ug()`](https://pobsteta.github.io/sommieR/reference/sommier_geometrie_ug.md)
  : Contours des unites de gestion
- [`sommier_indicateurs_ug()`](https://pobsteta.github.io/sommieR/reference/sommier_indicateurs_ug.md)
  : Indicateurs par unite de gestion
- [`sommier_objets_localises()`](https://pobsteta.github.io/sommieR/reference/sommier_objets_localises.md)
  : Objets localises du sommier

## Fond cadastral

Le décor des cartes, et rien de plus : donnée tierce, datée et sourcée,
qui n’entre ni dans un registre ni dans une empreinte.

- [`sommier_fond_cadastral()`](https://pobsteta.github.io/sommieR/reference/sommier_fond_cadastral.md)
  : Fond cadastral d'une commune
- [`sommier_fond_lire()`](https://pobsteta.github.io/sommieR/reference/sommier_fond_lire.md)
  : Lecture d'un fond cadastral
- [`SOMMIER_COUCHES_CADASTRE`](https://pobsteta.github.io/sommieR/reference/SOMMIER_COUCHES_CADASTRE.md)
  : Couches du fond cadastral

## PCI vecteur — bornes et détails

Ce que le plan cadastral porte et que les livraisons simplifiées
écartent : bornes, signes de limite, détails, cours d’eau, voies,
bâtiments. Décor lui aussi — le bornage qui fait foi est celui du
gestionnaire, au registre 2.

- [`sommier_feuilles_pci()`](https://pobsteta.github.io/sommieR/reference/sommier_feuilles_pci.md)
  : Feuilles cadastrales d'une commune
- [`sommier_fond_pci()`](https://pobsteta.github.io/sommieR/reference/sommier_fond_pci.md)
  : Fond PCI vecteur d'une ou plusieurs feuilles
- [`sommier_fond_pci_lire()`](https://pobsteta.github.io/sommieR/reference/sommier_fond_pci_lire.md)
  : Lecture d'une couche du PCI vecteur
- [`sommier_elements_pci()`](https://pobsteta.github.io/sommieR/reference/sommier_elements_pci.md)
  : Elements du plan cadastral dans la foret et a ses abords
- [`sommier_exporter_elements_pci()`](https://pobsteta.github.io/sommieR/reference/sommier_exporter_elements_pci.md)
  : Export des elements du plan cadastral en GeoPackage
- [`SOMMIER_COUCHES_PCI`](https://pobsteta.github.io/sommieR/reference/SOMMIER_COUCHES_PCI.md)
  : Couches du PCI vecteur (EDIGEO)
- [`SOMMIER_CATEGORIES_PCI`](https://pobsteta.github.io/sommieR/reference/SOMMIER_CATEGORIES_PCI.md)
  : Elements du plan cadastral retenus pour le suivi des limites
- [`SOMMIER_PROJECTIONS_EDIGEO`](https://pobsteta.github.io/sommieR/reference/SOMMIER_PROJECTIONS_EDIGEO.md)
  : Projections declarees par les lots EDIGEO

## Suivi des limites sur le terrain

Un projet QGIS/QField pour aller voir les éléments du plan, et le retour
du terrain : un constat par élément au registre 2, les photos attestées
par leur empreinte.

- [`sommier_projet_qfield()`](https://pobsteta.github.io/sommieR/reference/sommier_projet_qfield.md)
  : Projet QGIS/QField pour verifier les limites sur le terrain
- [`sommier_importer_qfield()`](https://pobsteta.github.io/sommieR/reference/sommier_importer_qfield.md)
  : Import des constats d'un projet QField
- [`sommier_ortho_ign()`](https://pobsteta.github.io/sommieR/reference/sommier_ortho_ign.md)
  : Orthophotographie de l'IGN sur l'emprise d'une foret
- [`sommier_deposer_photo()`](https://pobsteta.github.io/sommieR/reference/sommier_deposer_photo.md)
  : Depot d'une photo, sous son empreinte
- [`sommier_verifier_photos()`](https://pobsteta.github.io/sommieR/reference/sommier_verifier_photos.md)
  : Verification des photos d'un sommier
- [`SOMMIER_TYPES_PHOTO`](https://pobsteta.github.io/sommieR/reference/SOMMIER_TYPES_PHOTO.md)
  : Types de photo admis au depot

## Vérification des détections sur le terrain

Les détections de télédétection (RECONFORT, SUFOSAT) se confirment ou
s’écartent sur le terrain, avec un projet QField propre : contours
recalculés depuis les rasters, constat avec position et photos, import
tout ou rien et rejouable.

- [`sommier_inscrire_coupes_sufosat()`](https://pobsteta.github.io/sommieR/reference/sommier_inscrire_coupes_sufosat.md)
  : Inscription des coupes SUFOSAT comme detections
- [`sommier_contours_detections()`](https://pobsteta.github.io/sommieR/reference/sommier_contours_detections.md)
  : Contours des detections en attente
- [`sommier_projet_qfield_detections()`](https://pobsteta.github.io/sommieR/reference/sommier_projet_qfield_detections.md)
  : Projet QGIS/QField pour verifier les detections sur le terrain
- [`sommier_importer_qfield_detections()`](https://pobsteta.github.io/sommieR/reference/sommier_importer_qfield_detections.md)
  : Import des constats d'une tournee de verification des detections
- [`sommier_produit_accidentel()`](https://pobsteta.github.io/sommieR/reference/sommier_produit_accidentel.md)
  : Produit accidentel issu d'un constat de terrain
- [`SOMMIER_NATURES_ACCIDENTELLES`](https://pobsteta.github.io/sommieR/reference/SOMMIER_NATURES_ACCIDENTELLES.md)
  : Natures de phenomene qui laissent des produits accidentels

## Géométrie des payloads

La géométrie est dans le payload, donc dans l’empreinte : le contour
d’une coupe est aussi opposable que son volume. En WGS84, comme l’exige
la RFC 7946.

- [`geom_point()`](https://pobsteta.github.io/sommieR/reference/geometries.md)
  [`geom_ligne()`](https://pobsteta.github.io/sommieR/reference/geometries.md)
  [`geom_polygone()`](https://pobsteta.github.io/sommieR/reference/geometries.md)
  : Geometries d'un payload
- [`SOMMIER_TYPES_GEOMETRIE`](https://pobsteta.github.io/sommieR/reference/SOMMIER_TYPES_GEOMETRIE.md)
  : Types de geometrie admis dans un payload
- [`SOMMIER_DECIMALES_COORD`](https://pobsteta.github.io/sommieR/reference/SOMMIER_DECIMALES_COORD.md)
  : Nombre de decimales conservees sur une coordonnee
- [`valider_geometrie()`](https://pobsteta.github.io/sommieR/reference/valider_geometrie.md)
  : Valide une geometrie de payload

## Visa signé et horodatage

Ce qui rend le sommier opposable : la signature détachée de la tête de
chaîne, son horodatage qualifié, et leur vérification.

- [`sommier_viser()`](https://pobsteta.github.io/sommieR/reference/sommier_viser.md)
  : Pose d'un visa signe sur la tete de chaine
- [`sommier_ancrer()`](https://pobsteta.github.io/sommieR/reference/sommier_ancrer.md)
  : Ancrage periodique de la tete de chaine
- [`sommier_verifier_visas()`](https://pobsteta.github.io/sommieR/reference/sommier_verifier_visas.md)
  : Verification des visas d'une foret
- [`sommier_signataire()`](https://pobsteta.github.io/sommieR/reference/sommier_signataire.md)
  : Construction d'un signataire
- [`signataire_cle()`](https://pobsteta.github.io/sommieR/reference/signataire_cle.md)
  : Signataire adosse a une cle privee
- [`signataire_keycloak()`](https://pobsteta.github.io/sommieR/reference/signataire_keycloak.md)
  : Signataire dont l'identite vient de Keycloak ou d'AgentConnect
- [`jws_signer_detache()`](https://pobsteta.github.io/sommieR/reference/jws_signer_detache.md)
  : Signature JWS detachee sur charge non encodee
- [`jws_verifier_detache()`](https://pobsteta.github.io/sommieR/reference/jws_verifier_detache.md)
  : Verification d'une signature JWS detachee
- [`jwt_claims()`](https://pobsteta.github.io/sommieR/reference/jwt_claims.md)
  : Claims d'un jeton JWT
- [`base64url_encoder()`](https://pobsteta.github.io/sommieR/reference/base64url_encoder.md)
  : Encodage base64url (RFC 4648 section 5)
- [`base64url_decoder()`](https://pobsteta.github.io/sommieR/reference/base64url_decoder.md)
  : Decodage base64url
- [`SOMMIER_ALGOS_JWS`](https://pobsteta.github.io/sommieR/reference/SOMMIER_ALGOS_JWS.md)
  : Algorithmes de signature reconnus
- [`ecdsa_der_vers_brut()`](https://pobsteta.github.io/sommieR/reference/ecdsa_der_vers_brut.md)
  : Conversion d'une signature ECDSA du DER vers le format JOSE
- [`ecdsa_brut_vers_der()`](https://pobsteta.github.io/sommieR/reference/ecdsa_brut_vers_der.md)
  : Conversion d'une signature ECDSA du format JOSE vers le DER
- [`tsa_requete()`](https://pobsteta.github.io/sommieR/reference/tsa_requete.md)
  : Requete d'horodatage RFC 3161
- [`tsa_lire_reponse()`](https://pobsteta.github.io/sommieR/reference/tsa_lire_reponse.md)
  : Lecture d'une reponse d'horodatage RFC 3161
- [`tsa_lire_jeton()`](https://pobsteta.github.io/sommieR/reference/tsa_lire_jeton.md)
  : Lecture du contenu d'un jeton d'horodatage
- [`tsa_verifier_jeton()`](https://pobsteta.github.io/sommieR/reference/tsa_verifier_jeton.md)
  : Verification d'un jeton d'horodatage
- [`tsa_horodater()`](https://pobsteta.github.io/sommieR/reference/tsa_horodater.md)
  : Obtention d'un jeton d'horodatage
- [`tsa_transport_curl()`](https://pobsteta.github.io/sommieR/reference/tsa_transport_curl.md)
  : Transport HTTP pour l'horodatage
- [`SOMMIER_STATUTS_TSA`](https://pobsteta.github.io/sommieR/reference/SOMMIER_STATUTS_TSA.md)
  : Statuts PKIStatus (RFC 3161 section 2.4.2)

## Certificats et chaîne de confiance

Ce qui rattache la signature d’une autorité d’horodatage à une racine
que le vérificateur reconnaît. Aucune ancre n’est embarquée dans le
paquet : elles sont fournies par l’appelant.

- [`certificat_lire()`](https://pobsteta.github.io/sommieR/reference/certificat_lire.md)
  : Lecture d'un certificat X.509
- [`certificat_usages()`](https://pobsteta.github.io/sommieR/reference/certificat_usages.md)
  : Usages etendus declares par un certificat
- [`certificat_horodateur()`](https://pobsteta.github.io/sommieR/reference/certificat_horodateur.md)
  : Le certificat est-il celui d'une autorite d'horodatage ?
- [`certificat_valide_a()`](https://pobsteta.github.io/sommieR/reference/certificat_valide_a.md)
  : Validite d'un certificat a une date donnee

## Intégrité vérifiable

Le chaînage de hachages et sa vérification, reproductibles par un tiers
à partir d’un export.

- [`sommier_verifier()`](https://pobsteta.github.io/sommieR/reference/sommier_verifier.md)
  : Verification du sommier d'une foret en base
- [`sommier_verifier_chaine()`](https://pobsteta.github.io/sommieR/reference/sommier_verifier_chaine.md)
  : Verification d'une chaine d'entrees de sommier
- [`sommier_empreinte()`](https://pobsteta.github.io/sommieR/reference/sommier_empreinte.md)
  : Empreinte d'une entree de sommier
- [`sommier_empreinte_genese()`](https://pobsteta.github.io/sommieR/reference/sommier_empreinte_genese.md)
  : Empreinte de genese d'une foret
- [`sommier_enregistrement_canonique()`](https://pobsteta.github.io/sommieR/reference/sommier_enregistrement_canonique.md)
  : Enregistrement canonique d'une entree
- [`SOMMIER_CHAMPS_EMPREINTE`](https://pobsteta.github.io/sommieR/reference/SOMMIER_CHAMPS_EMPREINTE.md)
  : Champs couverts par l'empreinte d'une entree
- [`SOMMIER_VERSION_CHAINE`](https://pobsteta.github.io/sommieR/reference/SOMMIER_VERSION_CHAINE.md)
  : Version de l'algorithme de chainage
- [`SOMMIER_FORMATS_MANIFESTE_LUS`](https://pobsteta.github.io/sommieR/reference/SOMMIER_FORMATS_MANIFESTE_LUS.md)
  : Formats de manifeste que la verification accepte
- [`empreinte_hex()`](https://pobsteta.github.io/sommieR/reference/empreinte_hex.md)
  : Empreinte en hexadecimal
- [`empreinte_depuis_hex()`](https://pobsteta.github.io/sommieR/reference/empreinte_depuis_hex.md)
  : Empreinte depuis une chaine hexadecimale

## Sérialisation canonique (RFC 8785)

La brique sur laquelle porte le hachage : deux représentations d’un même
payload doivent produire les mêmes octets.

- [`jcs()`](https://pobsteta.github.io/sommieR/reference/jcs.md) :
  Serialisation JSON canonique (RFC 8785, JCS)

- [`jcs_nombre()`](https://pobsteta.github.io/sommieR/reference/jcs_nombre.md)
  :

  Serialisation d'un nombre selon ECMAScript `Number::toString`

- [`jcs_depuis_json()`](https://pobsteta.github.io/sommieR/reference/jcs_depuis_json.md)
  : Recanonisation d'un document JSON existant

## Périmètre de gestion

Forêts, unités de gestion à identifiant stable, filiation et exercices.

- [`foret_creer()`](https://pobsteta.github.io/sommieR/reference/foret_creer.md)
  : Creation d'une foret
- [`foret_regime_tva()`](https://pobsteta.github.io/sommieR/reference/foret_regime_tva.md)
  : Regime de TVA declare d'une foret
- [`foret_regime_tva_definir()`](https://pobsteta.github.io/sommieR/reference/foret_regime_tva_definir.md)
  : Declarer le regime de TVA d'une foret
- [`ug_creer()`](https://pobsteta.github.io/sommieR/reference/ug_creer.md)
  : Creation d'une unite de gestion
- [`ug_lier_projet()`](https://pobsteta.github.io/sommieR/reference/ug_lier_projet.md)
  : Lier une unite de gestion au projet de l'application
- [`ug_lier_projet_depuis()`](https://pobsteta.github.io/sommieR/reference/ug_lier_projet_depuis.md)
  : Lier les unites d'une foret a celles d'un projet
- [`ug_lire()`](https://pobsteta.github.io/sommieR/reference/ug_lire.md)
  : Lecture d'unites de gestion
- [`ug_scinder()`](https://pobsteta.github.io/sommieR/reference/ug_scinder.md)
  : Scission d'une unite de gestion
- [`ug_fusionner()`](https://pobsteta.github.io/sommieR/reference/ug_fusionner.md)
  : Fusion d'unites de gestion
- [`SOMMIER_REGIMES`](https://pobsteta.github.io/sommieR/reference/SOMMIER_REGIMES.md)
  : Regimes de propriete forestiere
- [`SOMMIER_REGIMES_TVA`](https://pobsteta.github.io/sommieR/reference/SOMMIER_REGIMES_TVA.md)
  : Regimes de TVA declarables pour une foret

## Aménagement et balance de possibilité

L’aménagement comme acte chaîné du registre 1 : sa période, sa
possibilité ou sa récolte prévue, ses avenants. La balance A50E se
calcule contre lui, et repart de zéro avec chaque aménagement.

- [`sommier_amenagement()`](https://pobsteta.github.io/sommieR/reference/sommier_amenagement.md)
  : Amenagement : la periode et la possibilite, dans la chaine

- [`sommier_avenant_possibilite()`](https://pobsteta.github.io/sommieR/reference/sommier_avenant_possibilite.md)
  : Avenant a un amenagement : la possibilite, la surface ou la fin
  changent

- [`sommier_balance_possibilite()`](https://pobsteta.github.io/sommieR/reference/sommier_balance_possibilite.md)
  : Balance de possibilite (imprime A50E)

- [`sommier_balance_surface()`](https://pobsteta.github.io/sommieR/reference/sommier_balance_surface.md)
  : Balance en surface : la regeneration ouverte contre la regeneration
  prevue

- [`sommier_martelages_hors_amenagement()`](https://pobsteta.github.io/sommieR/reference/sommier_martelages_hors_amenagement.md)
  : Martelages qu'aucun amenagement ne couvre

- [`sommier_reprendre_exercices()`](https://pobsteta.github.io/sommieR/reference/sommier_reprendre_exercices.md)
  :

  Reprise de la table `exercice` en amenagement(s)

- [`exercice_definir()`](https://pobsteta.github.io/sommieR/reference/exercice_definir.md)
  : Fixation de la possibilite d'un exercice (obsolete)

- [`SOMMIER_NATURES_VOLUME`](https://pobsteta.github.io/sommieR/reference/SOMMIER_NATURES_VOLUME.md)
  : Natures du volume d'un amenagement

- [`SOMMIER_NATURES_REGENERATION`](https://pobsteta.github.io/sommieR/reference/SOMMIER_NATURES_REGENERATION.md)
  : Natures de coupe qui ouvrent une surface en regeneration

## Repères de la possibilité : IFN, nemeton, SUFOSAT

Ce qui situe une possibilité sans la fixer : le prélèvement observé par
l’IFN dans la sylvoécorégion, le volume sur pied estimé par nemeton, les
coupes rases détectées par SUFOSAT. Des estimations, hors chaîne.

- [`sommier_ser()`](https://pobsteta.github.io/sommieR/reference/sommier_ser.md)
  : Sylvoecoregion d'une foret
- [`sommier_reference_ifn()`](https://pobsteta.github.io/sommieR/reference/sommier_reference_ifn.md)
  : Prelevement de reference de l'IFN pour une foret
- [`sommier_lire_indices_nemeton()`](https://pobsteta.github.io/sommieR/reference/sommier_lire_indices_nemeton.md)
  : Indices d'un projet nemeton, par unite
- [`sommier_coupes_sufosat()`](https://pobsteta.github.io/sommieR/reference/sommier_coupes_sufosat.md)
  : Coupes rases detectees par SUFOSAT, par unite et par annee

## Base de données

- [`sommier_init_schema()`](https://pobsteta.github.io/sommieR/reference/sommier_init_schema.md)
  : Deploiement du schema du sommier
- [`sommier_revoquer_mutations()`](https://pobsteta.github.io/sommieR/reference/sommier_revoquer_mutations.md)
  : Revocation des droits de mutation sur le registre
- [`decouper_sql()`](https://pobsteta.github.io/sommieR/reference/decouper_sql.md)
  : Decoupage d'un script SQL en instructions

## Consultation et export

- [`sommier_exporter_manifeste()`](https://pobsteta.github.io/sommieR/reference/sommier_exporter_manifeste.md)
  : Export d'un manifeste verifiable
- [`sommier_verifier_manifeste()`](https://pobsteta.github.io/sommieR/reference/sommier_verifier_manifeste.md)
  : Verification d'un manifeste exporte
- [`SOMMIER_VERSION_MANIFESTE`](https://pobsteta.github.io/sommieR/reference/SOMMIER_VERSION_MANIFESTE.md)
  : Version du format de manifeste

## Utilitaires

- [`uuid_v4()`](https://pobsteta.github.io/sommieR/reference/uuid_v4.md)
  : Generation d'un UUID version 4
- [`sommieR`](https://pobsteta.github.io/sommieR/reference/sommieR-package.md)
  [`sommieR-package`](https://pobsteta.github.io/sommieR/reference/sommieR-package.md)
  : sommieR : le sommier forestier unifie, a valeur probante
