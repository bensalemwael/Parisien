*** Comments ***
=============================================================================
 CHAPITRE 1 (suite) - PREPARER, NETTOYER, ETIQUETER
=============================================================================

 Trois notions qui separent un script bricole d'une vraie suite de tests :

 1. SETUP    : ce qu'on fait AVANT (mettre le systeme dans un etat connu)
 2. TEARDOWN : ce qu'on fait APRES, meme si le test a echoue (nettoyer)
 3. TAGS    : les etiquettes qui permettent de choisir quoi lancer

 Le teardown est le point le plus important. S'il n'existe pas, un test qui
 echoue laisse le navigateur ouvert, la session active, la donnee en base...
 et il fait echouer les 40 tests suivants. On appelle ca un effet domino,
 et c'est la premiere cause de suites "instables".
=============================================================================


*** Settings ***
Documentation       Setup, teardown et tags : le squelette de toute suite serieuse.

Library             Collections

# Une fois pour toute la suite, au debut et a la fin.
Suite Setup         Preparer La Campagne
Suite Teardown      Cloturer La Campagne
# Avant et apres chaque test.
Test Setup          Preparer Le Test
Test Teardown       Nettoyer Le Test

Test Tags           bases    chapitre01


*** Variables ***
@{ACTIONS_A_NETTOYER}       @{EMPTY}    # liste vide au depart


*** Test Cases ***
Un Test Qui Reussit
    [Documentation]    Regardez le journal (log.html) : setup et teardown
    ...    apparaissent autour du corps du test.
    Simuler Une Action    creation du compte
    Should Not Be Empty    ${ACTIONS_A_NETTOYER}

Un Test Avec Son Propre Setup
    [Documentation]    Le [Setup] local remplace celui declare dans *** Settings ***.
    [Setup]    Log    Ce test prepare son terrain differemment
    Simuler Une Action    souscription

Un Test Etiquete Pour La Campagne De Non Regression
    [Documentation]    On lance ensuite : robot --include smoke tests/
    [Tags]    smoke    critique
    Simuler Une Action    verification du tarif

Un Test Connu Comme Defaillant
    [Documentation]    Le tag "robot:skip-on-failure" marque le test comme
    ...    non bloquant : il apparait en jaune au lieu de faire rougir la CI.
    ...    A utiliser avec parcimonie, et toujours avec un ticket en face.
    [Tags]    robot:skip-on-failure    bug-abo-1234
    Fail    Anomalie connue : le montant du code promo ETUDIANT50 est mal arrondi.


*** Keywords ***
Preparer La Campagne
    Log    Ouverture de la campagne de tests abonnement    console=${TRUE}

Cloturer La Campagne
    Log    Campagne terminee    console=${TRUE}

Preparer Le Test
    [Documentation]    On repart d'une liste vide : chaque test doit etre
    ...    independant des autres et rejouable a l'infini.
    Set Test Variable    @{ACTIONS_A_NETTOYER}    @{EMPTY}

Nettoyer Le Test
    [Documentation]    Ce mot-cle s'execute MEME SI le test a echoue.
    ...    C'est toute sa raison d'etre.
    ${nombre}=    Get Length    ${ACTIONS_A_NETTOYER}
    Log    ${nombre} action(s) a nettoyer : ${ACTIONS_A_NETTOYER}

Simuler Une Action
    [Arguments]    ${libelle}
    Append To List    ${ACTIONS_A_NETTOYER}    ${libelle}
    Log    Action effectuee : ${libelle}
