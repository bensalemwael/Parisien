*** Comments ***
=============================================================================
 CHAPITRE 3 (suite) - LE SUJET QUI DECIDE DE LA QUALITE DE VOS TESTS
=============================================================================

 Un test d'interface qui echoue une fois sur dix, on appelle ca un test
 "instable" (flaky). Dans 9 cas sur 10, la cause est la meme : le test a
 agi avant que la page soit prete.

 LA REGLE : on n'attend jamais une DUREE, on attend un ETAT.

     Sleep  3s                                   <- INTERDIT
     Wait Until Element Is Visible  id:liste     <- OUI

 "Sleep 3s" est mauvais deux fois : si la page met 4 s, le test echoue ;
 si elle met 200 ms, vous perdez 2,8 s a chaque execution. Sur une suite
 de 200 tests, ca fait 10 minutes de perdues par campagne.

 La page /offres du simulateur affiche ses tarifs apres 800 ms, expres,
 pour que vous puissiez voir la difference.
=============================================================================


*** Settings ***
Documentation       Attentes explicites : la cle des tests d'interface fiables.

Library             SeleniumLibrary
Library             DateTime
Resource            ../../resources/commun/navigateur.resource
Resource            ../../resources/pages/page_offres.resource

Suite Setup         Ouvrir Le Navigateur
Suite Teardown      Fermer Le Navigateur

Test Tags           interface    chapitre03


*** Test Cases ***
Sans Attente Le Test Echoue
    [Documentation]    Demonstration. On demande un delai de 3 secondes
    ...    (/offres?delai=3000) : la liste existe dans le HTML mais elle est
    ...    encore masquee. Sans attente, le test echoue.
    ...
    ...    C'est une lecon, pas un modele a copier : ici on VERIFIE que
    ...    l'echec se produit.
    Aller Sur    /offres?delai=3000
    Run Keyword And Expect Error
    ...    The element 'id:liste-offres' should be visible, but it is not.
    ...    Element Should Be Visible    id:liste-offres

Avec Une Attente Le Meme Cas Passe
    [Documentation]    Meme page, meme delai de 3 secondes, mais on attend
    ...    l'etat au lieu de supposer qu'il est deja la.
    Aller Sur    /offres?delai=3000
    Wait Until Element Is Visible    id:liste-offres    timeout=10 s
    Element Should Be Visible    id:choisir-integral

Avec Une Attente Explicite Le Test Passe
    [Documentation]    Le mot-cle rend la main DES que la condition est vraie.
    ...    Si la page repond en 100 ms, on ne perd pas 800 ms.
    Aller Sur    /offres
    Wait Until Element Is Visible    id:liste-offres
    Element Should Be Visible    id:choisir-integral

Attendre La Disparition D'Un Indicateur De Chargement
    [Documentation]    L'autre moitie du travail : attendre qu'un spinner
    ...    disparaisse avant de cliquer sur ce qu'il recouvrait.
    Aller Sur    /offres
    Element Should Be Visible    id:chargement
    Wait Until Element Is Not Visible    id:chargement
    Element Should Not Be Visible    id:chargement

Les Differentes Formes D'Attente
    [Documentation]    Le catalogue des mots-cles d'attente les plus utiles.
    Aller Sur    /offres

    Wait Until Page Contains Element    id:liste-offres
    Wait Until Element Is Visible    id:liste-offres
    Wait Until Element Contains    id:prix-integral    2.00
    Wait Until Page Contains    Le Parisien Integral
    Wait Until Element Is Enabled    id:choisir-integral

Definir Un Delai Maximal Sur Une Attente Precise
    [Documentation]    Le delai global vient de Set Selenium Timeout.
    ...    On peut le surcharger ponctuellement avec timeout=.
    Aller Sur    /offres
    Wait Until Element Is Visible    id:liste-offres    timeout=5 s

L'Attente Ne Perd Pas De Temps Inutilement
    [Documentation]    On mesure. La liste apparait vers 0,8 s : l'attente rend
    ...    la main a ce moment-la, PAS au bout des 10 s du delai maximal.
    ...    C'est exactement ce qu'un Sleep 10s ne sait pas faire.
    Aller Sur    /offres

    ${debut}=    Get Current Date
    Wait Until Element Is Visible    id:liste-offres    timeout=10 s
    ${fin}=    Get Current Date
    ${duree}=    Subtract Date From Date    ${fin}    ${debut}

    Log    Attente reelle : ${duree} s    console=${TRUE}
    Should Be True    ${duree} < 5
    ...    msg=L'attente a dure ${duree} s : le mot-cle n'a pas rendu la main tot

Reessayer Une Verification Instable
    [Documentation]    "Wait Until Keyword Succeeds" rejoue n'importe quel
    ...    mot-cle jusqu'a ce qu'il passe. Utile quand la donnee arrive avec
    ...    un decalage (file d'attente, cache, traitement asynchrone).
    Aller Sur    /offres
    Wait Until Keyword Succeeds    10x    200 ms
    ...    Element Text Should Be    id:prix-numerique    1.00 € / mois

Le Page Object Encapsule L'Attente
    [Documentation]    En pratique, on n'ecrit pas l'attente dans le test :
    ...    on la met dans le mot-cle de page. Le test reste lisible et
    ...    personne ne peut oublier d'attendre.
    Aller Sur La Page Des Offres
    Le Nombre D'Offres Affichees Doit Etre    3
