# Aide-mémoire — la syntaxe Robot Framework

À garder ouvert pendant les premiers jours.

---

## La règle qui coûte deux heures le premier jour

**Le séparateur entre un mot-clé et ses arguments, c'est AU MOINS DEUX ESPACES.**

```robot
Should Be Equal    ${a}    ${b}      ← 4 espaces : OK
Should Be Equal ${a} ${b}            ← 1 espace : Robot cherche un mot-clé
                                       nommé "Should Be Equal ${a} ${b}"
```

Configurez votre éditeur pour afficher les espaces. Dans VS Code, installez
l'extension **Robot Framework Language Server**, elle fait le reste.

---

## Les sections d'un fichier

| Section | Rôle |
|---|---|
| `*** Settings ***` | imports, documentation, setup/teardown, tags |
| `*** Variables ***` | variables du fichier |
| `*** Test Cases ***` | les tests |
| `*** Keywords ***` | vos mots-clés à vous |
| `*** Comments ***` | texte libre, jamais exécuté |

Un fichier `.robot` contient des tests. Un fichier `.resource` n'en contient
pas : il ne sert qu'à partager des mots-clés et des variables.

---

## Variables

```robot
*** Variables ***
${OFFRE}        integral                            # scalaire
@{OFFRES}       numerique    integral    weekend    # liste
&{TARIFS}       numerique=1.00    integral=2.00     # dictionnaire
```

Accès :

```robot
${OFFRES}[0]          premier élément
${OFFRES}[-1]         dernier élément
${TARIFS}[integral]   valeur d'une clé
```

**Le piège numéro un** — `${liste}` et `@{liste}` sont la même variable
mais ne se passent pas pareil :

```robot
Mon Mot Cle    ${OFFRES}     # 1 argument  : la liste entière
Mon Mot Cle    @{OFFRES}     # 3 arguments : un par élément
```

Valeurs spéciales : `${EMPTY}` `${TRUE}` `${FALSE}` `${NONE}` `${SPACE}`
et `${42}` (nombre, pas texte).

### Créer des variables pendant l'exécution

```robot
${x}=       Set Variable         bonjour
${liste}=   Create List          a    b
${dico}=    Create Dictionary    cle=valeur
${n}=       Evaluate             round(2.0 * 0.9, 2)      # Python
```

### Portées

| Mot-clé | Visible… |
|---|---|
| (par défaut) | dans le mot-clé ou le test courant |
| `Set Test Variable` | jusqu'à la fin du test, teardown compris |
| `Set Suite Variable` | dans tout le fichier |
| `Set Global Variable` | partout — **à éviter** |

Prenez toujours la portée la plus courte qui fonctionne.

### Surcharger depuis l'extérieur

```bash
robot -v URL_BASE:https://recette.example.fr tests/
robot --variablefile resources/config/recette.yaml tests/
```

---

## Assertions courantes

```robot
Should Be Equal                ${a}    ${b}
Should Be Equal As Numbers     ${a}    2.00        # 1.8 == 1.80
Should Be Equal As Integers    ${a}    12
Should Not Be Equal            ${a}    ${b}
Should Contain                 ${texte}    Parisien
Should Not Contain             ${texte}    Erreur
Should Start With              ${texte}    Abonnez
Should End With                ${url}      /paiement
Should Match Regexp            ${num}      ^AB-\\d{6}$
Should Be True                 ${prix} < 2
Should Be Empty                ${liste}
Should Not Be Empty            ${liste}
Length Should Be               ${liste}    3
List Should Contain Value      ${liste}    integral
Dictionary Should Contain Key  ${dico}     email
```

Toutes acceptent `msg=` — **utilisez-le systématiquement** :

```robot
Should Be Equal As Numbers    ${montant}    1.80
...    msg=Le montant prélevé ne correspond pas au montant annoncé
```

Un test rouge doit dire ce qui ne va pas sans qu'on ait à ouvrir le code.

---

## Mots-clés

```robot
*** Keywords ***
Le Tarif De L'Offre Doit Etre
    [Documentation]    Ce qu'il fait, en une phrase.
    [Arguments]    ${offre}    ${prix_attendu}    ${devise}=EUR
    ${reponse}=    GET On Session    parisien    /offres/${offre}
    Should Be Equal As Numbers    ${reponse.json()}[prix]    ${prix_attendu}
    RETURN    ${reponse.json()}
```

- `${arg}=valeur` : argument facultatif
- `@{args}` : nombre libre d'arguments
- `RETURN` renvoie une valeur (l'ancien `[Return]` est obsolète)

---

## Conditions et boucles

```robot
IF    '${offre}' == 'integral'
    Log    Avec engagement
ELSE IF    '${offre}' == 'weekend'
    Log    Formule week-end
ELSE
    Log    Sans engagement
END

FOR    ${offre}    IN    @{OFFRES}
    Log    ${offre}
END

FOR    ${cle}    ${valeur}    IN    &{TARIFS}
    Log    ${cle} coûte ${valeur}
END

FOR    ${i}    IN RANGE    3
    Log    Tour ${i}
END
```

Le `END` est obligatoire.

---

## Setup, teardown, tags

```robot
*** Settings ***
Suite Setup       Preparer La Campagne      # une fois au début du fichier
Suite Teardown    Cloturer La Campagne      # une fois à la fin
Test Setup        Preparer Le Test          # avant chaque test
Test Teardown     Nettoyer                  # après chaque test, MÊME SI IL ÉCHOUE
Test Tags         abonnement    ui
```

Au niveau d'un test :

```robot
Mon Test
    [Documentation]    ...
    [Tags]        smoke    critique
    [Setup]       Mon Setup A Moi
    [Teardown]    Mon Nettoyage
    [Timeout]     2 minutes
```

Le teardown s'exécute même après un échec : c'est là qu'on ferme le
navigateur et qu'on supprime les données créées.

---

## Un scénario, plusieurs jeux de données

```robot
Les Codes Promo Appliquent La Bonne Remise
    [Template]    Le Prix Preleve Doit Etre
    numerique    PARISIEN10    0.90
    integral     ETUDIANT50    1.00
```

Chaque ligne est une exécution. **Toutes les lignes sont jouées, même si
l'une échoue** — contrairement à une boucle `FOR`, qui s'arrête au premier
problème.

---

## Filtrer ce qu'on lance

```bash
robot tests/                              # tout
robot tests/04_api/                       # un dossier
robot tests/04_api/01_offres.robot        # un fichier
robot --test "Souscrire*" tests/          # par nom
robot --include smoke tests/              # par tag
robot --exclude lent tests/               # tout sauf un tag
robot --include smokeANDapi tests/        # combinaison
robot --rerunfailed resultats/output.xml tests/   # rejouer les échecs
```

---

## Gérer les erreurs

```robot
Run Keyword And Expect Error    Offre inconnue*    Mon Mot Cle    fantome
${ok}=       Run Keyword And Return Status    Element Should Be Visible    id:x
${st}  ${m}= Run Keyword And Ignore Error     Mon Mot Cle
Wait Until Keyword Succeeds    10x    200ms    Mon Mot Cle
Skip                Fonctionnalité pas encore livrée
Skip If             ${environnement} == 'prod'    Interdit en production
Fail                Message d'échec explicite
```

---

## Voir aussi

- [Aide-mémoire Selenium](02_aide_memoire_selenium.md)
- [Aide-mémoire API](03_aide_memoire_api.md)
- [Bonnes pratiques](04_bonnes_pratiques.md)
- [Déboguer](05_deboguer.md)
