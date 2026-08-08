*** Comments ***
=============================================================================
 CORRIGE DE L'EXERCICE 4
=============================================================================

 Pour le test 4c, la bonne reponse est d'ajouter ceci dans
 resources/pages/page_compte.resource, section *** Keywords *** :

    L'Offre Affichee Doit Etre
    [Arguments]    ${libelle_attendu}
    Wait Until Element Is Visible    ${COMPTE_OFFRE}
    Element Text Should Be    ${COMPTE_OFFRE}    ${libelle_attendu}

 Toute la question de l'exercice etait de savoir OU il devait aller. La
 reponse : dans le page object de la page concernee, jamais dans le fichier
 de test.

 ATTENTION - le mot-cle est defini plus bas DANS CE FICHIER, uniquement pour
 que le corrige soit executable tel quel sans modifier le depot. Ce n'est PAS
 le bon endroit. Chez vous, il va dans le page object.
=============================================================================


*** Settings ***
Documentation       Corrige de l'exercice 4.

Library             SeleniumLibrary
Library             RequestsLibrary
Library             Collections
Resource            ../../resources/commun/navigateur.resource
Resource            ../../resources/commun/api.resource
Resource            ../../resources/pages/page_offres.resource
Resource            ../../resources/pages/page_inscription.resource
Resource            ../../resources/pages/page_paiement.resource
Resource            ../../resources/pages/page_compte.resource
Library             ../../resources/libs/DonneesAbonne.py

Suite Setup         Preparer La Campagne
Suite Teardown      Fermer Le Navigateur

Test Tags           corrige    exercice04


*** Test Cases ***
4b - La Meme Chose En Lisible
    [Documentation]    Dix lignes, zero selecteur, zero URL, zero attente
    ...    explicite. Et ce test se lit a voix haute en reunion.
    ${email}=    Generer Un Email Unique    exo4

    Aller Sur La Page Des Offres
    Choisir L'Offre    weekend

    Remplir Et Valider L'Inscription    ${email}    ${MOT_DE_PASSE_DEMO}

    Attendre La Page De Paiement
    Le Montant A Regler Doit Etre    1.50
    Payer Avec La Carte

    ${numero}=    L'Abonnement Doit Etre Confirme
    Le Recapitulatif De Confirmation Doit Indiquer
    ...    ${email}    Le Parisien Weekend    1.50

4c - Un Mot Cle Qui Manque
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

L'Offre Affichee Doit Etre
    [Documentation]    MAUVAIS ENDROIT, ET C'EST VOULU.
    ...
    ...    Ce mot-cle parle d'une page : sa place est dans le page object de
    ...    cette page, resources/pages/page_compte.resource. Il est ici
    ...    uniquement pour que ce corrige tourne sans qu'on ait a modifier
    ...    le depot avant de le lancer.
    ...
    ...    Quand vous ferez l'exercice, mettez-le dans le page object.
    [Arguments]    ${libelle_attendu}
    Wait Until Element Is Visible    ${COMPTE_OFFRE}
    Element Text Should Be    ${COMPTE_OFFRE}    ${libelle_attendu}
