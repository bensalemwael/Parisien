*** Comments ***
=============================================================================
 CORRIGE DE L'EXERCICE 5
=============================================================================


*** Settings ***
Documentation       Corrige de l'exercice 5.

Library             RequestsLibrary
Library             Collections
Resource            ../../resources/commun/api.resource
Library             ../../resources/libs/DonneesAbonne.py
Library             ../../resources/libs/FichiersDeDonnees.py

Suite Setup         Preparer La Suite

Test Tags           corrige    exercice05


*** Test Cases ***
5a - Les Trois Tarifs Du Catalogue
    [Template]    Le Tarif Doit Etre
    numerique    1.00
    integral     2.00
    weekend      1.50

5b - Les Durees De Promotion
    [Template]    La Duree De Promotion Doit Etre
    numerique    3
    integral     3
    weekend      2

5c - Les Codes Promo
    [Template]    Le Prix Preleve Doit Etre
    # offre       code promo     prix attendu
    numerique     PARISIEN10     0.90
    integral      ETUDIANT50     1.00
    weekend       PARISIEN10     1.35

5d - Les Emails Invalides
    [Template]    L'Email Doit Etre Refuse
    pas-une-adresse
    sans-arobase.fr
    @sans-partie-locale.fr
    deux@@arobases.fr
    sans-extension@domaine

5e - Lire Le Fichier CSV
    ${dossier}=    Chemin Du Dossier De Donnees
    ${lignes}=    Lire Le Fichier CSV    ${dossier}/codes_promo.csv
    Length Should Be    ${lignes}    8


*** Keywords ***
Preparer La Suite
    Ouvrir La Session API
    Attendre Que L'API Reponde
    Reinitialiser Les Donnees

Le Tarif Doit Etre
    [Arguments]    ${identifiant_offre}    ${prix_attendu}
    ${reponse}=    GET On Session    ${SESSION}    /offres/${identifiant_offre}
    ...    expected_status=200
    Should Be Equal As Numbers    ${reponse.json()}[prix]    ${prix_attendu}
    ...    msg=Le tarif de l'offre ${identifiant_offre} a change

La Duree De Promotion Doit Etre
    [Arguments]    ${identifiant_offre}    ${duree_attendue}
    ${reponse}=    GET On Session    ${SESSION}    /offres/${identifiant_offre}
    ...    expected_status=200
    Should Be Equal As Integers    ${reponse.json()}[duree_promo_mois]    ${duree_attendue}

Le Prix Preleve Doit Etre
    [Arguments]    ${identifiant_offre}    ${code_promo}    ${prix_attendu}
    ${email}=    Generer Un Email Unique    exo5
    ${abonnement}=    Creer Un Abonnement Par L'API
    ...    ${email}    ${MOT_DE_PASSE_DEMO}    ${identifiant_offre}    ${code_promo}
    Should Be Equal As Numbers    ${abonnement}[prix_paye]    ${prix_attendu}
    ...    msg=Offre ${identifiant_offre} + code "${code_promo}" : montant incorrect

L'Email Doit Etre Refuse
    [Arguments]    ${email}
    ${corps}=    Create Dictionary
    ...    email=${email}    mot_de_passe=${MOT_DE_PASSE_DEMO}
    ...    offre=numerique    cgv=${TRUE}
    ${reponse}=    POST On Session    ${SESSION}    /abonnements    json=${corps}
    ...    expected_status=400
    Dictionary Should Contain Key    ${reponse.json()}[details]    email
    ...    msg=L'adresse "${email}" a ete acceptee alors qu'elle est invalide
