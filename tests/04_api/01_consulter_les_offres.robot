*** Comments ***
=============================================================================
 CHAPITRE 4 - TESTER L'API
=============================================================================

 Pourquoi commencer par l'API alors qu'on teste un site web ?

 Parce qu'un test d'API est 20 a 50 fois plus rapide qu'un test d'interface,
 et qu'il ne casse pas quand un graphiste deplace un bouton. La regle du
 metier : on descend chaque verification au niveau le plus bas possible.
 Le tunnel d'abonnement complet se teste dans le navigateur, mais "l'offre
 integral coute bien 2 euros" se teste en API.

 Prerequis : le simulateur doit tourner.
    python -m app.server

 Lancement :
    robot --outputdir resultats tests/04_api/
=============================================================================


*** Settings ***
Documentation       Lecture du catalogue d'offres via l'API REST.

Library             RequestsLibrary
Library             Collections
Resource            ../../resources/commun/api.resource

Suite Setup         Ouvrir La Session API

Test Tags           api    chapitre04


*** Test Cases ***
Le Catalogue Renvoie Les Trois Offres
    [Documentation]    Premier reflexe sur une API : verifier le code HTTP,
    ...    PUIS le contenu. Un 500 qui renvoie du JSON valide reste un 500.
    ${reponse}=    GET On Session    ${SESSION}    /offres

    Status Should Be    200    ${reponse}
    ${corps}=    Set Variable    ${reponse.json()}
    Should Be Equal As Integers    ${corps}[total]    3
    Length Should Be    ${corps}[offres]    3

Chaque Offre Expose Les Champs Attendus
    [Documentation]    Ce test protege contre une regression silencieuse :
    ...    un developpeur renomme "prix" en "montant" et l'appli mobile casse.
    ${reponse}=    GET On Session    ${SESSION}    /offres    expected_status=200

    FOR    ${offre}    IN    @{reponse.json()}[offres]
        Dictionary Should Contain Key    ${offre}    id
        Dictionary Should Contain Key    ${offre}    libelle
        Dictionary Should Contain Key    ${offre}    prix
        Dictionary Should Contain Key    ${offre}    engagement
        Should Be True    ${offre}[prix] > 0
        ...    msg=L'offre ${offre}[id] a un prix incoherent : ${offre}[prix]
    END

Le Tarif De L'Offre Integral Est De Deux Euros
    [Documentation]    "expected_status=200" fait l'assertion pour vous.
    ...    C'est plus court que Status Should Be, et l'erreur est aussi claire.
    ${reponse}=    GET On Session    ${SESSION}    /offres/integral    expected_status=200

    ${offre}=    Set Variable    ${reponse.json()}
    Should Be Equal    ${offre}[id]    integral
    Should Be Equal As Numbers    ${offre}[prix]    2.00
    Should Be Equal As Numbers    ${offre}[prix_apres]    19.99
    Should Be True    ${offre}[engagement]

Les Offres Sans Engagement Sont Bien Identifiees
    ${reponse}=    GET On Session    ${SESSION}    /offres/numerique    expected_status=200
    Should Not Be True    ${reponse.json()}[engagement]

Une Offre Inconnue Renvoie Une Erreur 404
    [Documentation]    Tester les cas d'erreur vaut aussi cher que tester le
    ...    cas nominal. Ici on verifie le code ET le corps de l'erreur.
    ${reponse}=    GET On Session    ${SESSION}    /offres/formule-fantome
    ...    expected_status=404

    Should Be Equal    ${reponse.json()}[erreur]    offre_introuvable
    Should Be Equal    ${reponse.json()}[id]    formule-fantome

Le Catalogue Repond Rapidement
    [Documentation]    Un controle de performance grossier mais utile en
    ...    non-regression : on detecte le jour ou l'appel passe de 50 ms a 3 s.
    ${reponse}=    GET On Session    ${SESSION}    /offres    expected_status=200
    ${duree}=    Convert To Number    ${reponse.elapsed.total_seconds()}
    Should Be True    ${duree} < 2
    ...    msg=Le catalogue a mis ${duree} s a repondre, c'est trop long
