*** Settings ***
Documentation       Page de paiement (etape 2) et page de confirmation (etape 3).

Library             SeleniumLibrary
Library             ../libs/DonneesAbonne.py
Resource            ../commun/navigateur.resource


*** Variables ***
${PAIEMENT_FORMULAIRE}      id:formulaire-paiement
${PAIEMENT_CARTE}           id:numero_carte
${PAIEMENT_EXPIRATION}      id:expiration
${PAIEMENT_CVV}             id:cvv
${PAIEMENT_BOUTON}          id:bouton-payer
${PAIEMENT_MONTANT}         id:recap-montant
${PAIEMENT_OFFRE}           id:recap-offre
${PAIEMENT_EMAIL}           id:recap-email
${ERREUR_CARTE}             id:erreur-carte
${ERREUR_EXPIRATION}        id:erreur-expiration
${ERREUR_CVV}               id:erreur-cvv

${CONFIRMATION_SUCCES}      id:message-succes
${CONFIRMATION_NUMERO}      id:numero-abonnement
${CONFIRMATION_OFFRE}       id:offre-souscrite
${CONFIRMATION_EMAIL}       id:email-abonne
${CONFIRMATION_MONTANT}     id:montant-preleve


*** Keywords ***
Attendre La Page De Paiement
    Wait Until Element Is Visible    ${PAIEMENT_FORMULAIRE}

Le Montant A Regler Doit Etre
    [Documentation]    On compare des NOMBRES, pas des chaines.
    ...
    ...    "1.8" et "1.80" designent le meme montant, mais
    ...    "Element Text Should Be" les declare differents. Comparer le texte
    ...    brut rend le test dependant du formatage - et du symbole monetaire,
    ...    et de l'espace insecable avant l'euro. Ce n'est pas ce qu'on teste
    ...    ici : on teste un montant.
    ...
    ...    (Comparez avec "Le Prix Affiche De L'Offre Doit Etre", qui verifie
    ...    volontairement le texte exact : la, le formatage EST le sujet.)
    [Arguments]    ${montant_attendu}
    ${texte}=    Get Text    ${PAIEMENT_MONTANT}
    ${affiche}=    Convertir Le Prix En Nombre    ${texte}
    Should Be Equal As Numbers    ${affiche}    ${montant_attendu}
    ...    msg=Montant affiche : "${texte}", attendu : ${montant_attendu} euros

Payer Avec La Carte
    [Arguments]    ${numero}=${CARTE_OK}    ${expiration}=${EXPIRATION_OK}    ${cvv}=${CVV_OK}
    Input Text    ${PAIEMENT_CARTE}    ${numero}
    Input Text    ${PAIEMENT_EXPIRATION}    ${expiration}
    Input Text    ${PAIEMENT_CVV}    ${cvv}
    Click Button    ${PAIEMENT_BOUTON}

Le Paiement Doit Etre Refuse Avec
    [Arguments]    ${message_attendu}
    Wait Until Element Is Visible    ${ERREUR_CARTE}
    Element Text Should Be    ${ERREUR_CARTE}    ${message_attendu}

L'Abonnement Doit Etre Confirme
    [Documentation]    Verifie la page finale et renvoie le numero d'abonnement,
    ...    pour que le test puisse continuer a travailler avec.
    Wait Until Element Is Visible    ${CONFIRMATION_SUCCES}
    Element Should Contain    ${CONFIRMATION_SUCCES}    Votre abonnement est actif
    ${numero}=    Get Text    ${CONFIRMATION_NUMERO}
    Should Match Regexp    ${numero}    ^AB-\\d{6}$
    ...    msg=Le numero d'abonnement n'a pas le format attendu AB-######
    RETURN    ${numero}

Le Recapitulatif De Confirmation Doit Indiquer
    [Arguments]    ${email}    ${offre}    ${montant}
    Element Text Should Be    ${CONFIRMATION_EMAIL}    ${email}
    Element Text Should Be    ${CONFIRMATION_OFFRE}    ${offre}

    ${texte}=    Get Text    ${CONFIRMATION_MONTANT}
    ${preleve}=    Convertir Le Prix En Nombre    ${texte}
    Should Be Equal As Numbers    ${preleve}    ${montant}
    ...    msg=Montant preleve affiche : "${texte}", attendu : ${montant} euros
