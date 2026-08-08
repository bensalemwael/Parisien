*** Comments ***
=============================================================================
 CHAPITRE 2 (suite) - OU VIT UNE VARIABLE, ET QUI PEUT LA CHANGER
=============================================================================

 Quatre portees, de la plus courte a la plus longue :

    locale    : n'existe que dans le mot-cle ou le test courant (par defaut)
    test    : Set Test Variable    -> visible jusqu'a la fin du test
    suite    : Set Suite Variable    -> visible dans tout le fichier
    globale    : Set Global Variable    -> visible partout (a eviter)

 Regle de conduite : prenez toujours la portee la PLUS COURTE qui marche.
 Une variable globale modifiee par un test change le comportement du test
 suivant, et vous passerez la soiree a comprendre pourquoi la suite ne passe
 que dans un certain ordre.

 Et pour tout ce qui change d'un environnement a l'autre (URL, comptes),
 on ne code pas en dur : on surcharge en ligne de commande.

    robot -v URL_BASE:https://recette.leparisien.fr tests/
    robot --variablefile resources/config/recette.py tests/
=============================================================================


*** Settings ***
Documentation       Portee des variables et surcharge par la ligne de commande.

Library             Collections
Resource            ../../resources/config/environnement.resource

Suite Setup         Preparer Un Compteur De Suite

Test Tags           bases    chapitre02


*** Variables ***
${COMPTEUR_SUITE}       ${0}


*** Test Cases ***
Une Variable Locale Reste Locale
    [Documentation]    ${interne} est cree dans un mot-cle : le test ne le voit pas.
    Creer Une Variable Locale
    Variable Should Not Exist    ${interne}

Une Variable De Test Traverse Les Mots Cles
    [Documentation]    Utile pour transmettre une donnee du corps du test vers
    ...    le teardown, par exemple le numero d'abonnement a supprimer.
    Memoriser Le Numero D'Abonnement    AB-123456
    Should Be Equal    ${NUMERO_EN_COURS}    AB-123456

Le Teardown Voit Les Variables De Test
    [Documentation]    C'est le cas d'usage principal : nettoyer ce que le test
    ...    a cree, meme s'il a echoue en cours de route.
    Memoriser Le Numero D'Abonnement    AB-999999
    [Teardown]    Nettoyer L'Abonnement Cree

Lire Une Variable Surchargeable
    [Documentation]    ${URL_BASE} vient du fichier environnement.resource.
    ...    Lancez ce test avec -v URL_BASE:http://autre-serveur:8080 et
    ...    regardez la valeur changer sans toucher au code.
    Log    URL utilisee : ${URL_BASE}    console=${TRUE}
    Should Not Be Empty    ${URL_BASE}
    Should Start With    ${URL_BASE}    http

Recuperer Une Variable Par Son Nom
    [Documentation]    Quand le nom de la variable est lui-meme dynamique.
    ${valeur}=    Get Variable Value    ${URL_API}    valeur-par-defaut
    Should Contain    ${valeur}    /api/v1

    ${inexistante}=    Get Variable Value    ${VARIABLE_QUI_NEXISTE_PAS}    repli
    Should Be Equal    ${inexistante}    repli

Une Variable De Suite Survit D'Un Test A L'Autre
    [Documentation]    Ce test et le suivant partagent le compteur. C'est
    ...    pratique... et c'est exactement ce qui cree des dependances entre
    ...    tests. A n'utiliser que pour des donnees en lecture seule.
    Incrementer Le Compteur De Suite
    Should Be True    ${COMPTEUR_SUITE} >= 1

Et Le Test Suivant Le Constate
    Incrementer Le Compteur De Suite
    Should Be True    ${COMPTEUR_SUITE} >= 2


*** Keywords ***
Preparer Un Compteur De Suite
    Set Suite Variable    ${COMPTEUR_SUITE}    ${0}

Incrementer Le Compteur De Suite
    ${nouveau}=    Evaluate    ${COMPTEUR_SUITE} + 1
    Set Suite Variable    ${COMPTEUR_SUITE}    ${nouveau}

Creer Une Variable Locale
    ${interne}=    Set Variable    je disparais a la fin de ce mot-cle
    Should Be Equal    ${interne}    je disparais a la fin de ce mot-cle

Memoriser Le Numero D'Abonnement
    [Arguments]    ${numero}
    Set Test Variable    ${NUMERO_EN_COURS}    ${numero}

Nettoyer L'Abonnement Cree
    ${numero}=    Get Variable Value    ${NUMERO_EN_COURS}    ${NONE}
    IF    $numero is not None
        Log    On resilierait ici l'abonnement ${numero}
    ELSE
        Log    Rien a nettoyer
    END
