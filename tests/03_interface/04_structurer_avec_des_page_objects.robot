*** Comments ***
=============================================================================
 CHAPITRE 3 (fin) - LE PAGE OBJECT, OU POURQUOI VOS TESTS SURVIVRONT
=============================================================================

 Le probleme : le jour ou l'equipe renomme le bouton "Je m'abonne" en
 "Je decouvre", combien de fichiers devez-vous modifier ?

 - Sans page object : autant que de tests qui cliquent dessus. 40, 60...
 - Avec page object : UN SEUL, resources/pages/page_offres.resource.

 Le principe tient en une phrase :

    Un test decrit CE QUE FAIT un abonne.
    Un page object decrit COMMENT on le fait dans cette page-la.

 Un test ne contient donc jamais :
    - de selecteur (id:, css:, xpath:)
    - de "Wait Until ..." (l'attente appartient a la page)
    - d'URL en dur

 Ce fichier montre les deux ecritures cote a cote. Comparez-les, c'est tout
 l'interet du chapitre.
=============================================================================


*** Settings ***
Documentation       Avant / apres : le meme scenario, avec et sans page object.

Library             SeleniumLibrary
Resource            ../../resources/commun/navigateur.resource
Resource            ../../resources/pages/page_offres.resource
Resource            ../../resources/pages/page_inscription.resource
Library             ../../resources/libs/DonneesAbonne.py

Suite Setup         Ouvrir Le Navigateur
Suite Teardown      Fermer Le Navigateur

Test Tags           interface    chapitre03    page_object


*** Test Cases ***
Version Debutante A Ne Pas Reproduire
    [Documentation]    Ca marche. Mais tout y est en dur : l'URL, les
    ...    selecteurs, les attentes. Multipliez ce bloc par 50 tests et
    ...    imaginez le jour du changement de maquette.
    [Tags]    contre_exemple

    Go To    http://127.0.0.1:5055/offres
    Wait Until Element Is Not Visible    id:chargement
    Wait Until Element Is Visible    id:liste-offres
    Click Element    id:choisir-integral
    Wait Until Element Is Visible    id:formulaire-inscription
    Element Should Contain    id:rappel-offre    integral

Version Professionnelle
    [Documentation]    Exactement le meme scenario. Lisible par un chef de
    ...    produit, et insensible aux changements de HTML.
    Aller Sur La Page Des Offres
    Choisir L'Offre    integral
    Wait Until Element Is Visible    ${INSCRIPTION_FORMULAIRE}
    L'Offre Rappelee Doit Etre    integral

Un Scenario Metier Complet Se Lit Comme Une Phrase
    [Documentation]    L'objectif final : un test qu'on peut relire en reunion
    ...    avec l'equipe abonnement sans rien expliquer.
    ${email}=    Generer Un Email Unique    lisible

    Aller Sur La Page Des Offres
    Le Nombre D'Offres Affichees Doit Etre    3
    Le Prix Affiche De L'Offre Doit Etre    numerique    1.00
    L'Offre Doit Etre Sans Engagement    numerique
    L'Offre Doit Etre Avec Engagement    integral

    Choisir L'Offre    numerique
    Remplir Et Valider L'Inscription    ${email}    ${MOT_DE_PASSE_DEMO}
    L'URL Doit Se Terminer Par    /paiement

Les Selecteurs Sont Centralises
    [Documentation]    Les variables de page sont accessibles depuis le test.
    ...    On peut donc s'en servir, sans jamais reecrire un "id:" a la main.
    Aller Sur La Page Des Offres
    Element Should Be Visible    ${OFFRES_LISTE}
    Element Should Not Be Visible    ${OFFRES_CHARGEMENT}
