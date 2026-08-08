*** Comments ***
=============================================================================
 CORRIGE DE L'EXERCICE 1
=============================================================================
 Lancement :
    robot --outputdir resultats exercices/solutions/exercice_1_syntaxe.robot
=============================================================================


*** Settings ***
Documentation       Corrige de l'exercice 1.

Library             Collections

Test Tags           corrige    exercice01


*** Variables ***
${OFFRE}                integral
&{TARIFS}               numerique=1.00    integral=2.00    weekend=1.50
@{SANS_ENGAGEMENT}      numerique    weekend


*** Test Cases ***
1a - Verifier Une Egalite
    Should Be Equal    ${OFFRE}    integral

1b - Verifier Un Tarif
    Should Be Equal As Numbers    ${TARIFS}[integral]    2.00

1c - Verifier Une Appartenance
    List Should Contain Value    ${SANS_ENGAGEMENT}    weekend
    List Should Not Contain Value    ${SANS_ENGAGEMENT}    integral

1d - Ecrire Un Mot Cle Qui Renvoie Une Valeur
    ${libelle}=    Libelle Complet    Integral
    Should Be Equal    ${libelle}    Le Parisien Integral

1e - Ecrire Un Mot Cle Avec Une Condition
    ${duree}=    Duree D'Engagement    integral
    Should Be Equal As Integers    ${duree}    12

    ${duree}=    Duree D'Engagement    numerique
    Should Be Equal As Integers    ${duree}    0

1f - Verifier Qu'Une Erreur Se Produit
    Run Keyword And Expect Error    Offre inconnue : fantome
    ...    Controler L'Offre    fantome


*** Keywords ***
Libelle Complet
    [Arguments]    ${nom}
    RETURN    Le Parisien ${nom}

Duree D'Engagement
    [Arguments]    ${identifiant_offre}
    IF    '${identifiant_offre}' == 'integral'
        RETURN    ${12}
    ELSE
        RETURN    ${0}
    END

Controler L'Offre
    [Arguments]    ${identifiant_offre}
    Dictionary Should Contain Key    ${TARIFS}    ${identifiant_offre}
    ...    msg=Offre inconnue : ${identifiant_offre}
