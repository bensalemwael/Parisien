*** Comments ***
=============================================================================
 CORRIGE DE L'EXERCICE 6
=============================================================================
 Votre solution n'a pas a etre identique. Ce qui compte :
    - aucun selecteur ni URL en dur dans le corps des tests
    - une adresse e-mail generee, jamais fixe
    - une verification cote serveur en plus de la verification a l'ecran
    - la preparation des donnees par l'API quand le tunnel n'est pas le sujet
=============================================================================


*** Settings ***
Documentation       Corrige de l'exercice 6.

Library             SeleniumLibrary
Library             RequestsLibrary
Library             Collections
Resource            ../../resources/commun/navigateur.resource
Resource            ../../resources/commun/api.resource
Resource            ../../resources/pages/page_offres.resource
Resource            ../../resources/pages/page_inscription.resource
Resource            ../../resources/pages/page_paiement.resource
Resource            ../../resources/pages/page_compte.resource
Library             ../../resources/libs/DonneesAbonne.py

Suite Setup         Preparer La Campagne
Suite Teardown      Fermer Le Navigateur

Test Tags           corrige    exercice06


*** Test Cases ***
6a - Souscrire A L'Offre Weekend De Bout En Bout
    ${email}=    Generer Un Email Unique    exo6a

    Aller Sur La Page Des Offres
    Le Prix Affiche De L'Offre Doit Etre    weekend    1.50
    Choisir L'Offre    weekend

    Remplir Et Valider L'Inscription    ${email}    ${MOT_DE_PASSE_DEMO}

    Attendre La Page De Paiement
    Le Montant A Regler Doit Etre    1.50
    Payer Avec La Carte

    ${numero}=    L'Abonnement Doit Etre Confirme
    Le Recapitulatif De Confirmation Doit Indiquer
    ...    ${email}    Le Parisien Weekend    1.50

    ${abonnement}=    Lire Un Abonnement    ${numero}
    Should Be Equal    ${abonnement}[email]    ${email}
    Should Be Equal    ${abonnement}[offre]    weekend
    Should Be Equal    ${abonnement}[statut]    actif

6b - Une Carte Refusee Ne Cree Aucun Abonnement
    ${email}=    Generer Un Email Unique    exo6b

    Aller Sur La Page Des Offres
    Choisir L'Offre    numerique
    Remplir Et Valider L'Inscription    ${email}    ${MOT_DE_PASSE_DEMO}

    Attendre La Page De Paiement
    Payer Avec La Carte    ${CARTE_REFUSEE}
    Le Paiement Doit Etre Refuse Avec    Paiement refuse par votre banque.
    L'URL Doit Se Terminer Par    /paiement

    ${corps}=    Create Dictionary    email=${email}    mot_de_passe=${MOT_DE_PASSE_DEMO}
    POST On Session    ${SESSION}    /auth/login    json=${corps}    expected_status=401

6c - Resilier Un Abonnement Existant
    ${email}=    Generer Un Email Unique    exo6c
    ${abonnement}=    Creer Un Abonnement Par L'API
    ...    ${email}    ${MOT_DE_PASSE_DEMO}    integral

    Delete All Cookies
    Se Connecter Avec Un Compte Valide    ${email}    ${MOT_DE_PASSE_DEMO}
    Le Statut De L'Abonnement Doit Etre    actif

    Resilier Depuis L'Espace Abonne
    Le Statut De L'Abonnement Doit Etre    resilie

    ${relu}=    Lire Un Abonnement    ${abonnement}[numero]
    Should Be Equal    ${relu}[statut]    resilie

6d - Le Prix Affiche Est Le Prix Preleve
    ${email}=    Generer Un Email Unique    exo6d
    ${attendu}=    Appliquer La Remise    2.00    10

    Aller Sur La Page Des Offres
    Choisir L'Offre    integral
    Remplir Et Valider L'Inscription    ${email}    ${MOT_DE_PASSE_DEMO}
    ...    code_promo=${PROMO_10}

    Attendre La Page De Paiement
    Le Montant A Regler Doit Etre    ${attendu}
    Payer Avec La Carte

    ${numero}=    L'Abonnement Doit Etre Confirme
    Le Recapitulatif De Confirmation Doit Indiquer
    ...    ${email}    Le Parisien Integral    ${attendu}

    ${abonnement}=    Lire Un Abonnement    ${numero}
    Should Be Equal As Numbers    ${abonnement}[prix_paye]    ${attendu}
    ...    msg=Le montant preleve differe du montant annonce a l'abonne

6e - Un Abonne Ne Peut Pas Voir Le Compte D'Un Autre
    [Tags]    securite
    ${email_a}=    Generer Un Email Unique    exo6e-a
    ${email_b}=    Generer Un Email Unique    exo6e-b
    ${abonne_a}=    Creer Un Abonnement Par L'API
    ...    ${email_a}
    ...    ${MOT_DE_PASSE_DEMO}
    ...    numerique
    ${abonne_b}=    Creer Un Abonnement Par L'API    ${email_b}    ${MOT_DE_PASSE_DEMO}    integral

    Delete All Cookies
    Se Connecter Avec Un Compte Valide    ${email_a}    ${MOT_DE_PASSE_DEMO}

    Le Numero D'Abonnement Affiche Doit Etre    ${abonne_a}[numero]
    ${affiche}=    Get Text    ${COMPTE_NUMERO}
    Should Not Be Equal    ${affiche}    ${abonne_b}[numero]
    ...    msg=L'abonne A voit le numero d'abonnement de l'abonne B


*** Keywords ***
Preparer La Campagne
    Ouvrir La Session API
    Attendre Que L'API Reponde
    Reinitialiser Les Donnees
    Ouvrir Le Navigateur
