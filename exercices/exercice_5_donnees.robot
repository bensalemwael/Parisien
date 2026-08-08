*** Comments ***
=============================================================================
 EXERCICE 5 - UN SCENARIO, PLUSIEURS JEUX DE DONNEES
=============================================================================

 Rappel du chapitre 5 :

    [Template]    Mon Mot Cle
    valeur1a    valeur1b
    valeur2a    valeur2b

 Chaque ligne sous [Template] est une execution du mot-cle. Toutes les
 lignes sont jouees, meme si l'une echoue : c'est tout l'interet par
 rapport a une boucle FOR.

 Prerequis : le simulateur doit tourner.
 Corrige : exercices/solutions/exercice_5_donnees.robot
=============================================================================


*** Settings ***
Documentation       Exercice 5 : [Template] et donnees externes.

Library             RequestsLibrary
Library             Collections
Resource            ../resources/commun/api.resource
Library             ../resources/libs/DonneesAbonne.py
Library             ../resources/libs/FichiersDeDonnees.py

Suite Setup         Preparer La Suite

Test Tags           exercice    exercice05


*** Test Cases ***
5a - Les Trois Tarifs Du Catalogue
    [Documentation]    Completez le mot-cle "Le Tarif Doit Etre" en bas du
    ...    fichier, puis remplacez les TODO par les bonnes valeurs.
    [Template]    Le Tarif Doit Etre
    numerique    TODO
    integral     TODO
    weekend      TODO

5b - Les Durees De Promotion
    [Documentation]    Le champ "duree_promo_mois" vaut 3 pour numerique,
    ...    3 pour integral, 2 pour weekend.
    ...    Ecrivez le mot-cle "La Duree De Promotion Doit Etre" et les lignes.
    [Template]    La Duree De Promotion Doit Etre
    numerique    TODO

5c - Les Codes Promo
    [Documentation]    Completez le tableau. Rappel :
    ...    PARISIEN10 = -10 %,    ETUDIANT50 = -50 %
    ...    Offres : numerique 1.00, integral 2.00, weekend 1.50
    [Template]    Le Prix Preleve Doit Etre
    # offre       code promo     prix attendu
    numerique     PARISIEN10     TODO
    integral      ETUDIANT50     TODO
    weekend       PARISIEN10     TODO

5d - Les Emails Invalides
    [Documentation]    Ajoutez au moins trois adresses invalides de votre
    ...    invention. Le mot-cle est deja ecrit.
    [Template]    L'Email Doit Etre Refuse
    pas-une-adresse

5e - Lire Le Fichier CSV
    [Documentation]    Le fichier donnees/codes_promo.csv contient 8 lignes.
    ...    Chargez-le et verifiez qu'il en contient bien 8.
    ...    Indices :
    ...    ${dossier}=    Chemin Du Dossier De Donnees
    ...    ${lignes}=    Lire Le Fichier CSV    ${dossier}/codes_promo.csv
    Fail    TODO : a ecrire


*** Keywords ***
Preparer La Suite
    Ouvrir La Session API
    Attendre Que L'API Reponde
    Reinitialiser Les Donnees

Le Tarif Doit Etre
    [Arguments]    ${identifiant_offre}    ${prix_attendu}
    # TODO : appelez GET /offres/${identifiant_offre} et comparez le champ
    #    "prix" avec ${prix_attendu} (Should Be Equal As Numbers)
    Fail    TODO : mot-cle a completer

La Duree De Promotion Doit Etre
    [Arguments]    ${identifiant_offre}    ${duree_attendue}
    # TODO : meme principe, avec le champ "duree_promo_mois"
    Fail    TODO : mot-cle a completer

Le Prix Preleve Doit Etre
    [Arguments]    ${identifiant_offre}    ${code_promo}    ${prix_attendu}
    # TODO : creez un abonnement avec "Creer Un Abonnement Par L'API" et un
    #    e-mail unique, puis verifiez le champ "prix_paye"
    Fail    TODO : mot-cle a completer

L'Email Doit Etre Refuse
    [Documentation]    Celui-la est deja ecrit : servez-vous en pour 5d.
    [Arguments]    ${email}
    ${corps}=    Create Dictionary
    ...    email=${email}    mot_de_passe=${MOT_DE_PASSE_DEMO}
    ...    offre=numerique    cgv=${TRUE}
    ${reponse}=    POST On Session    ${SESSION}    /abonnements    json=${corps}
    ...    expected_status=400
    Dictionary Should Contain Key    ${reponse.json()}[details]    email
    ...    msg=L'adresse "${email}" a ete acceptee alors qu'elle est invalide
