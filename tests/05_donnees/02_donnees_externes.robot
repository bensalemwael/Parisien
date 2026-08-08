*** Comments ***
=============================================================================
 CHAPITRE 5 (suite) - SORTIR LES DONNEES DU CODE
=============================================================================

 Interet reel : le chef de produit abonnement veut ajouter un code promo au
 plan de test. S'il doit ouvrir un fichier .robot, il ne le fera pas. S'il
 doit ajouter une ligne dans un CSV, il le fera.

 DataDriver lit un fichier (CSV, XLSX...) et CREE UN TEST PAR LIGNE. Le
 rapport affiche un test nomme par la premiere colonne. C'est la difference
 avec une boucle : chaque ligne est un test a part entiere.

 Lancement (comme les autres, rien de special) :
    robot --outputdir resultats tests/05_donnees/02_donnees_externes.robot

 Le fichier de donnees : donnees/tarifs_offres.csv
 Sa premiere ligne declare les colonnes ; le nom de chaque colonne est le
 nom de la variable Robot correspondante.

 -----------------------------------------------------------------------
 DEUX PIEGES QUI COUTENT UNE DEMI-HEURE CHACUN
 -----------------------------------------------------------------------
 1. LE SEPARATEUR. DataDriver utilise par defaut le dialecte "Excel-EU",
    donc le POINT-VIRGULE, pas la virgule. C'est la convention d'Excel en
    France, ce qui tombe bien : le fichier reste editable par l'equipe
    produit. Avec un CSV a virgules, DataDriver ne trouve aucune colonne et
    affiche un message assez obscur :
    ValueError: Unassigned requiered argument detected: ${offre}
    Pour un CSV a virgules, il faut le dire :
    Library    DataDriver    file=...    dialect=unix    delimiter=,

 2. L'ENCODAGE. Par defaut DataDriver lit en cp1252, pas en UTF-8. D'ou le
    "encoding=utf-8" ci-dessous. Sans lui, les accents deviennent illisibles.
=============================================================================


*** Settings ***
Documentation       DataDriver : un test par ligne d'un fichier CSV.

Library             RequestsLibrary
Library             Collections
Library             DataDriver    file=../../donnees/tarifs_offres.csv    encoding=utf-8
Resource            ../../resources/commun/api.resource

Suite Setup         Preparer La Suite
Test Template       Le Tarif Et L'Engagement De L'Offre Doivent Etre

Test Tags           donnees    chapitre05


*** Test Cases ***
# Ce test unique n'est jamais execute tel quel : DataDriver le remplace par
# un test par ligne du CSV. Les valeurs ci-dessous sont de simples bouchons.
Modele Remplace Par DataDriver    bouchon    bouchon    bouchon


*** Keywords ***
Preparer La Suite
    Ouvrir La Session API
    Attendre Que L'API Reponde

Le Tarif Et L'Engagement De L'Offre Doivent Etre
    [Arguments]    ${offre}    ${prix_attendu}    ${avec_engagement}
    ${reponse}=    GET On Session    ${SESSION}    /offres/${offre}    expected_status=200

    Should Be Equal As Numbers    ${reponse.json()}[prix]    ${prix_attendu}
    ...    msg=Le tarif de l'offre ${offre} a change

    # Le CSV ne contient que du texte : "True" est une chaine, pas un booleen.
    # C'est un piege classique, il faut convertir explicitement.
    ${engagement_attendu}=    Convert To Boolean    ${avec_engagement}
    Should Be Equal    ${reponse.json()}[engagement]    ${engagement_attendu}
    ...    msg=L'engagement de l'offre ${offre} ne correspond pas au plan de test
