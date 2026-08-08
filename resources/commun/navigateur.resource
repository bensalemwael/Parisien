*** Settings ***
Documentation       Ouverture et fermeture du navigateur, au meme endroit pour
...                 toute la suite. Un test ne doit jamais appeler "Open Browser"
...                 directement : le jour ou l'on change d'option Chrome, on veut
...                 une seule ligne a modifier.

Library             SeleniumLibrary
Library             OperatingSystem
Resource            ../config/environnement.resource


*** Variables ***
${OPTIONS_COMMUNES}     add_argument("--window-size=1400,1000"); add_argument("--disable-gpu"); add_argument("--disable-dev-shm-usage"); add_argument("--lang=fr-FR")


*** Keywords ***
Ouvrir Le Navigateur
    [Documentation]    Ouvre le navigateur sur l'URL demandee (accueil par defaut)
    ...    et applique les reglages communs.
    [Arguments]    ${url}=${URL_BASE}

    ${sans_interface}=    Convert To Boolean    ${HEADLESS}
    ${options}=    Set Variable    ${OPTIONS_COMMUNES}
    IF    ${sans_interface}
        ${options}=    Set Variable    ${options}; add_argument("--headless=new")
    END

    Open Browser    ${url}    ${NAVIGATEUR}    options=${options}
    Set Selenium Timeout    ${DELAI_SELENIUM}
    Set Selenium Speed    ${VITESSE}

Fermer Le Navigateur
    [Documentation]    A appeler en [Teardown]. Ne plante pas si aucun navigateur
    ...    n'est ouvert : c'est ce qu'on veut dans un teardown.
    Run Keyword And Ignore Error    Close All Browsers

Aller Sur
    [Documentation]    Navigue vers un chemin relatif, par exemple /offres.
    [Arguments]    ${chemin}
    Go To    ${URL_BASE}${chemin}

L'URL Doit Se Terminer Par
    [Documentation]    Attend que la navigation soit terminee AVANT de verifier.
    ...
    ...    Pourquoi cette attente ? "Click Button" rend la main des que le clic
    ...    est envoye, sans attendre la reponse du serveur. Sans attente, on
    ...    lit encore l'URL de la page PRECEDENTE.
    ...
    ...    Ce bug est particulierement vicieux : le test passe quand on le lance
    ...    seul (la machine est disponible, la reponse arrive vite) et echoue une
    ...    fois sur trois dans la suite complete. Ce depot a rencontre le cas
    ...    pour de vrai pendant sa construction.
    [Arguments]    ${fin_attendue}    ${delai}=${DELAI_SELENIUM}
    Wait Until Keyword Succeeds    ${delai}    200 ms
    ...    Verifier La Fin De L'URL    ${fin_attendue}

Verifier La Fin De L'URL
    [Arguments]    ${fin_attendue}
    ${url}=    Get Location
    Should End With    ${url}    ${fin_attendue}
    ...    msg=L'URL courante est ${url}, on attendait une fin en ${fin_attendue}

Le Titre De La Page Doit Etre
    [Arguments]    ${texte_attendu}
    Wait Until Element Is Visible    id:titre-page
    Element Text Should Be    id:titre-page    ${texte_attendu}
