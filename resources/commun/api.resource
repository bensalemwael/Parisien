*** Settings ***
Documentation       Acces a l'API d'abonnement. On centralise la creation de la
...                 session HTTP et la remise a zero des donnees.

Library             RequestsLibrary
Library             Collections
Resource            ../config/environnement.resource


*** Variables ***
${SESSION}      parisien


*** Keywords ***
Ouvrir La Session API
    [Documentation]    Cree la session HTTP reutilisee par tous les appels.
    Create Session    ${SESSION}    ${URL_API}    verify=${FALSE}

Reinitialiser Les Donnees
    [Documentation]    Remet le simulateur dans son etat de depart.
    ...    A appeler en [Setup] ou en Suite Setup : un test qui depend de ce
    ...    qu'a laisse le test precedent est un test qu'on ne peut pas rejouer.
    ${reponse}=    POST On Session    ${SESSION}    /_reset    expected_status=200
    RETURN    ${reponse.json()}

Attendre Que L'API Reponde
    [Documentation]    Sonde /_sante jusqu'a ce que le serveur soit pret.
    Wait Until Keyword Succeeds    20x    0.5 s    Verifier La Sante De L'API

Verifier La Sante De L'API
    ${reponse}=    GET On Session    ${SESSION}    /_sante    expected_status=200
    Should Be Equal    ${reponse.json()}[statut]    ok

Recuperer Les Offres
    ${reponse}=    GET On Session    ${SESSION}    /offres    expected_status=200
    RETURN    ${reponse.json()}

Creer Un Abonnement Par L'API
    [Documentation]    Raccourci pour preparer un jeu de donnees sans passer par
    ...    l'interface. C'est la bonne pratique : on ne teste pas le tunnel web
    ...    quand ce qu'on veut, c'est juste un abonne existant.
    [Arguments]    ${email}    ${mot_de_passe}    ${offre}    ${code_promo}=${EMPTY}

    ${corps}=    Create Dictionary
    ...    email=${email}
    ...    mot_de_passe=${mot_de_passe}
    ...    offre=${offre}
    ...    code_promo=${code_promo}
    ...    cgv=${TRUE}

    ${reponse}=    POST On Session
    ...    ${SESSION}
    ...    /abonnements
    ...    json=${corps}
    ...    expected_status=201
    RETURN    ${reponse.json()}

Lire Un Abonnement
    [Arguments]    ${numero}    ${statut_attendu}=200
    ${reponse}=    GET On Session    ${SESSION}    /abonnements/${numero}
    ...    expected_status=${statut_attendu}
    RETURN    ${reponse.json()}

Resilier Un Abonnement Par L'API
    [Arguments]    ${numero}    ${statut_attendu}=200
    ${reponse}=    DELETE On Session    ${SESSION}    /abonnements/${numero}
    ...    expected_status=${statut_attendu}
    RETURN    ${reponse.json()}

Obtenir Un Jeton
    [Arguments]    ${email}=${EMAIL_DEMO}    ${mot_de_passe}=${MOT_DE_PASSE_DEMO}
    ${corps}=    Create Dictionary    email=${email}    mot_de_passe=${mot_de_passe}
    ${reponse}=    POST On Session
    ...    ${SESSION}
    ...    /auth/login
    ...    json=${corps}
    ...    expected_status=200
    RETURN    ${reponse.json()}[jeton]

Entetes Authentifiees
    [Arguments]    ${jeton}
    ${entetes}=    Create Dictionary    Authorization=Bearer ${jeton}
    RETURN    ${entetes}
