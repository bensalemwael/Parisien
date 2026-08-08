*** Comments ***
=============================================================================
 CHAPITRE 3 (suite) - LES FORMULAIRES
=============================================================================

 Le tunnel d'abonnement, c'est avant tout des formulaires. Et sur un
 formulaire, les tests qui rapportent le plus ne sont PAS ceux du cas
 nominal : ce sont ceux des cas d'erreur. Un champ e-mail qui accepte
 "n'importe quoi", c'est un abonne qui ne recevra jamais sa facture.

 Les mots-cles de saisie a connaitre :

    Input Text    champ texte
    Input Password    identique, mais la valeur n'apparait pas dans le journal
    Select Checkbox / Unselect Checkbox
    Select From List By Label / By Value    (listes deroulantes)
    Click Button / Click Element
    Choose File    televersement de fichier

 Input Password n'est pas un detail : sans lui, le mot de passe de recette
 se retrouve en clair dans log.html, qui finit souvent publie par la CI.
=============================================================================


*** Settings ***
Documentation       Saisie, validation et messages d'erreur du formulaire
...                 d'inscription.

Library             SeleniumLibrary
Resource            ../../resources/commun/navigateur.resource
Resource            ../../resources/pages/page_inscription.resource
Library             ../../resources/libs/DonneesAbonne.py

Suite Setup         Preparer La Suite
Suite Teardown      Fermer Le Navigateur
Test Setup          Aller Sur Le Formulaire D'Inscription    integral

Test Tags           interface    chapitre03    formulaire


*** Test Cases ***
Le Formulaire Rappelle L'Offre Choisie
    [Documentation]    Detail metier qui compte : l'abonne doit voir ce qu'il
    ...    achete a chaque etape du tunnel.
    L'Offre Rappelee Doit Etre    integral

Une Saisie Valide Mene A La Page De Paiement
    ${email}=    Generer Un Email Unique    formulaire
    Remplir Et Valider L'Inscription    ${email}    ${MOT_DE_PASSE_DEMO}
    L'URL Doit Se Terminer Par    /paiement

Un Email Invalide Est Refuse
    Remplir Et Valider L'Inscription    pas-une-adresse    ${MOT_DE_PASSE_DEMO}
    Le Message D'Erreur Doit Etre    email    L'adresse e-mail n'est pas valide.
    L'URL Doit Se Terminer Par    /inscription

Un Email Deja Utilise Est Refuse
    [Documentation]    Le compte de demonstration existe toujours : parfait
    ...    pour tester le doublon sans rien creer.
    Remplir Et Valider L'Inscription    ${EMAIL_DEMO}    ${MOT_DE_PASSE_DEMO}
    Le Message D'Erreur Doit Etre    email    Un compte existe deja avec cette adresse.

Un Mot De Passe Trop Faible Est Refuse
    ${email}=    Generer Un Email Unique    faible
    Remplir Et Valider L'Inscription    ${email}    court
    Le Message D'Erreur Doit Etre    mot-de-passe
    ...    8 caracteres minimum, avec une majuscule, un chiffre et un caractere special.

Deux Mots De Passe Differents Sont Refuses
    ${email}=    Generer Un Email Unique    confirmation
    Remplir Et Valider L'Inscription    ${email}    ${MOT_DE_PASSE_DEMO}
    ...    confirmation=UnAutre1!
    Le Message D'Erreur Doit Etre    confirmation    Les deux mots de passe ne correspondent pas.

Les Conditions Generales Sont Obligatoires
    [Documentation]    Exigence legale, pas un caprice : sans acceptation
    ...    explicite des CGV, la vente est attaquable.
    ${email}=    Generer Un Email Unique    cgv
    Remplir Et Valider L'Inscription    ${email}    ${MOT_DE_PASSE_DEMO}
    ...    accepter_cgv=${FALSE}
    Le Message D'Erreur Doit Etre    cgv    Vous devez accepter les conditions generales.

Un Code Promo Inconnu Est Refuse
    ${email}=    Generer Un Email Unique    promo-ko
    Remplir Et Valider L'Inscription    ${email}    ${MOT_DE_PASSE_DEMO}
    ...    code_promo=CODEBIDON
    Le Message D'Erreur Doit Etre    code-promo    Ce code promotionnel n'existe pas.

Un Code Promo Valide Est Accepte
    ${email}=    Generer Un Email Unique    promo-ok
    Remplir Et Valider L'Inscription    ${email}    ${MOT_DE_PASSE_DEMO}
    ...    code_promo=${PROMO_10}
    L'URL Doit Se Terminer Par    /paiement

Toutes Les Erreurs S'Affichent En Une Seule Fois
    [Documentation]    On soumet un formulaire vide : l'utilisateur doit voir
    ...    ses quatre erreurs d'un coup, pas une par une.
    Valider L'Inscription
    Le Formulaire Doit Signaler    3
    Le Message D'Erreur Doit Etre    email    L'adresse e-mail est obligatoire.
    Le Message D'Erreur Doit Etre    mot-de-passe    Le mot de passe est obligatoire.
    Le Message D'Erreur Doit Etre    cgv    Vous devez accepter les conditions generales.

Les Champs Conservent Leur Valeur Apres Une Erreur
    [Documentation]    Rien n'enerve plus un abonne qu'un formulaire qui se
    ...    vide. On verifie que l'e-mail est bien reaffiche.
    Saisir Les Informations Du Compte    saisie@exemple.fr    court
    Valider L'Inscription

    # Sans cette attente, on lit la page AVANT son rechargement et l'element
    # n'existe pas encore. C'est le piege du chapitre precedent, en vrai.
    Wait Until Element Is Visible    ${RESUME_ERREURS}

    ${valeur}=    Get Value    id:email
    Should Be Equal    ${valeur}    saisie@exemple.fr

Le Mot De Passe N'Apparait Pas Dans Le Journal
    [Documentation]    Input Password masque la valeur. Ouvrez log.html apres
    ...    ce test : vous verrez des asterisques, pas le mot de passe.
    ${email}=    Generer Un Email Unique    secret
    Input Text    id:email    ${email}
    Input Password    id:mot_de_passe    UnSecretQuiNeDoitPasFuir1!
    Log    Regardez le journal : la valeur ci-dessus est masquee.


*** Keywords ***
Preparer La Suite
    Reinitialiser Le Simulateur    ${URL_API}
    Ouvrir Le Navigateur
