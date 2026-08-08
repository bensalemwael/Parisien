*** Comments ***
=============================================================================
 CHAPITRE 4 (fin) - AUTHENTIFICATION ET EN-TETES
=============================================================================

 Presque toutes les API d'abonnement sont protegees. Le schema habituel :

    1. POST /auth/login    -> on recoit un jeton
    2. GET    /moncompte    -> on renvoie ce jeton dans un en-tete
    Authorization: Bearer <jeton>

 Et les trois tests a ne jamais oublier : sans jeton, avec un mauvais jeton,
 avec de mauvais identifiants. Ce sont ceux qui trouvent les vraies failles.
=============================================================================


*** Settings ***
Documentation       Connexion, jeton et acces protege.

Library             RequestsLibrary
Library             Collections
Resource            ../../resources/commun/api.resource

Suite Setup         Preparer La Suite

Test Tags           api    chapitre04    securite


*** Test Cases ***
Se Connecter Avec Des Identifiants Valides
    ${corps}=    Create Dictionary
    ...    email=${EMAIL_DEMO}    mot_de_passe=${MOT_DE_PASSE_DEMO}
    ${reponse}=    POST On Session    ${SESSION}    /auth/login    json=${corps}
    ...    expected_status=200

    Should Be Equal    ${reponse.json()}[type]    Bearer
    Should Start With    ${reponse.json()}[jeton]    tok_

Se Connecter Avec Un Mauvais Mot De Passe Renvoie 401
    ${corps}=    Create Dictionary
    ...    email=${EMAIL_DEMO}    mot_de_passe=CeNestPasLeBon1!
    ${reponse}=    POST On Session    ${SESSION}    /auth/login    json=${corps}
    ...    expected_status=401

    Should Be Equal    ${reponse.json()}[erreur]    identifiants_invalides

Se Connecter Avec Un Compte Inconnu Renvoie 401
    [Documentation]    Point de securite : le message doit etre le MEME que
    ...    pour un mauvais mot de passe. Sinon on permet d'enumerer les
    ...    adresses e-mail des abonnes.
    ${corps}=    Create Dictionary
    ...    email=personne@nulle-part.fr    mot_de_passe=${MOT_DE_PASSE_DEMO}
    ${reponse}=    POST On Session    ${SESSION}    /auth/login    json=${corps}
    ...    expected_status=401

    Should Be Equal    ${reponse.json()}[erreur]    identifiants_invalides

Consulter Son Compte Avec Un Jeton Valide
    ${jeton}=    Obtenir Un Jeton
    ${entetes}=    Entetes Authentifiees    ${jeton}

    ${reponse}=    GET On Session    ${SESSION}    /moncompte    headers=${entetes}
    ...    expected_status=200

    Should Be Equal    ${reponse.json()}[email]    ${EMAIL_DEMO}
    Should Be Equal    ${reponse.json()}[numero]    ${ABONNEMENT_DEMO}

Consulter Son Compte Sans Jeton Renvoie 401
    ${reponse}=    GET On Session    ${SESSION}    /moncompte    expected_status=401
    Should Be Equal    ${reponse.json()}[erreur]    non_authentifie

Consulter Son Compte Avec Un Jeton Bidon Renvoie 401
    ${entetes}=    Entetes Authentifiees    tok_invente_de_toutes_pieces
    ${reponse}=    GET On Session    ${SESSION}    /moncompte    headers=${entetes}
    ...    expected_status=401
    Should Be Equal    ${reponse.json()}[erreur]    non_authentifie


*** Keywords ***
Preparer La Suite
    Ouvrir La Session API
    Attendre Que L'API Reponde
    Reinitialiser Les Donnees
