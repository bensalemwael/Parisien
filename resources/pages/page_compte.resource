*** Settings ***
Documentation       Pages "Connexion" et "Mon abonnement".

Library             SeleniumLibrary
Resource            ../commun/navigateur.resource


*** Variables ***
${CONNEXION_FORMULAIRE}         id:formulaire-connexion
${CONNEXION_EMAIL}              id:email
${CONNEXION_MOT_DE_PASSE}       id:mot_de_passe
${CONNEXION_BOUTON}             id:bouton-connexion
${CONNEXION_ERREUR}             id:erreur-connexion

${COMPTE_NUMERO}                id:numero-abonnement
${COMPTE_OFFRE}                 id:offre-souscrite
${COMPTE_STATUT}                id:statut-abonnement
${COMPTE_RESILIER}              id:bouton-resilier
${COMPTE_MESSAGE_RESILIE}       id:message-resilie

${NAV_DECONNEXION}              id:lien-deconnexion


*** Keywords ***
Aller Sur La Page De Connexion
    Aller Sur    /connexion
    Wait Until Element Is Visible    ${CONNEXION_FORMULAIRE}

Se Connecter
    [Arguments]    ${email}=${EMAIL_DEMO}    ${mot_de_passe}=${MOT_DE_PASSE_DEMO}
    Input Text    ${CONNEXION_EMAIL}    ${email}
    Input Password    ${CONNEXION_MOT_DE_PASSE}    ${mot_de_passe}
    Click Button    ${CONNEXION_BOUTON}

Se Connecter Avec Un Compte Valide
    [Documentation]    Enchaine navigation + connexion. C'est le raccourci a
    ...    utiliser dans un [Setup] quand la connexion n'est PAS l'objet du test.
    [Arguments]    ${email}=${EMAIL_DEMO}    ${mot_de_passe}=${MOT_DE_PASSE_DEMO}
    Aller Sur La Page De Connexion
    Se Connecter    ${email}    ${mot_de_passe}
    Wait Until Element Is Visible    ${COMPTE_NUMERO}

La Connexion Doit Echouer Avec
    [Arguments]    ${message_attendu}
    Wait Until Element Is Visible    ${CONNEXION_ERREUR}
    Element Text Should Be    ${CONNEXION_ERREUR}    ${message_attendu}

Le Numero D'Abonnement Affiche Doit Etre
    [Arguments]    ${numero_attendu}
    Element Text Should Be    ${COMPTE_NUMERO}    ${numero_attendu}

Le Statut De L'Abonnement Doit Etre
    [Arguments]    ${statut_attendu}
    Wait Until Element Is Visible    ${COMPTE_STATUT}
    Element Text Should Be    ${COMPTE_STATUT}    ${statut_attendu}

# NOTE : le mot-cle "L'Offre Affichee Doit Etre" a ete retire volontairement.
# C'est l'objet de l'exercice 4c : c'est a vous de l'ajouter ici.

Resilier Depuis L'Espace Abonne
    Wait Until Element Is Visible    ${COMPTE_RESILIER}
    Click Button    ${COMPTE_RESILIER}
    Wait Until Element Is Visible    ${COMPTE_MESSAGE_RESILIE}

Le Bouton De Resiliation Ne Doit Plus Etre Propose
    Page Should Not Contain Element    ${COMPTE_RESILIER}

Se Deconnecter
    Click Element    ${NAV_DECONNEXION}
