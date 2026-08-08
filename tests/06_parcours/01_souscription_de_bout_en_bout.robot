*** Comments ***
=============================================================================
 CHAPITRE 6 - LE PARCOURS COMPLET
=============================================================================

 On assemble tout : page objects, donnees generees, API pour preparer le
 terrain, verifications metier.

 Ces tests-la sont les plus precieux (ils valident que l'abonne peut
 vraiment payer) et les plus couteux (lents, fragiles). D'ou la regle de
 dosage, connue sous le nom de "pyramide des tests" :

    beaucoup de tests d'API    (rapides, cibles)
    quelques parcours d'interface (lents, mais ils valident l'essentiel)

 Concretement, pour l'abonnement : UN parcours complet par offre, et toutes
 les regles de tarif, de mot de passe et d'e-mail testees en API.

 Autre principe applique ici : on ne passe par l'interface QUE pour ce qu'on
 veut reellement tester. Pour verifier la resiliation, on cree l'abonne par
 l'API en une seconde au lieu de rejouer le tunnel entier.
=============================================================================


*** Settings ***
Documentation       Parcours d'abonnement complet, de la page d'offres au
...                 paiement confirme.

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

Test Tags           parcours    chapitre06    e2e


*** Test Cases ***
Souscrire A L'Offre Numerique Du Debut A La Fin
    [Documentation]    Le parcours de reference. Si celui-ci echoue, plus
    ...    personne ne peut s'abonner : c'est le test a lancer en premier
    ...    apres chaque mise en production.
    [Tags]    smoke    critique

    ${email}=    Generer Un Email Unique    parcours
    ${expiration}=    Date D'Expiration Future

    # 1. Choix de l'offre
    Aller Sur La Page Des Offres
    Le Prix Affiche De L'Offre Doit Etre    numerique    1.00
    Choisir L'Offre    numerique

    # 2. Creation du compte
    L'Offre Rappelee Doit Etre    numerique
    Remplir Et Valider L'Inscription    ${email}    ${MOT_DE_PASSE_DEMO}

    # 3. Paiement
    Attendre La Page De Paiement
    Le Montant A Regler Doit Etre    1.00
    Payer Avec La Carte    ${CARTE_OK}    ${expiration}    ${CVV_OK}

    # 4. Confirmation
    ${numero}=    L'Abonnement Doit Etre Confirme
    Le Recapitulatif De Confirmation Doit Indiquer
    ...    ${email}    Le Parisien Numerique    1.00

    # 5. Et on verifie cote serveur, pas seulement a l'ecran.
    #    Une page verte ne prouve pas que la donnee a ete enregistree.
    ${abonnement}=    Lire Un Abonnement    ${numero}
    Should Be Equal    ${abonnement}[email]    ${email}
    Should Be Equal    ${abonnement}[statut]    actif
    Should Be Equal    ${abonnement}[offre]    numerique

Souscrire Avec Un Code Promo Applique La Remise Jusqu'Au Prelevement
    [Documentation]    On suit le montant sur les trois ecrans : il ne doit
    ...    jamais changer entre ce qui est annonce et ce qui est preleve.
    ...    C'est le genre d'ecart qui finit en reclamation client.

    ${email}=    Generer Un Email Unique    remise
    ${attendu}=    Appliquer La Remise    2.00    10

    Aller Sur La Page Des Offres
    Choisir L'Offre    integral
    Remplir Et Valider L'Inscription    ${email}    ${MOT_DE_PASSE_DEMO}
    ...    code_promo=${PROMO_10}

    Attendre La Page De Paiement
    Le Montant A Regler Doit Etre    ${attendu}
    Payer Avec La Carte

    ${numero}=    L'Abonnement Doit Etre Confirme
    ${abonnement}=    Lire Un Abonnement    ${numero}
    Should Be Equal As Numbers    ${abonnement}[prix_paye]    ${attendu}
    ...    msg=Le montant preleve ne correspond pas au montant annonce

Une Carte Refusee N'Ouvre Aucun Abonnement
    [Documentation]    Le test le plus important de la page de paiement :
    ...    verifier qu'un echec de paiement ne cree PAS d'abonnement.
    ...    Un abonnement actif non paye, c'est une perte seche.

    ${email}=    Generer Un Email Unique    refus

    Aller Sur La Page Des Offres
    Choisir L'Offre    weekend
    Remplir Et Valider L'Inscription    ${email}    ${MOT_DE_PASSE_DEMO}

    Attendre La Page De Paiement
    Payer Avec La Carte    ${CARTE_REFUSEE}
    Le Paiement Doit Etre Refuse Avec    Paiement refuse par votre banque.

    # On reste sur le paiement : pas de page de confirmation.
    L'URL Doit Se Terminer Par    /paiement
    Page Should Not Contain Element    id:numero-abonnement

    # Et surtout : aucun compte n'a ete cree cote serveur.
    Le Compte Ne Doit Pas Exister    ${email}

Un Numero De Carte Mal Forme Est Refuse Avant Tout Appel Bancaire
    ${email}=    Generer Un Email Unique    carte-ko

    Aller Sur La Page Des Offres
    Choisir L'Offre    numerique
    Remplir Et Valider L'Inscription    ${email}    ${MOT_DE_PASSE_DEMO}

    Attendre La Page De Paiement
    Payer Avec La Carte    1234    12/30    123
    Le Paiement Doit Etre Refuse Avec    Le numero de carte doit contenir 16 chiffres.

Une Date D'Expiration Invalide Est Refusee
    ${email}=    Generer Un Email Unique    expiration-ko

    Aller Sur La Page Des Offres
    Choisir L'Offre    numerique
    Remplir Et Valider L'Inscription    ${email}    ${MOT_DE_PASSE_DEMO}

    Attendre La Page De Paiement
    Payer Avec La Carte    ${CARTE_OK}    13/30    123
    Wait Until Element Is Visible    ${ERREUR_EXPIRATION}
    Element Text Should Be    ${ERREUR_EXPIRATION}    Format attendu : MM/AA.

Le Nouvel Abonne Peut Se Connecter Immediatement
    [Documentation]    Verification de bout en bout : ce que le tunnel a cree
    ...    doit servir a se connecter. On enchaine souscription puis connexion.

    ${email}=    Generer Un Email Unique    connexion
    ${mot_de_passe}=    Generer Un Mot De Passe Valide

    Aller Sur La Page Des Offres
    Choisir L'Offre    integral
    Remplir Et Valider L'Inscription    ${email}    ${mot_de_passe}
    Attendre La Page De Paiement
    Payer Avec La Carte
    ${numero}=    L'Abonnement Doit Etre Confirme

    Se Deconnecter
    Se Connecter Avec Un Compte Valide    ${email}    ${mot_de_passe}
    Le Numero D'Abonnement Affiche Doit Etre    ${numero}
    Le Statut De L'Abonnement Doit Etre    actif


*** Keywords ***
Preparer La Campagne
    Ouvrir La Session API
    Attendre Que L'API Reponde
    Reinitialiser Les Donnees
    Ouvrir Le Navigateur

Le Compte Ne Doit Pas Exister
    [Documentation]    On tente une connexion API : elle doit echouer en 401.
    [Arguments]    ${email}
    ${corps}=    Create Dictionary    email=${email}    mot_de_passe=${MOT_DE_PASSE_DEMO}
    POST On Session    ${SESSION}    /auth/login    json=${corps}    expected_status=401
