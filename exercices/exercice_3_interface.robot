*** Comments ***
=============================================================================
 EXERCICE 3 - PILOTER LE NAVIGATEUR
=============================================================================

 Prerequis : le simulateur doit tourner.
    python -m app.server

 Lancement (avec le navigateur visible, c'est plus parlant) :
    robot -v HEADLESS:false -v VITESSE:0.2s --outputdir resultats exercices/exercice_3_interface.robot

 Aide-memoire :
    Wait Until Element Is Visible    id:mon-element
    Click Element    id:mon-bouton
    Input Text    id:champ    valeur
    Input Password    id:motdepasse    valeur
    Select Checkbox    id:case
    Element Text Should Be    id:element    texte attendu
    Element Should Be Visible    id:element
    Page Should Not Contain Element    id:element
    ${valeur}=    Get Text    id:element

 Identifiants utiles dans le simulateur :
    id:choisir-numerique    id:choisir-integral    id:choisir-weekend
    id:email    id:mot_de_passe    id:confirmation    id:code_promo    id:cgv
    id:bouton-continuer    id:erreur-email    id:erreur-cgv
    id:liste-offres    id:chargement    id:titre-page

 Corrige : exercices/solutions/exercice_3_interface.robot
=============================================================================


*** Settings ***
Documentation       Exercice 3 : navigation, attentes et formulaires.

Library             SeleniumLibrary
Resource            ../resources/commun/navigateur.resource
Resource            ../resources/pages/page_offres.resource
Resource            ../resources/pages/page_inscription.resource
Library             ../resources/libs/DonneesAbonne.py

Suite Setup         Ouvrir Le Navigateur
Suite Teardown      Fermer Le Navigateur

Test Tags           exercice    exercice03


*** Test Cases ***
3a - La Page D'Accueil Affiche Le Bon Titre
    [Documentation]    Allez sur "/" et verifiez que id:titre-page contient
    ...    "Abonnez-vous au Parisien".
    ...    Indice : le mot-cle "Aller Sur" prend un chemin, par exemple /offres
    Fail    TODO : a ecrire

3b - Attendre L'Affichage Des Tarifs
    [Documentation]    Allez sur /offres. Le bloc id:chargement est visible au
    ...    depart, puis disparait. Attendez sa disparition, puis attendez que
    ...    id:liste-offres soit visible.
    ...    N'utilisez PAS Sleep.
    Fail    TODO : a ecrire

3c - Le Tarif Affiche De L'Offre Weekend
    [Documentation]    Sur /offres, verifiez que id:prix-weekend affiche
    ...    exactement "1.50 € / mois".
    ...    Pensez a attendre l'affichage avant de lire.
    Fail    TODO : a ecrire

3d - Choisir Une Offre Mene Au Formulaire
    [Documentation]    Sur /offres, cliquez sur id:choisir-integral, puis
    ...    verifiez que id:formulaire-inscription est visible et que
    ...    id:rappel-offre contient "integral".
    Fail    TODO : a ecrire

3e - Un Email Invalide Affiche Le Bon Message
    [Documentation]    Allez sur /inscription?offre=numerique, saisissez
    ...    "bonjour" comme e-mail, un mot de passe valide, cochez les CGV,
    ...    validez, et verifiez le message de id:erreur-email :
    ...    L'adresse e-mail n'est pas valide.
    Fail    TODO : a ecrire

3f - Les CGV Non Cochees Bloquent L'Inscription
    [Documentation]    Meme formulaire, mais SANS cocher les CGV. Verifiez le
    ...    message de id:erreur-cgv :
    ...    Vous devez accepter les conditions generales.
    ...    Indice : le mot-cle "Remplir Et Valider L'Inscription" accepte
    ...    l'argument nomme accepter_cgv=${FALSE}
    Fail    TODO : a ecrire

3g - Une Saisie Correcte Mene Au Paiement
    [Documentation]    Utilisez "Generer Un Email Unique" pour l'adresse, puis
    ...    verifiez que l'on arrive bien sur /paiement.
    ...    Indice : L'URL Doit Se Terminer Par    /paiement
    Fail    TODO : a ecrire
