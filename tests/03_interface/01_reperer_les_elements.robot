*** Comments ***
=============================================================================
 CHAPITRE 3 - PILOTER UN NAVIGATEUR
=============================================================================

 Prerequis : le simulateur doit tourner.
    python -m app.server

 Lancement :
    robot --outputdir resultats tests/03_interface/

 Pour VOIR le navigateur travailler (tres utile au debut) :
    robot -v HEADLESS:false -v VITESSE:0.3s tests/03_interface/

 -----------------------------------------------------------------------
 REPERER UN ELEMENT : LA COMPETENCE NUMERO UN
 -----------------------------------------------------------------------
 Un test d'interface passe 90 % de son temps a designer des elements.
 SeleniumLibrary comprend plusieurs strategies, prefixees par "strategie:" :

     id:mon-champ                  le plus rapide, le plus stable
     name:email                    attribut name
     css:[data-test="bouton"]      puissant et lisible
     xpath://button[text()="Ok"]   le plus expressif, le plus fragile
     link:Nos offres               texte exact d'un lien
     partial link:offres           texte partiel d'un lien

 ORDRE DE PREFERENCE, a appliquer sans etat d'ame :

    1. id, s'il existe et qu'il est stable
    2. un attribut pose expres pour les tests : data-test, data-testid
    3. un selecteur CSS simple
    4. XPath, en dernier recours

 A FUIR : les XPath "absolus" du type /html/body/div[3]/div/form/input[2].
 Le premier developpeur qui ajoute une div casse vos 40 tests. Si aucun
 identifiant stable n'existe, la bonne reponse n'est pas un XPath acrobatique,
 c'est de DEMANDER aux developpeurs d'ajouter un data-test. C'est une demande
 legitime et normale dans une equipe qui teste.
=============================================================================


*** Settings ***
Documentation       Ouvrir un navigateur, naviguer, designer des elements.

Library             SeleniumLibrary
Resource            ../../resources/commun/navigateur.resource

Suite Setup         Ouvrir Le Navigateur
Suite Teardown      Fermer Le Navigateur
Test Setup          Aller Sur    /

Test Tags           interface    chapitre03


*** Test Cases ***
La Page D'Accueil S'Affiche
    [Documentation]    Deux verifications differentes : le titre de l'onglet
    ...    (Title Should Be) et un titre dans la page (Element Text Should Be).
    Title Should Be    Accueil | Abonnement (simulateur)
    Element Text Should Be    id:titre-page    Abonnez-vous au Parisien

Designer Un Element De Six Facons
    [Documentation]    Le meme bouton, six selecteurs. Tous fonctionnent ;
    ...    ils ne se valent pas pour autant.
    Page Should Contain Element    id:bouton-decouvrir
    Page Should Contain Element    css:#bouton-decouvrir
    Page Should Contain Element    css:[data-test="cta-offres"]
    Page Should Contain Element    link:Decouvrir les offres
    Page Should Contain Element    partial link:Decouvrir
    Page Should Contain Element    xpath://a[@id="bouton-decouvrir"]

Sans Prefixe Robot Devine
    [Documentation]    Sans "strategie:", SeleniumLibrary essaie id puis name.
    ...    Ca marche, mais soyez explicite : le lecteur de votre test ne
    ...    devrait pas avoir a deviner.
    Page Should Contain Element    bouton-decouvrir

Lire Le Contenu D'Un Element
    ${titre}=    Get Text    id:titre-page
    Should Be Equal    ${titre}    Abonnez-vous au Parisien

    ${lien}=    Get Element Attribute    id:bouton-decouvrir    href
    Should End With    ${lien}    /offres

Compter Des Elements
    [Documentation]    "limit=" est la facon la plus lisible de verifier un
    ...    nombre d'elements. Sans limit, le mot-cle passe des qu'il y en a un.
    Page Should Contain Element    css:.argument    limit=3

    ${arguments}=    Get WebElements    css:.argument
    Length Should Be    ${arguments}    3

Cliquer Et Verifier Le Changement De Page
    Click Element    id:bouton-decouvrir
    L'URL Doit Se Terminer Par    /offres
    Le Titre De La Page Doit Etre    Choisissez votre formule

Naviguer Par Le Menu
    Click Element    id:lien-offres
    L'URL Doit Se Terminer Par    /offres

    Click Element    id:lien-connexion
    L'URL Doit Se Terminer Par    /connexion

    # Le navigateur a un bouton "precedent", vos tests aussi.
    Go Back
    L'URL Doit Se Terminer Par    /offres

Verifier Qu'Un Element Est Absent
    [Documentation]    Tant qu'on n'est pas connecte, le lien "Mon compte"
    ...    ne doit pas exister. Verifier une ABSENCE est aussi important
    ...    que verifier une presence.
    Page Should Not Contain Element    id:lien-mon-compte
    Page Should Contain Element    id:lien-connexion

Prendre Une Capture D'Ecran
    [Documentation]    Une capture s'incruste dans le journal HTML.
    ...    SeleniumLibrary en prend une automatiquement a chaque echec :
    ...    ouvrez log.html apres un test rouge, l'image y est.
    Capture Page Screenshot    accueil-{index}.png
