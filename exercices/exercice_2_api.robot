*** Comments ***
=============================================================================
 EXERCICE 2 - TESTER L'API D'ABONNEMENT
=============================================================================

 Prerequis : le simulateur doit tourner.
    python -m app.server

 Lancement :
    robot --outputdir resultats exercices/exercice_2_api.robot

 Aide-memoire :
     ${reponse}=  GET On Session   ${SESSION}  /chemin  expected_status=200
     ${reponse}=  POST On Session  ${SESSION}  /chemin  json=${corps}
     ${corps}=    Create Dictionary  cle=valeur

     Le JSON de la reponse :  ${reponse.json()}
     Une cle du JSON :        ${reponse.json()}[nom_de_la_cle]

 Corrige : exercices/solutions/exercice_2_api.robot
=============================================================================


*** Settings ***
Documentation       Exercice 2 : lecture et ecriture sur l'API.

Library             RequestsLibrary
Library             Collections
Resource            ../resources/commun/api.resource
Library             ../resources/libs/DonneesAbonne.py

Suite Setup         Preparer La Suite

Test Tags           exercice    exercice02


*** Test Cases ***
2a - Le Catalogue Contient Trois Offres
    [Documentation]    Appelez GET /offres et verifiez que le champ "total"
    ...    vaut 3.
    Fail    TODO : appelez l'API et verifiez le total

2b - L'Offre Weekend Coute 1 Euro 50
    [Documentation]    Appelez GET /offres/weekend et verifiez le champ "prix".
    ...    Verifiez aussi que "engagement" est faux.
    Fail    TODO : deux verifications a ecrire

2c - Une Offre Inconnue Renvoie 404
    [Documentation]    Appelez GET /offres/inexistante en attendant un 404,
    ...    puis verifiez que le champ "erreur" vaut "offre_introuvable".
    ...    Indice : expected_status=404
    Fail    TODO : a ecrire

2d - Souscrire A L'Offre Weekend
    [Documentation]    Creez un abonnement weekend avec une adresse unique,
    ...    puis verifiez le statut, l'offre et le prix preleve (1.50).
    ...    Indices :
    ...    ${email}=    Generer Un Email Unique    exo2
    ...    ${abo}=    Creer Un Abonnement Par L'API    ${email}    ...    weekend
    Fail    TODO : a ecrire

2e - Le Code Promo ETUDIANT50 Divise Le Prix Par Deux
    [Documentation]    Souscrivez a l'offre integral (2.00) avec le code
    ...    ETUDIANT50 et verifiez que le prix preleve est 1.00.
    ...    La variable ${PROMO_50} contient deja le code.
    Fail    TODO : a ecrire

2f - Un Abonnement Resilie A Le Statut Resilie
    [Documentation]    Creez un abonnement, resiliez-le, puis RELISEZ-le pour
    ...    verifier son statut. Ne vous contentez pas de la reponse du DELETE :
    ...    on veut savoir ce que le serveur a reellement enregistre.
    Fail    TODO : a ecrire

2g - Sans Accepter Les CGV La Souscription Est Refusee
    [Documentation]    Envoyez un POST /abonnements avec cgv=${FALSE} et
    ...    attendez un 400. Verifiez que le detail contient la cle "cgv".
    ...    Indice : Dictionary Should Contain Key    ${reponse.json()}[details]    cgv
    Fail    TODO : a ecrire


*** Keywords ***
Preparer La Suite
    Ouvrir La Session API
    Attendre Que L'API Reponde
    Reinitialiser Les Donnees
