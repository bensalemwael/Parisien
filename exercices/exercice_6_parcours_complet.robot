*** Comments ***
=============================================================================
 EXERCICE 6 - L'EXERCICE DE SYNTHESE
=============================================================================

 Celui-ci ressemble a ce qu'on vous demandera en vrai : "ecris les tests du
 parcours d'abonnement". Il n'y a pas d'indices ligne par ligne, seulement
 le comportement attendu. Servez-vous des chapitres 3, 4 et 6 comme
 reference.

 Prerequis : le simulateur doit tourner.

 Lancement :
    robot --outputdir resultats exercices/exercice_6_parcours_complet.robot

 Corrige : exercices/solutions/exercice_6_parcours_complet.robot
=============================================================================


*** Settings ***
Documentation       Exercice 6 : parcours complets, de la page d'offres a
...                 l'espace abonne.

Library             SeleniumLibrary
Library             RequestsLibrary
Library             Collections
Resource            ../resources/commun/navigateur.resource
Resource            ../resources/commun/api.resource
Resource            ../resources/pages/page_offres.resource
Resource            ../resources/pages/page_inscription.resource
Resource            ../resources/pages/page_paiement.resource
Resource            ../resources/pages/page_compte.resource
Library             ../resources/libs/DonneesAbonne.py

Suite Setup         Preparer La Campagne
Suite Teardown      Fermer Le Navigateur

Test Tags           exercice    exercice06


*** Test Cases ***
6a - Souscrire A L'Offre Weekend De Bout En Bout
    [Documentation]    Scenario a couvrir :
    ...    1. aller sur la page des offres
    ...    2. verifier que le tarif weekend affiche est 1.50
    ...    3. choisir l'offre weekend
    ...    4. creer le compte avec une adresse unique
    ...    5. verifier que le montant a regler est 1.50
    ...    6. payer avec la carte qui fonctionne
    ...    7. verifier la page de confirmation
    ...    8. verifier COTE API que l'abonnement existe, est actif,
    ...    et porte la bonne offre
    Fail    TODO : a ecrire

6b - Une Carte Refusee Ne Cree Aucun Abonnement
    [Documentation]    Scenario a couvrir :
    ...    1. aller jusqu'a la page de paiement (offre au choix)
    ...    2. payer avec ${CARTE_REFUSEE}
    ...    3. verifier le message : "Paiement refuse par votre banque."
    ...    4. verifier qu'on est toujours sur /paiement
    ...    5. verifier qu'aucun compte n'a ete cree :
    ...    un POST /auth/login avec cette adresse doit renvoyer 401
    Fail    TODO : a ecrire

6c - Resilier Un Abonnement Existant
    [Documentation]    Scenario a couvrir :
    ...    1. creer un abonne PAR L'API
    ...    (pas par le tunnel : ce n'est pas ce qu'on teste ici,
    ...    et c'est 200 fois plus rapide)
    ...    2. vider les cookies, se connecter avec ce compte
    ...    3. verifier que le statut affiche est "actif"
    ...    4. resilier depuis l'espace abonne
    ...    5. verifier que le statut affiche devient "resilie"
    ...    6. verifier COTE API que le statut est bien "resilie"
    Fail    TODO : a ecrire

6d - Le Prix Affiche Est Le Prix Preleve
    [Documentation]    Le test qui protege le chiffre d'affaires.
    ...
    ...    Pour l'offre integral avec le code ${PROMO_10}, verifiez que le
    ...    MEME montant apparait :
    ...    - sur la page de paiement
    ...    - sur la page de confirmation
    ...    - dans la reponse de l'API
    ...
    ...    Indice : "Appliquer La Remise" calcule la valeur attendue.
    Fail    TODO : a ecrire

6e - Un Abonne Ne Peut Pas Voir Le Compte D'Un Autre
    [Documentation]    Test de securite.
    ...    1. creer deux abonnes A et B par l'API
    ...    2. se connecter avec A
    ...    3. verifier que le numero affiche est celui de A, et PAS celui de B
    [Tags]    securite
    Fail    TODO : a ecrire


*** Keywords ***
Preparer La Campagne
    Ouvrir La Session API
    Attendre Que L'API Reponde
    Reinitialiser Les Donnees
    Ouvrir Le Navigateur
