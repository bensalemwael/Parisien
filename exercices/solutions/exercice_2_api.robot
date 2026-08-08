*** Comments ***
=============================================================================
 CORRIGE DE L'EXERCICE 2
=============================================================================


*** Settings ***
Documentation       Corrige de l'exercice 2.

Library             RequestsLibrary
Library             Collections
Resource            ../../resources/commun/api.resource
Library             ../../resources/libs/DonneesAbonne.py

Suite Setup         Preparer La Suite

Test Tags           corrige    exercice02


*** Test Cases ***
2a - Le Catalogue Contient Trois Offres
    ${reponse}=    GET On Session    ${SESSION}    /offres    expected_status=200
    Should Be Equal As Integers    ${reponse.json()}[total]    3

2b - L'Offre Weekend Coute 1 Euro 50
    ${reponse}=    GET On Session    ${SESSION}    /offres/weekend    expected_status=200
    Should Be Equal As Numbers    ${reponse.json()}[prix]    1.50
    Should Not Be True    ${reponse.json()}[engagement]

2c - Une Offre Inconnue Renvoie 404
    ${reponse}=    GET On Session    ${SESSION}    /offres/inexistante    expected_status=404
    Should Be Equal    ${reponse.json()}[erreur]    offre_introuvable

2d - Souscrire A L'Offre Weekend
    ${email}=    Generer Un Email Unique    exo2
    ${abo}=    Creer Un Abonnement Par L'API    ${email}    ${MOT_DE_PASSE_DEMO}    weekend

    Should Be Equal    ${abo}[statut]    actif
    Should Be Equal    ${abo}[offre]    weekend
    Should Be Equal As Numbers    ${abo}[prix_paye]    1.50
    Le Numero D'Abonnement Doit Etre Bien Forme    ${abo}[numero]

2e - Le Code Promo ETUDIANT50 Divise Le Prix Par Deux
    ${email}=    Generer Un Email Unique    exo2-promo
    ${abo}=    Creer Un Abonnement Par L'API
    ...    ${email}    ${MOT_DE_PASSE_DEMO}    integral    ${PROMO_50}
    Should Be Equal As Numbers    ${abo}[prix_paye]    1.00

2f - Un Abonnement Resilie A Le Statut Resilie
    ${email}=    Generer Un Email Unique    exo2-resil
    ${abo}=    Creer Un Abonnement Par L'API    ${email}    ${MOT_DE_PASSE_DEMO}    numerique

    Resilier Un Abonnement Par L'API    ${abo}[numero]

    ${relu}=    Lire Un Abonnement    ${abo}[numero]
    Should Be Equal    ${relu}[statut]    resilie

2g - Sans Accepter Les CGV La Souscription Est Refusee
    ${email}=    Generer Un Email Unique    exo2-cgv
    ${corps}=    Create Dictionary
    ...    email=${email}    mot_de_passe=${MOT_DE_PASSE_DEMO}
    ...    offre=numerique    cgv=${FALSE}

    ${reponse}=    POST On Session    ${SESSION}    /abonnements    json=${corps}
    ...    expected_status=400
    Dictionary Should Contain Key    ${reponse.json()}[details]    cgv


*** Keywords ***
Preparer La Suite
    Ouvrir La Session API
    Attendre Que L'API Reponde
    Reinitialiser Les Donnees
