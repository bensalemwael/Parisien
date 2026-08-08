*** Comments ***
=============================================================================
 CHAPITRE 2 - LES VARIABLES
=============================================================================

 Robot a trois sortes de variables, et le symbole devant l'accolade change
 tout :

     ${...}   une valeur simple  (scalaire)
     @{...}   une liste          (elle "s'etale" en plusieurs arguments)
     &{...}   un dictionnaire    (il s'etale en arguments nommes)

 Le piege classique : ${liste} et @{liste} designent LA MEME variable, mais
 ne se comportent pas pareil quand on les passe a un mot-cle. Le test
 "Le Piege Classique" plus bas montre la difference noir sur blanc.
=============================================================================


*** Settings ***
Documentation       Scalaires, listes, dictionnaires, et comment y acceder.

Library             Collections
Library             String

Test Tags           bases    chapitre02


*** Variables ***
# --- Scalaire ---------------------------------------------------------------
${OFFRE_PAR_DEFAUT}     integral

# --- Liste ------------------------------------------------------------------
@{OFFRES_ATTENDUES}     numerique    integral    weekend

# --- Dictionnaire -----------------------------------------------------------
&{TARIFS}               numerique=1.00    integral=2.00    weekend=1.50

# --- Une valeur vide, un booleen, un nombre ---------------------------------
${RIEN}                 ${EMPTY}
${ACTIF}                ${TRUE}
${NOMBRE_DE_JOURS}      ${30}


*** Test Cases ***
Lire Un Scalaire
    Should Be Equal    ${OFFRE_PAR_DEFAUT}    integral

Lire Une Liste
    [Documentation]    On accede a un element par son indice, a partir de 0.
    ...    Les indices negatifs partent de la fin, comme en Python.
    Length Should Be    ${OFFRES_ATTENDUES}    3
    Should Be Equal    ${OFFRES_ATTENDUES}[0]    numerique
    Should Be Equal    ${OFFRES_ATTENDUES}[-1]    weekend
    List Should Contain Value    ${OFFRES_ATTENDUES}    integral

Lire Un Dictionnaire
    [Documentation]    Acces par cle avec ${dico}[cle].
    Should Be Equal As Numbers    ${TARIFS}[numerique]    1.00
    Dictionary Should Contain Key    ${TARIFS}    weekend

    # Piege : "Get Dictionary Keys" TRIE les cles par ordre alphabetique par
    # defaut. Pour garder l'ordre d'insertion, il faut le demander.
    ${cles_triees}=    Get Dictionary Keys    ${TARIFS}
    Should Be Equal    ${cles_triees}[0]    integral

    ${cles}=    Get Dictionary Keys    ${TARIFS}    sort_keys=${FALSE}
    Should Be Equal    ${cles}    ${OFFRES_ATTENDUES}

Le Piege Classique
    [Documentation]    ${OFFRES_ATTENDUES} passe UN argument (la liste entiere).
    ...    @{OFFRES_ATTENDUES} passe TROIS arguments (un par element).
    ...    C'est LA source d'erreur numero un chez les debutants.

    # Un seul argument : le mot-cle recoit une liste.
    ${nombre}=    Compter Les Arguments    ${OFFRES_ATTENDUES}
    Should Be Equal As Integers    ${nombre}    1

    # Trois arguments : la liste a ete "etalee".
    ${nombre}=    Compter Les Arguments    @{OFFRES_ATTENDUES}
    Should Be Equal As Integers    ${nombre}    3

Creer Des Variables En Cours De Test
    ${email}=    Set Variable    nouveau@exemple.fr
    ${offres}=    Create List    numerique    weekend
    ${abonne}=    Create Dictionary    email=${email}    offre=integral    actif=${TRUE}

    Should Be Equal    ${abonne}[email]    nouveau@exemple.fr
    Should Be True    ${abonne}[actif]
    Append To List    ${offres}    integral
    Length Should Be    ${offres}    3

Parcourir Une Liste
    [Documentation]    La boucle FOR. Notez le END obligatoire.
    FOR    ${identifiant}    IN    @{OFFRES_ATTENDUES}
        Log    Offre trouvee : ${identifiant}
        Dictionary Should Contain Key    ${TARIFS}    ${identifiant}
    END

Parcourir Un Dictionnaire
    FOR    ${identifiant}    ${prix}    IN    &{TARIFS}
        Should Be True    ${prix} > 0    msg=Le tarif de ${identifiant} devrait etre positif
        Log    ${identifiant} coute ${prix} euro(s)
    END

Choisir Une Valeur Selon Une Condition
    [Documentation]    "Set Variable If" evite un IF/ELSE de 5 lignes.
    ${engagement}=    Set Variable If    '${OFFRE_PAR_DEFAUT}' == 'integral'    12 mois    aucun
    Should Be Equal    ${engagement}    12 mois

Calculer Avec Evaluate
    [Documentation]    "Evaluate" execute une expression Python. C'est la porte
    ...    de sortie quand Robot devient trop verbeux pour un simple calcul.
    ${prix}=    Set Variable    ${TARIFS}[integral]
    ${remise}=    Evaluate    round(float($prix) * 0.9, 2)
    Should Be Equal As Numbers    ${remise}    1.8

Fabriquer Une Chaine
    ${identifiant}=    Set Variable    weekend
    # L'interpolation fonctionne partout, y compris dans un selecteur CSS.
    ${selecteur}=    Set Variable    css:#offre-${identifiant} .offre-prix
    Should Be Equal    ${selecteur}    css:#offre-weekend .offre-prix

    ${email}=    Set Variable    abonne+${identifiant}@leparisien.fr
    Should Contain    ${email}    +weekend


*** Keywords ***
Compter Les Arguments
    [Documentation]    *${arguments} accepte un nombre libre d'arguments.
    [Arguments]    @{arguments}
    ${nombre}=    Get Length    ${arguments}
    RETURN    ${nombre}
