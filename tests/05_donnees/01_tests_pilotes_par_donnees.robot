*** Comments ***
=============================================================================
 CHAPITRE 5 - UN SCENARIO, VINGT JEUX DE DONNEES
=============================================================================

 Situation typique sur un tunnel d'abonnement : la regle de mot de passe a
 huit cas de refus. Vous n'allez pas ecrire huit tests qui se ressemblent a
 un mot pres.

 Deux outils, et il faut savoir choisir :

   FOR ... IN     une boucle DANS un test.
                  -> 1 seule ligne dans le rapport
                  -> le premier echec arrete la boucle : vous ne saurez
                     pas si les cas suivants passaient
                  -> bien pour une verification accessoire

   [Template]     un test par jeu de donnees.
                  -> N lignes dans le rapport, avec des noms parlants
                  -> tous les cas s'executent, meme si l'un echoue
                  -> C'EST CE QU'IL FAUT pour des regles metier

 Regle simple : si l'echec d'un cas doit etre visible tout seul dans le
 rapport, prenez [Template].
=============================================================================


*** Settings ***
Documentation       Le mot-cle [Template] : la bonne facon de tester une regle
...                 metier sur plusieurs jeux de donnees.

Library             RequestsLibrary
Library             Collections
Resource            ../../resources/commun/api.resource
Library             ../../resources/libs/DonneesAbonne.py

Suite Setup         Preparer La Suite

Test Tags           donnees    chapitre05


*** Test Cases ***
# ---------------------------------------------------------------------------
# Chaque test ci-dessous appelle le meme mot-cle, avec des arguments differents.
# Regardez le rapport : huit lignes, huit noms explicites.
# ---------------------------------------------------------------------------

Le Tarif De L'Offre Numerique Est De 1 Euro
    [Template]    Le Tarif De L'Offre Doit Etre
    numerique    1.00

Le Tarif De L'Offre Integral Est De 2 Euros
    [Template]    Le Tarif De L'Offre Doit Etre
    integral    2.00

Le Tarif De L'Offre Weekend Est De 1 Euro 50
    [Template]    Le Tarif De L'Offre Doit Etre
    weekend    1.50

# ---------------------------------------------------------------------------
# Un [Template] peut aussi recevoir PLUSIEURS lignes de donnees : chaque ligne
# est une execution. Ici, un seul test dans le rapport, mais toutes les lignes
# sont jouees, meme apres un echec.
# ---------------------------------------------------------------------------

Tous Les Tarifs Du Catalogue
    [Template]    Le Tarif De L'Offre Doit Etre
    numerique    1.00
    integral     2.00
    weekend      1.50

Les Codes Promo Appliquent La Bonne Remise
    [Documentation]    Le calcul metier le plus sensible du tunnel : une erreur
    ...    ici, ce sont des milliers d'euros factures de travers.
    [Template]    Le Prix Preleve Avec Le Code Promo Doit Etre
    # offre       code promo      prix attendu
    numerique     ${EMPTY}        1.00
    numerique     PARISIEN10      0.90
    numerique     ETUDIANT50      0.50
    integral      ${EMPTY}        2.00
    integral      PARISIEN10      1.80
    integral      ETUDIANT50      1.00
    weekend       PARISIEN10      1.35
    weekend       ETUDIANT50      0.75

Les Mots De Passe Trop Faibles Sont Tous Refuses
    [Documentation]    Sept facons de rater la politique de mot de passe :
    ...    trop court, pas de majuscule, pas de chiffre, pas de caractere
    ...    special, vide. Si l'un des cas passe alors qu'il ne devrait pas,
    ...    on le voit immediatement dans le rapport.
    [Template]    Le Mot De Passe Doit Etre Refuse
    court
    septcar
    minusculesansmajuscule1!
    SansChiffreSpecial!
    SansSpecial123
    ${EMPTY}
    12345678

Les Adresses Email Invalides Sont Refusees
    [Template]    L'Email Doit Etre Refuse
    pas-une-adresse
    sans-arobase.fr
    @sans-partie-locale.fr
    espace dans@adresse.fr
    deux@@arobases.fr
    sans-extension@domaine


*** Keywords ***
Preparer La Suite
    Ouvrir La Session API
    Attendre Que L'API Reponde
    Reinitialiser Les Donnees

Le Tarif De L'Offre Doit Etre
    [Arguments]    ${identifiant_offre}    ${prix_attendu}
    ${reponse}=    GET On Session    ${SESSION}    /offres/${identifiant_offre}
    ...    expected_status=200
    Should Be Equal As Numbers    ${reponse.json()}[prix]    ${prix_attendu}
    ...    msg=Le tarif de l'offre ${identifiant_offre} a change

Le Prix Preleve Avec Le Code Promo Doit Etre
    [Arguments]    ${identifiant_offre}    ${code_promo}    ${prix_attendu}
    ${email}=    Generer Un Email Unique    tarif
    ${abonnement}=    Creer Un Abonnement Par L'API
    ...    ${email}    ${MOT_DE_PASSE_DEMO}    ${identifiant_offre}    ${code_promo}
    Should Be Equal As Numbers    ${abonnement}[prix_paye]    ${prix_attendu}
    ...    msg=Offre ${identifiant_offre} + code "${code_promo}" : montant incorrect

Le Mot De Passe Doit Etre Refuse
    [Arguments]    ${mot_de_passe}
    ${email}=    Generer Un Email Unique    faible
    ${corps}=    Create Dictionary
    ...    email=${email}    mot_de_passe=${mot_de_passe}
    ...    offre=numerique    cgv=${TRUE}
    ${reponse}=    POST On Session    ${SESSION}    /abonnements    json=${corps}
    ...    expected_status=400
    Dictionary Should Contain Key    ${reponse.json()}[details]    mot_de_passe
    ...    msg=Le mot de passe "${mot_de_passe}" a ete accepte alors qu'il est trop faible

L'Email Doit Etre Refuse
    [Arguments]    ${email}
    ${corps}=    Create Dictionary
    ...    email=${email}    mot_de_passe=${MOT_DE_PASSE_DEMO}
    ...    offre=numerique    cgv=${TRUE}
    ${reponse}=    POST On Session    ${SESSION}    /abonnements    json=${corps}
    ...    expected_status=400
    Dictionary Should Contain Key    ${reponse.json()}[details]    email
    ...    msg=L'adresse "${email}" a ete acceptee alors qu'elle est invalide
