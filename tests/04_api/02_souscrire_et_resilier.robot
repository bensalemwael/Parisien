*** Comments ***
=============================================================================
 CHAPITRE 4 (suite) - ECRIRE DANS L'API : SOUSCRIRE, LIRE, RESILIER
=============================================================================

 Des qu'un test CREE quelque chose, deux regles s'imposent :

 1. Partir d'un etat connu    -> Suite Setup avec un reset
 2. Ne jamais reutiliser une donnee fixe -> generer un e-mail unique

 Sans la regle 2, votre test passe la premiere fois et echoue toutes les
 suivantes avec "un compte existe deja". C'est le grand classique.
=============================================================================


*** Settings ***
Documentation       Cycle de vie complet d'un abonnement, cote API.

Library             RequestsLibrary
Library             Collections
Resource            ../../resources/commun/api.resource
Library             ../../resources/libs/DonneesAbonne.py

Suite Setup         Preparer La Suite

Test Tags           api    chapitre04


*** Test Cases ***
Souscrire A L'Offre Numerique
    [Documentation]    Le cas nominal : creation reussie, code 201.
    ${email}=    Generer Un Email Unique    souscription
    ${abonnement}=    Creer Un Abonnement Par L'API
    ...    ${email}    ${MOT_DE_PASSE_DEMO}    numerique

    Should Be Equal    ${abonnement}[email]    ${email}
    Should Be Equal    ${abonnement}[offre]    numerique
    Should Be Equal    ${abonnement}[statut]    actif
    Should Be Equal As Numbers    ${abonnement}[prix_paye]    1.00
    Le Numero D'Abonnement Doit Etre Bien Forme    ${abonnement}[numero]

Le Code Promo Reduit Le Premier Mois
    [Documentation]    PARISIEN10 = -10 %. L'offre integral est a 2,00 euros,
    ...    on doit donc prelever 1,80 euro.
    ${email}=    Generer Un Email Unique    promo
    ${abonnement}=    Creer Un Abonnement Par L'API
    ...    ${email}    ${MOT_DE_PASSE_DEMO}    integral    ${PROMO_10}

    ${attendu}=    Appliquer La Remise    2.00    10
    Should Be Equal As Numbers    ${abonnement}[prix_paye]    ${attendu}

Relire Un Abonnement Que L'On Vient De Creer
    ${email}=    Generer Un Email Unique    relecture
    ${cree}=    Creer Un Abonnement Par L'API    ${email}    ${MOT_DE_PASSE_DEMO}    weekend

    ${relu}=    Lire Un Abonnement    ${cree}[numero]
    Should Be Equal    ${relu}    ${cree}

Resilier Un Abonnement Le Fait Passer Au Statut Resilie
    ${email}=    Generer Un Email Unique    resiliation
    ${cree}=    Creer Un Abonnement Par L'API    ${email}    ${MOT_DE_PASSE_DEMO}    numerique
    Should Be Equal    ${cree}[statut]    actif

    ${resilie}=    Resilier Un Abonnement Par L'API    ${cree}[numero]
    Should Be Equal    ${resilie}[statut]    resilie

    # On revalide en relisant : ne jamais se contenter de la reponse de l'action.
    ${relu}=    Lire Un Abonnement    ${cree}[numero]
    Should Be Equal    ${relu}[statut]    resilie

Resilier Un Abonnement Inexistant Renvoie 404
    Resilier Un Abonnement Par L'API    AB-000000    statut_attendu=404

Une Adresse Deja Utilisee Est Refusee
    [Documentation]    On cree une fois, puis on retente avec la meme adresse.
    ...    Ici on ne peut pas passer par le mot-cle raccourci, qui exige un 201.
    ${email}=    Generer Un Email Unique    doublon
    Creer Un Abonnement Par L'API    ${email}    ${MOT_DE_PASSE_DEMO}    numerique

    ${corps}=    Create Dictionary
    ...    email=${email}    mot_de_passe=${MOT_DE_PASSE_DEMO}
    ...    offre=numerique    cgv=${TRUE}
    ${reponse}=    POST On Session    ${SESSION}    /abonnements    json=${corps}
    ...    expected_status=400

    Should Be Equal    ${reponse.json()}[erreur]    donnees_invalides
    Should Be Equal    ${reponse.json()}[details][email]
    ...    Un compte existe deja avec cette adresse.

Un Formulaire Vide Remonte Toutes Les Erreurs D'Un Coup
    [Documentation]    Une bonne API ne s'arrete pas a la premiere erreur :
    ...    elle les renvoie toutes, pour que l'interface les affiche ensemble.
    ${corps_vide}=    Create Dictionary
    ${reponse}=    POST On Session    ${SESSION}    /abonnements    json=${corps_vide}
    ...    expected_status=400

    ${details}=    Set Variable    ${reponse.json()}[details]
    Dictionary Should Contain Key    ${details}    email
    Dictionary Should Contain Key    ${details}    mot_de_passe
    Dictionary Should Contain Key    ${details}    cgv
    Dictionary Should Contain Key    ${details}    offre

Un Mot De Passe Trop Faible Est Refuse
    [Documentation]    On boucle sur plusieurs valeurs invalides. Au chapitre 5
    ...    on verra comment faire ca proprement avec [Template].
    ${mauvais}=    Create List    court    sansmajuscule1!    SANSCHIFFRE!    Sansspecial1
    FOR    ${mot_de_passe}    IN    @{mauvais}
        ${email}=    Generer Un Email Unique    faible
        ${corps}=    Create Dictionary
        ...    email=${email}    mot_de_passe=${mot_de_passe}
        ...    offre=numerique    cgv=${TRUE}
        ${reponse}=    POST On Session    ${SESSION}    /abonnements    json=${corps}
        ...    expected_status=400
        Dictionary Should Contain Key    ${reponse.json()}[details]    mot_de_passe
        ...    msg=Le mot de passe "${mot_de_passe}" aurait du etre refuse
    END


*** Keywords ***
Preparer La Suite
    Ouvrir La Session API
    Attendre Que L'API Reponde
    Reinitialiser Les Donnees
