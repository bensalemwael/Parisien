*** Comments ***
=============================================================================
 CHAPITRE 6 (fin) - ESPACE ABONNE ET RESILIATION
=============================================================================

 Demonstration d'un principe qui change la vie d'une suite de tests :

    ON PREPARE PAR L'API, ON TESTE PAR L'INTERFACE.

 Pour tester la resiliation, il faut un abonne actif. Deux facons :

    a) rejouer tout le tunnel dans le navigateur    -> environ 8 secondes
    b) creer l'abonne par un POST /abonnements    -> environ 30 millisecondes

 La (b) est 200 fois plus rapide ET plus fiable : si le tunnel de paiement
 casse, ce test-ci continue de dire la verite sur la resiliation. Un test ne
 doit echouer que pour la raison qu'il annonce.

 La resiliation est aussi un sujet reglementaire (loi sur la resiliation en
 trois clics) : c'est typiquement une fonctionnalite qu'on veut couverte.
=============================================================================


*** Settings ***
Documentation       Consultation de l'espace abonne et resiliation.

Library             SeleniumLibrary
Library             RequestsLibrary
Library             Collections
Resource            ../../resources/commun/navigateur.resource
Resource            ../../resources/commun/api.resource
Resource            ../../resources/pages/page_compte.resource
Library             ../../resources/libs/DonneesAbonne.py

Suite Setup         Preparer La Campagne
Suite Teardown      Fermer Le Navigateur
Test Setup          Creer Un Abonne Actif

Test Tags           parcours    chapitre06    e2e


*** Test Cases ***
L'Espace Abonne Affiche Le Bon Abonnement
    Se Connecter Avec Un Compte Valide    ${EMAIL_COURANT}    ${MOT_DE_PASSE_DEMO}
    Le Numero D'Abonnement Affiche Doit Etre    ${NUMERO_COURANT}
    Le Statut De L'Abonnement Doit Etre    actif
    Element Text Should Be    ${COMPTE_OFFRE}    Le Parisien Integral

Resilier Depuis Son Espace Abonne
    [Documentation]    Le parcours de resiliation, verifie a l'ecran ET en base.
    [Tags]    smoke    critique

    Se Connecter Avec Un Compte Valide    ${EMAIL_COURANT}    ${MOT_DE_PASSE_DEMO}
    Le Statut De L'Abonnement Doit Etre    actif

    Resilier Depuis L'Espace Abonne

    Le Statut De L'Abonnement Doit Etre    resilie
    Le Bouton De Resiliation Ne Doit Plus Etre Propose

    ${abonnement}=    Lire Un Abonnement    ${NUMERO_COURANT}
    Should Be Equal    ${abonnement}[statut]    resilie
    ...    msg=L'ecran annonce la resiliation mais le serveur ne l'a pas enregistree

Un Abonnement Resilie Reste Consultable
    [Documentation]    Apres resiliation, l'abonne doit continuer a voir son
    ...    historique. On verifie qu'on ne lui a pas simplement ferme la porte.
    Resilier Un Abonnement Par L'API    ${NUMERO_COURANT}

    Se Connecter Avec Un Compte Valide    ${EMAIL_COURANT}    ${MOT_DE_PASSE_DEMO}
    Le Numero D'Abonnement Affiche Doit Etre    ${NUMERO_COURANT}
    Le Statut De L'Abonnement Doit Etre    resilie
    Element Should Be Visible    ${COMPTE_MESSAGE_RESILIE}

Un Mot De Passe Errone Refuse La Connexion
    [Documentation]    Ce test n'a pas besoin de l'abonne cree en [Setup],
    ...    mais le [Setup] ne coute presque rien : on prefere l'uniformite.
    Aller Sur La Page De Connexion
    Se Connecter    ${EMAIL_COURANT}    CeNestPasLeBon1!
    La Connexion Doit Echouer Avec    Identifiants incorrects. Veuillez reessayer.

Un Compte Inconnu Refuse La Connexion Avec Le Meme Message
    [Documentation]    Le message doit etre IDENTIQUE a celui du mot de passe
    ...    errone. Sinon on offre un moyen de savoir quelles adresses sont
    ...    abonnees au Parisien : c'est une fuite de donnees personnelles.
    [Tags]    securite
    Aller Sur La Page De Connexion
    Se Connecter    inconnu-total@exemple.fr    ${MOT_DE_PASSE_DEMO}
    La Connexion Doit Echouer Avec    Identifiants incorrects. Veuillez reessayer.

L'Espace Abonne Est Inaccessible Sans Connexion
    [Documentation]    Controle d'acces : une URL directe ne doit pas suffire.
    [Tags]    securite
    Aller Sur    /mon-compte
    L'URL Doit Se Terminer Par    /connexion
    Page Should Not Contain Element    ${COMPTE_NUMERO}

La Deconnexion Coupe Bien L'Acces
    [Tags]    securite
    Se Connecter Avec Un Compte Valide    ${EMAIL_COURANT}    ${MOT_DE_PASSE_DEMO}
    Se Deconnecter

    Aller Sur    /mon-compte
    L'URL Doit Se Terminer Par    /connexion


*** Keywords ***
Preparer La Campagne
    Ouvrir La Session API
    Attendre Que L'API Reponde
    Reinitialiser Les Donnees
    Ouvrir Le Navigateur

Creer Un Abonne Actif
    [Documentation]    Prepare un abonne frais par l'API, puis vide la session
    ...    du navigateur pour que chaque test reparte deconnecte.
    ...
    ...    Delete All Cookies est le detail qu'on oublie : sans lui, le test
    ...    precedent laisse sa session ouverte et le suivant se retrouve
    ...    connecte sous une autre identite.
    ${email}=    Generer Un Email Unique    abonne
    ${abonnement}=    Creer Un Abonnement Par L'API
    ...    ${email}    ${MOT_DE_PASSE_DEMO}    integral

    Set Test Variable    ${EMAIL_COURANT}    ${email}
    Set Test Variable    ${NUMERO_COURANT}    ${abonnement}[numero]

    Delete All Cookies
