*** Settings ***
Documentation       Page "Nos offres".
...
...                 Modele "page object" : les selecteurs vivent dans la section
...                 *** Variables ***, les actions dans *** Keywords ***. Un test
...                 ne doit jamais contenir un "id:choisir-integral" en dur.

Library             SeleniumLibrary
Resource            ../commun/navigateur.resource


*** Variables ***
${OFFRES_CHARGEMENT}    id:chargement
${OFFRES_LISTE}         id:liste-offres
${OFFRES_CARTES}        css:[data-test="offre"]


*** Keywords ***
Aller Sur La Page Des Offres
    Aller Sur    /offres
    Attendre L'Affichage Des Offres

Attendre L'Affichage Des Offres
    [Documentation]    Les tarifs arrivent apres un court delai. On attend que la
    ...    liste soit visible : jamais de "Sleep", qui est soit trop court
    ...    (test instable) soit trop long (suite qui traine).
    Wait Until Element Is Not Visible    ${OFFRES_CHARGEMENT}
    Wait Until Element Is Visible    ${OFFRES_LISTE}

Le Nombre D'Offres Affichees Doit Etre
    [Arguments]    ${nombre_attendu}
    Page Should Contain Element    ${OFFRES_CARTES}    limit=${nombre_attendu}

Choisir L'Offre
    [Documentation]    Les selecteurs sont construits par interpolation :
    ...    id:choisir-${identifiant_offre} devient id:choisir-integral.
    [Arguments]    ${identifiant_offre}
    Wait Until Element Is Visible    id:choisir-${identifiant_offre}
    Click Element    id:choisir-${identifiant_offre}

Le Prix Affiche De L'Offre Doit Etre
    [Arguments]    ${identifiant_offre}    ${prix_attendu}
    Element Text Should Be    id:prix-${identifiant_offre}    ${prix_attendu} € / mois
    ...    msg=Le tarif affiche pour l'offre ${identifiant_offre} est incorrect

Le Texte Du Prix De L'Offre
    [Arguments]    ${identifiant_offre}
    ${texte}=    Get Text    id:prix-${identifiant_offre}
    RETURN    ${texte}

L'Offre Doit Etre Sans Engagement
    [Arguments]    ${identifiant_offre}
    Element Text Should Be
    ...    css:#offre-${identifiant_offre} [data-test="offre-engagement"]
    ...    Sans engagement

L'Offre Doit Etre Avec Engagement
    [Arguments]    ${identifiant_offre}
    Element Text Should Be
    ...    css:#offre-${identifiant_offre} [data-test="offre-engagement"]
    ...    Avec engagement 12 mois
