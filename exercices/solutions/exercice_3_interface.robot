*** Comments ***
=============================================================================
 CORRIGE DE L'EXERCICE 3
=============================================================================
 Deux ecritures sont proposees pour plusieurs tests : la version "brute"
 (selecteurs en dur) et la version page object. La seconde est celle a
 adopter dans un vrai projet.
=============================================================================


*** Settings ***
Documentation       Corrige de l'exercice 3.

Library             SeleniumLibrary
Resource            ../../resources/commun/navigateur.resource
Resource            ../../resources/pages/page_offres.resource
Resource            ../../resources/pages/page_inscription.resource
Library             ../../resources/libs/DonneesAbonne.py

Suite Setup         Ouvrir Le Navigateur
Suite Teardown      Fermer Le Navigateur

Test Tags           corrige    exercice03


*** Test Cases ***
3a - La Page D'Accueil Affiche Le Bon Titre
    Aller Sur    /
    Element Text Should Be    id:titre-page    Abonnez-vous au Parisien

3b - Attendre L'Affichage Des Tarifs
    Aller Sur    /offres
    Wait Until Element Is Not Visible    id:chargement
    Wait Until Element Is Visible    id:liste-offres

3c - Le Tarif Affiche De L'Offre Weekend
    # Version brute
    Aller Sur    /offres
    Wait Until Element Is Visible    id:liste-offres
    Element Text Should Be    id:prix-weekend    1.50 € / mois

    # Version page object : plus courte, et l'attente est deja dedans
    Aller Sur La Page Des Offres
    Le Prix Affiche De L'Offre Doit Etre    weekend    1.50

3d - Choisir Une Offre Mene Au Formulaire
    Aller Sur La Page Des Offres
    Choisir L'Offre    integral
    Wait Until Element Is Visible    id:formulaire-inscription
    L'Offre Rappelee Doit Etre    integral

3e - Un Email Invalide Affiche Le Bon Message
    Aller Sur Le Formulaire D'Inscription    numerique
    Remplir Et Valider L'Inscription    bonjour    ${MOT_DE_PASSE_DEMO}
    Le Message D'Erreur Doit Etre    email    L'adresse e-mail n'est pas valide.

3f - Les CGV Non Cochees Bloquent L'Inscription
    ${email}=    Generer Un Email Unique    exo3
    Aller Sur Le Formulaire D'Inscription    numerique
    Remplir Et Valider L'Inscription    ${email}    ${MOT_DE_PASSE_DEMO}
    ...    accepter_cgv=${FALSE}
    Le Message D'Erreur Doit Etre    cgv    Vous devez accepter les conditions generales.

3g - Une Saisie Correcte Mene Au Paiement
    ${email}=    Generer Un Email Unique    exo3-ok
    Aller Sur Le Formulaire D'Inscription    weekend
    Remplir Et Valider L'Inscription    ${email}    ${MOT_DE_PASSE_DEMO}
    L'URL Doit Se Terminer Par    /paiement
