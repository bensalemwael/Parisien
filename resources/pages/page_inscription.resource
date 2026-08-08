*** Settings ***
Documentation       Page "Creez votre compte" (etape 1 du tunnel d'abonnement).

Library             SeleniumLibrary
Resource            ../commun/navigateur.resource


*** Variables ***
${INSCRIPTION_FORMULAIRE}       id:formulaire-inscription
${INSCRIPTION_EMAIL}            id:email
${INSCRIPTION_MOT_DE_PASSE}     id:mot_de_passe
${INSCRIPTION_CONFIRMATION}     id:confirmation
${INSCRIPTION_CODE_PROMO}       id:code_promo
${INSCRIPTION_CGV}              id:cgv
${INSCRIPTION_VALIDER}          id:bouton-continuer
${INSCRIPTION_RAPPEL_OFFRE}     id:rappel-offre

# Messages d'erreur, un par champ
${ERREUR_EMAIL}                 id:erreur-email
${ERREUR_MOT_DE_PASSE}          id:erreur-mot-de-passe
${ERREUR_CONFIRMATION}          id:erreur-confirmation
${ERREUR_CODE_PROMO}            id:erreur-code-promo
${ERREUR_CGV}                   id:erreur-cgv
${RESUME_ERREURS}               id:resume-erreurs


*** Keywords ***
Aller Sur Le Formulaire D'Inscription
    [Arguments]    ${identifiant_offre}
    Aller Sur    /inscription?offre=${identifiant_offre}
    Wait Until Element Is Visible    ${INSCRIPTION_FORMULAIRE}

Saisir Les Informations Du Compte
    [Documentation]    Remplit le formulaire. Les arguments nommes permettent de
    ...    n'ecrire dans le test que ce qui est pertinent pour ce test-la.
    [Arguments]    ${email}    ${mot_de_passe}    ${confirmation}=${None}
    ...    ${code_promo}=${EMPTY}    ${accepter_cgv}=${TRUE}

    ${confirmation}=    Set Variable If
    ...    $confirmation is None
    ...    ${mot_de_passe}
    ...    ${confirmation}

    Input Text    ${INSCRIPTION_EMAIL}    ${email}
    Input Password    ${INSCRIPTION_MOT_DE_PASSE}    ${mot_de_passe}
    Input Password    ${INSCRIPTION_CONFIRMATION}    ${confirmation}

    IF    '${code_promo}' != '${EMPTY}'
        Input Text    ${INSCRIPTION_CODE_PROMO}    ${code_promo}
    END

    IF    ${accepter_cgv}
        Select Checkbox    ${INSCRIPTION_CGV}
    ELSE
        Unselect Checkbox    ${INSCRIPTION_CGV}
    END

Valider L'Inscription
    Click Button    ${INSCRIPTION_VALIDER}

Remplir Et Valider L'Inscription
    [Arguments]    ${email}    ${mot_de_passe}    ${confirmation}=${None}
    ...    ${code_promo}=${EMPTY}    ${accepter_cgv}=${TRUE}
    Saisir Les Informations Du Compte    ${email}    ${mot_de_passe}    ${confirmation}
    ...    ${code_promo}    ${accepter_cgv}
    Valider L'Inscription

L'Offre Rappelee Doit Etre
    [Arguments]    ${identifiant_offre}
    Element Should Contain    ${INSCRIPTION_RAPPEL_OFFRE}    ${identifiant_offre}

Le Message D'Erreur Doit Etre
    [Documentation]    ${champ} vaut email, mot-de-passe, confirmation, code-promo ou cgv.
    [Arguments]    ${champ}    ${message_attendu}
    Wait Until Element Is Visible    id:erreur-${champ}
    Element Text Should Be    id:erreur-${champ}    ${message_attendu}

Aucun Message D'Erreur Ne Doit S'Afficher
    Page Should Not Contain Element    ${RESUME_ERREURS}

Le Formulaire Doit Signaler
    [Arguments]    ${nombre_erreurs}
    Wait Until Element Is Visible    ${RESUME_ERREURS}
    Element Text Should Be    ${RESUME_ERREURS}
    ...    Le formulaire contient ${nombre_erreurs} erreur(s).
