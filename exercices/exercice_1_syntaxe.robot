*** Comments ***
=============================================================================
 EXERCICE 1 - LA SYNTAXE DE BASE    (aucun navigateur necessaire)
=============================================================================

 Objectif : ecrire vos premieres assertions et votre premier mot-cle.

 Lancement :
    robot --outputdir resultats exercices/exercice_1_syntaxe.robot

 Les tests echouent tant que vous n'avez pas remplace les lignes marquees
 TODO. C'est normal : un exercice commence toujours en rouge.

 Corrige : exercices/solutions/exercice_1_syntaxe.robot
 Ne l'ouvrez qu'apres avoir vraiment essaye. Chercher soi-meme pendant dix
 minutes apprend plus que lire la reponse en dix secondes.

 Rappel : le separateur entre un mot-cle et ses arguments, c'est AU MOINS
 DEUX ESPACES.
=============================================================================


*** Settings ***
Documentation       Exercice 1 : assertions, variables et mots-cles.

Library             Collections

Test Tags           exercice    exercice01


*** Variables ***
${OFFRE}                integral
&{TARIFS}               numerique=1.00    integral=2.00    weekend=1.50
@{SANS_ENGAGEMENT}      numerique    weekend


*** Test Cases ***
1a - Verifier Une Egalite
    [Documentation]    Verifiez que ${OFFRE} vaut bien "integral".
    ...    Mot-cle a utiliser : Should Be Equal
    Fail    TODO : remplacez cette ligne par votre assertion

1b - Verifier Un Tarif
    [Documentation]    Verifiez que l'offre integral coute 2.00.
    ...    Attention : les valeurs du dictionnaire sont des chaines.
    ...    Mot-cle a utiliser : Should Be Equal As Numbers
    ...    Acces au dictionnaire : ${TARIFS}[integral]
    Fail    TODO : remplacez cette ligne par votre assertion

1c - Verifier Une Appartenance
    [Documentation]    Verifiez que "weekend" fait partie de @{SANS_ENGAGEMENT},
    ...    et que "integral" n'en fait PAS partie.
    ...    Mots-cles : List Should Contain Value / List Should Not Contain Value
    Fail    TODO : deux assertions a ecrire ici

1d - Ecrire Un Mot Cle Qui Renvoie Une Valeur
    [Documentation]    Completez le mot-cle "Libelle Complet" en bas du fichier
    ...    pour qu'il renvoie "Le Parisien Integral" quand on lui passe
    ...    "Integral". Ce test-ci ne doit PAS etre modifie.
    ${libelle}=    Libelle Complet    Integral
    Should Be Equal    ${libelle}    Le Parisien Integral

1e - Ecrire Un Mot Cle Avec Une Condition
    [Documentation]    Completez "Duree D'Engagement" plus bas :
    ...    - "integral"    -> 12
    ...    - toute autre offre    -> 0
    ...    Ce test-ci ne doit PAS etre modifie.
    ${duree}=    Duree D'Engagement    integral
    Should Be Equal As Integers    ${duree}    12

    ${duree}=    Duree D'Engagement    numerique
    Should Be Equal As Integers    ${duree}    0

1f - Verifier Qu'Une Erreur Se Produit
    [Documentation]    Le mot-cle "Controler L'Offre" doit echouer avec le
    ...    message "Offre inconnue : fantome". Ecrivez la verification.
    ...    Mot-cle : Run Keyword And Expect Error
    Fail    TODO : verifiez ici que Controler L'Offre    fantome    echoue bien


*** Keywords ***
Libelle Complet
    [Arguments]    ${nom}
    # TODO : renvoyez "Le Parisien " suivi de ${nom}
    # Indice : RETURN    Le Parisien ${nom}
    Fail    TODO : mot-cle a completer

Duree D'Engagement
    [Arguments]    ${identifiant_offre}
    # TODO : IF / ELSE pour renvoyer 12 ou 0
    Fail    TODO : mot-cle a completer

Controler L'Offre
    [Documentation]    Celui-ci est deja ecrit : servez-vous en dans le test 1f.
    [Arguments]    ${identifiant_offre}
    Dictionary Should Contain Key    ${TARIFS}    ${identifiant_offre}
    ...    msg=Offre inconnue : ${identifiant_offre}
