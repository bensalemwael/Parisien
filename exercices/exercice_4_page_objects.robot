*** Comments ***
=============================================================================
 EXERCICE 4 - REFACTORER UN TEST ILLISIBLE
=============================================================================

 Cet exercice est different des autres : rien n'est casse. Le test "4a"
 fonctionne. Le probleme, c'est qu'il est INMAINTENABLE.

 Votre travail :

   1. Lisez le test 4a. Comptez ce qui devrait vivre ailleurs :
      URL en dur, selecteurs, attentes, valeurs magiques.

   2. Ecrivez le test 4b : le MEME scenario, en n'utilisant que des
      mots-cles des page objects (voir resources/pages/).
      Objectif : plus aucun "id:", "css:", "http://" ni "Wait Until"
      dans le corps du test.

   3. Test 4c : il manque un mot-cle. Ajoutez-le dans le page object
      qui convient (resources/pages/page_compte.resource), pas ici.

 Prerequis : le simulateur doit tourner.
 Corrige : exercices/solutions/exercice_4_page_objects.robot
=============================================================================


*** Settings ***
Documentation       Exercice 4 : du script jetable au test maintenable.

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

Test Tags           exercice    exercice04


*** Test Cases ***
4a - La Version A Ne Pas Garder
    [Documentation]    Ce test passe. Ne le modifiez pas : il sert de point
    ...    de comparaison. Comptez les lignes qui casseront le jour ou le
    ...    HTML changera.
    [Tags]    contre_exemple

    ${email}=    Generer Un Email Unique    exo4

    Go To    http://127.0.0.1:5055/offres
    Wait Until Element Is Not Visible    id:chargement
    Wait Until Element Is Visible    id:liste-offres
    Click Element    id:choisir-weekend

    Wait Until Element Is Visible    id:formulaire-inscription
    Input Text    id:email    ${email}
    Input Password    id:mot_de_passe    Motdepasse1!
    Input Password    id:confirmation    Motdepasse1!
    Select Checkbox    id:cgv
    Click Button    id:bouton-continuer

    Wait Until Element Is Visible    id:formulaire-paiement
    Input Text    id:numero_carte    4242424242424242
    Input Text    id:expiration    12/30
    Input Text    id:cvv    123
    Click Button    id:bouton-payer

    Wait Until Element Is Visible    id:message-succes
    ${numero}=    Get Text    id:numero-abonnement
    Should Match Regexp    ${numero}    ^AB-\\d{6}$

4b - La Meme Chose En Lisible
    [Documentation]    Reecrivez le scenario de 4a avec les mots-cles des
    ...    page objects. Vous devriez tomber a une dizaine de lignes, sans
    ...    aucun selecteur.
    ...
    ...    Mots-cles disponibles :
    ...    Aller Sur La Page Des Offres
    ...    Choisir L'Offre    <offre>
    ...    Remplir Et Valider L'Inscription    <email>    <mot de passe>
    ...    Attendre La Page De Paiement
    ...    Le Montant A Regler Doit Etre    <montant>
    ...    Payer Avec La Carte
    ...    L'Abonnement Doit Etre Confirme    (renvoie le numero)
    Fail    TODO : reecrivez ici le scenario de 4a

4c - Un Mot Cle Qui Manque
    [Documentation]    On veut verifier que l'espace abonne affiche bien le
    ...    libelle de l'offre souscrite.
    ...
    ...    Le mot-cle "L'Offre Affichee Doit Etre" n'existe pas encore.
    ...    Ajoutez-le dans resources/pages/page_compte.resource, PAS ici.
    ...    Il prend un libelle et compare avec ${COMPTE_OFFRE}.
    ...
    ...    Ce test-ci ne doit PAS etre modifie.
    ${email}=    Generer Un Email Unique    exo4c
    Creer Un Abonnement Par L'API    ${email}    ${MOT_DE_PASSE_DEMO}    integral

    Delete All Cookies
    Se Connecter Avec Un Compte Valide    ${email}    ${MOT_DE_PASSE_DEMO}
    L'Offre Affichee Doit Etre    Le Parisien Integral


*** Keywords ***
Preparer La Campagne
    Ouvrir La Session API
    Attendre Que L'API Reponde
    Reinitialiser Les Donnees
    Ouvrir Le Navigateur
