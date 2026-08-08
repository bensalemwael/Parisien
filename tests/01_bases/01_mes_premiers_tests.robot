*** Comments ***
=============================================================================
 CHAPITRE 1 - LA SYNTAXE, RIEN QUE LA SYNTAXE
=============================================================================

 Ni navigateur ni API ici : on apprend d'abord a lire et ecrire du Robot.

 Pour lancer ce fichier :

    robot --outputdir resultats tests/01_bases/01_mes_premiers_tests.robot

 LA REGLE QUI FAIT PERDRE 2 HEURES A TOUT LE MONDE LE PREMIER JOUR :
 le separateur entre un mot-cle et son argument, c'est AU MOINS DEUX
 ESPACES. Un seul espace fait partie du nom du mot-cle. Dans ce depot on
 utilise 4 espaces partout. Configurez votre editeur pour afficher les
 espaces, vous vous eviterez bien des surprises.
=============================================================================


*** Settings ***
Documentation       Premiers pas : structure d'un fichier, mots-cles, assertions.
...                 Chaque test de ce fichier est volontairement minuscule.

Library             String

# Ces deux lignes s'executent avant et apres CHAQUE test du fichier.
Test Setup          Log    --- Debut du test ---
Test Teardown       Log    --- Fin du test ---

# Un tag = une etiquette. Elle sert a filtrer : robot --include bases tests/
Test Tags           bases    chapitre01


*** Variables ***
# Une variable scalaire. Le nom est libre, la convention est MAJUSCULES.
${NOM_DU_JOURNAL}       Le Parisien
${PRIX_NUMERIQUE}       1.00


*** Test Cases ***
Un Test Qui Ne Fait Rien Passe Quand Meme
    [Documentation]    Un test sans assertion est un test qui passe toujours.
    ...    Autrement dit : un test inutile. On commence par la pour bien voir
    ...    que Robot n'invente rien, il execute ce qu'on ecrit.
    Log    Bonjour depuis Robot Framework

Comparer Deux Valeurs
    [Documentation]    "Should Be Equal" est l'assertion de base.
    ...    Elle echoue si les deux valeurs different.
    Should Be Equal    ${NOM_DU_JOURNAL}    Le Parisien

Comparer Des Nombres
    [Documentation]    Attention : ${PRIX_NUMERIQUE} est une CHAINE "1.00".
    ...    Pour comparer des nombres, on convertit d'abord.
    ${prix}=    Convert To Number    ${PRIX_NUMERIQUE}
    Should Be Equal As Numbers    ${prix}    1.0
    Should Be True    ${prix} < 2

Verifier Le Contenu D'Un Texte
    [Documentation]    Les assertions de chaine les plus utiles au quotidien.
    ${titre}=    Set Variable    Abonnez-vous au Parisien
    Should Contain    ${titre}    Parisien
    Should Start With    ${titre}    Abonnez
    Should Not Contain    ${titre}    Erreur
    Length Should Be    ${NOM_DU_JOURNAL}    11

Appeler Mon Propre Mot Cle
    [Documentation]    Un mot-cle, c'est simplement une suite d'etapes a laquelle
    ...    on donne un nom. C'est ce qui rend un test lisible par un non-technicien.
    Le Prix De L'Offre    numerique    doit etre    1.00

Un Mot Cle Qui Renvoie Une Valeur
    ${libelle}=    Construire Le Libelle De L'Offre    Numerique
    Should Be Equal    ${libelle}    Le Parisien Numerique

Verifier Qu'Une Erreur Se Produit Bien
    [Documentation]    Tester qu'un echec ARRIVE fait partie du metier :
    ...    un formulaire doit refuser une saisie invalide.
    Run Keyword And Expect Error
    ...    Le prix ne peut pas etre negatif.
    ...    Controler Le Prix    -5

Ignorer Un Test Volontairement
    [Documentation]    "Skip" sert quand une fonctionnalite n'est pas encore
    ...    livree. C'est plus honnete que de commenter le test : il reste
    ...    visible dans le rapport, en jaune.
    [Tags]    a_faire
    Skip    Le paiement en 3 fois n'est pas encore disponible en recette.


*** Keywords ***
Le Prix De L'Offre
    [Documentation]    Les arguments se declarent avec [Arguments].
    ...    Le deuxieme argument "doit etre" ne sert a rien techniquement :
    ...    il rend juste l'appel lisible comme une phrase. C'est une pratique
    ...    courante et assumee en Robot.
    [Arguments]    ${identifiant_offre}    ${liaison}    ${prix_attendu}

    ${prix}=    Tarif Mensuel    ${identifiant_offre}
    Should Be Equal As Numbers    ${prix}    ${prix_attendu}
    ...    msg=Le tarif de l'offre ${identifiant_offre} n'est pas celui attendu

Tarif Mensuel
    [Arguments]    ${identifiant_offre}
    # IF / ELSE IF / ELSE : la syntaxe moderne, depuis Robot Framework 4.
    IF    '${identifiant_offre}' == 'numerique'
        RETURN    1.00
    ELSE IF    '${identifiant_offre}' == 'integral'
        RETURN    2.00
    ELSE IF    '${identifiant_offre}' == 'weekend'
        RETURN    1.50
    ELSE
        Fail    Offre inconnue : ${identifiant_offre}
    END

Construire Le Libelle De L'Offre
    [Arguments]    ${nom}
    # RETURN renvoie une valeur a l'appelant (remplace l'ancien [Return]).
    RETURN    ${NOM_DU_JOURNAL} ${nom}

Controler Le Prix
    [Arguments]    ${prix}
    IF    ${prix} < 0
        Fail    Le prix ne peut pas etre negatif.
    END
