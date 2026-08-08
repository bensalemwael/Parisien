*** Comments ***
=============================================================================
 CHAPITRE 5 (fin) - LIRE SES PROPRES FICHIERS DE DONNEES
=============================================================================

 DataDriver impose son format (la colonne "*** Test Cases ***"). Quand vous
 recevez un CSV metier tel quel - un export du back-office abonnement, par
 exemple - il est souvent plus simple de le lire vous-meme.

 Trois lignes de Python dans une librairie maison, et vous pilotez vos
 tests avec le fichier que l'equipe produit vous a envoye, sans le
 retoucher.

 Voir aussi resources/config/recette.yaml : le meme principe applique a la
 CONFIGURATION plutot qu'aux donnees de test.
    robot --variablefile resources/config/recette.yaml tests/
=============================================================================


*** Settings ***
Documentation       Charger un CSV metier avec une librairie Python maison.

Library             RequestsLibrary
Library             Collections
Resource            ../../resources/commun/api.resource
Library             ../../resources/libs/DonneesAbonne.py
Library             ../../resources/libs/FichiersDeDonnees.py

Suite Setup         Preparer La Suite

Test Tags           donnees    chapitre05


*** Test Cases ***
Le Fichier De Codes Promo Est Lisible
    [Documentation]    On verifie d'abord le fichier lui-meme. Un plan de test
    ...    vide qui ne teste rien est pire qu'un test rouge : il rassure a tort.
    ${lignes}=    Lire Le Fichier CSV    ${FICHIER_PROMOS}
    Should Not Be Empty    ${lignes}
    Length Should Be    ${lignes}    8

    ${premiere}=    Set Variable    ${lignes}[0]
    Dictionary Should Contain Key    ${premiere}    offre
    Dictionary Should Contain Key    ${premiere}    code_promo
    Dictionary Should Contain Key    ${premiere}    prix_attendu

Tous Les Codes Promo Du Fichier Appliquent La Bonne Remise
    [Documentation]    Une boucle sur le fichier. Contrairement a [Template],
    ...    le premier echec arrete tout : on ajoute donc le detail de la ligne
    ...    dans le message d'erreur, pour savoir laquelle a casse.
    ${lignes}=    Lire Le Fichier CSV    ${FICHIER_PROMOS}

    FOR    ${ligne}    IN    @{lignes}
        ${email}=    Generer Un Email Unique    csv
        ${abonnement}=    Creer Un Abonnement Par L'API
        ...    ${email}    ${MOT_DE_PASSE_DEMO}    ${ligne}[offre]    ${ligne}[code_promo]

        Should Be Equal As Numbers
        ...    ${abonnement}[prix_paye]
        ...    ${ligne}[prix_attendu]
        ...    msg=Ligne du CSV : offre=${ligne}[offre], code="${ligne}[code_promo]", attendu=${ligne}[prix_attendu]
    END

Toutes Les Offres Du Fichier Existent Vraiment
    [Documentation]    Controle de coherence entre le plan de test et l'API.
    ...    Le jour ou l'offre "weekend" est retiree du catalogue, ce test
    ...    vous previent au lieu de laisser des tests passer dans le vide.
    ${lignes}=    Lire Le Fichier CSV    ${FICHIER_PROMOS}
    ${catalogue}=    Recuperer Les Offres

    ${identifiants}=    Create List
    FOR    ${offre}    IN    @{catalogue}[offres]
        Append To List    ${identifiants}    ${offre}[id]
    END

    FOR    ${ligne}    IN    @{lignes}
        List Should Contain Value    ${identifiants}    ${ligne}[offre]
        ...    msg=Le fichier de test cite l'offre "${ligne}[offre]", absente du catalogue
    END


*** Keywords ***
Preparer La Suite
    ${dossier}=    Chemin Du Dossier De Donnees
    Set Suite Variable    ${FICHIER_PROMOS}    ${dossier}/codes_promo.csv
    Ouvrir La Session API
    Attendre Que L'API Reponde
    Reinitialiser Les Donnees
