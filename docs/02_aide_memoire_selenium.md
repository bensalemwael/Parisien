# Aide-mémoire — SeleniumLibrary

---

## Repérer un élément : la compétence numéro un

Un test d'interface passe l'essentiel de son temps à désigner des éléments.
Le préfixe indique la stratégie :

```robot
id:bouton-payer                    le plus rapide, le plus stable
name:email                         attribut name
css:[data-test="bouton-payer"]     puissant et lisible
xpath://button[text()="Payer"]     le plus expressif, le plus fragile
link:Nos offres                    texte exact d'un lien
partial link:offres                texte partiel
class:offre-prix                   nom de classe
tag:button                         nom de balise
```

Sans préfixe, SeleniumLibrary essaie `id` puis `name`. Ça marche, mais soyez
explicite : celui qui relit votre test ne devrait pas avoir à deviner.

### Ordre de préférence, à appliquer sans état d'âme

1. `id`, s'il existe et qu'il est stable
2. un attribut posé exprès pour les tests : `data-test`, `data-testid`
3. un sélecteur CSS simple
4. XPath, en dernier recours

**À fuir** : les XPath absolus du type `/html/body/div[3]/div/form/input[2]`.
Le premier développeur qui ajoute une `div` casse quarante tests.

Si aucun identifiant stable n'existe, la bonne réponse n'est pas un XPath
acrobatique : c'est de **demander aux développeurs d'ajouter un `data-test`**.
C'est une demande normale et légitime dans une équipe qui teste. Une ligne
de HTML chez eux vous économise des heures de maintenance.

### CSS utiles

```robot
css:#offre-integral .offre-prix          descendant
css:[data-test="offre"]                  attribut
css:input[type="password"]               attribut exact
css:a[href$="/offres"]                   se termine par
css:.offre:nth-child(2)                  n-ième
```

---

## Ouvrir et fermer

```robot
Open Browser       ${URL}    chrome
Open Browser       ${URL}    chrome    options=add_argument("--headless=new")
Close Browser
Close All Browsers
Set Selenium Timeout      10 seconds
Set Selenium Speed        0.3 seconds        # ralentit tout : pour observer
Maximize Browser Window
Set Window Size           1400    1000
```

Dans ce dépôt, tout ça est déjà encapsulé :

```robot
Ouvrir Le Navigateur      # resources/commun/navigateur.resource
Fermer Le Navigateur
```

---

## Naviguer

```robot
Go To            ${URL}/offres
Go Back
Reload Page
${url}=          Get Location
${titre}=        Get Title
Delete All Cookies         # indispensable entre deux tests connectés
```

---

## Attendre — le sujet qui décide de la qualité de vos tests

**On n'attend jamais une durée, on attend un état.**

```robot
Sleep    3s                                 ← INTERDIT
Wait Until Element Is Visible    id:liste   ← OUI
```

`Sleep 3s` est mauvais deux fois : si la page met 4 s, le test échoue ;
si elle met 200 ms, vous perdez 2,8 s **à chaque exécution**. Sur 200 tests,
c'est dix minutes par campagne.

```robot
Wait Until Element Is Visible         id:liste-offres
Wait Until Element Is Not Visible     id:chargement
Wait Until Page Contains              Le Parisien Integral
Wait Until Page Contains Element      id:liste-offres
Wait Until Element Contains           id:prix    2.00
Wait Until Element Is Enabled         id:bouton-payer
Wait Until Location Contains          /paiement
Wait Until Keyword Succeeds    10x    200ms    Mon Mot Cle
```

Toutes acceptent `timeout=5 s` pour surcharger le délai global.

### Le piège du clic

`Click Element` rend la main **dès que le clic est envoyé**, sans attendre
la réponse du serveur. Sans attente derrière, vous lisez encore la page
précédente :

```robot
Click Button    id:bouton-continuer
Get Location                              ← peut renvoyer l'ANCIENNE url
```

Ce bug est vicieux : le test passe quand on le lance seul et échoue une fois
sur trois dans la suite complète. C'est arrivé pendant la construction de ce
dépôt — voir `L'URL Doit Se Terminer Par` dans
[resources/commun/navigateur.resource](../resources/commun/navigateur.resource).

---

## Agir

```robot
Click Element        id:bouton
Click Button         id:bouton-payer
Click Link           link:Nos offres
Input Text           id:email         abonne@exemple.fr
Input Password       id:mot_de_passe  Motdepasse1!      # masqué dans le journal
Clear Element Text   id:email
Press Keys           id:email         ENTER
Select Checkbox      id:cgv
Unselect Checkbox    id:cgv
Select From List By Label    id:pays    France
Select From List By Value    id:pays    FR
Choose File          id:justificatif   C:\\chemin\\fichier.pdf
Scroll Element Into View     id:pied-de-page
Execute Javascript   window.scrollTo(0, 0)
```

`Input Password` n'est pas un détail de confort : sans lui, le mot de passe
de recette se retrouve **en clair dans `log.html`**, qui finit souvent publié
par la CI.

---

## Vérifier

```robot
Element Should Be Visible         id:message-succes
Element Should Not Be Visible     id:chargement
Element Text Should Be            id:titre    Choisissez votre formule
Element Should Contain            id:rappel   integral
Page Should Contain               Votre abonnement est actif
Page Should Contain Element       css:.offre    limit=3
Page Should Not Contain Element   id:bouton-resilier
Element Should Be Enabled         id:bouton-payer
Element Should Be Disabled        id:bouton-payer
Checkbox Should Be Selected       id:cgv
Title Should Be                   Accueil | Abonnement (simulateur)
Location Should Be                ${URL}/paiement
```

---

## Lire

```robot
${texte}=    Get Text                id:titre-page
${valeur}=   Get Value               id:email          # contenu d'un champ
${href}=     Get Element Attribute   id:lien    href
${nombre}=   Get Element Count       css:.offre
@{elements}= Get WebElements         css:.offre
```

---

## Captures d'écran

```robot
Capture Page Screenshot          accueil-{index}.png
Capture Element Screenshot       id:recapitulatif    recap.png
Set Screenshot Directory         ${OUTPUT DIR}
```

SeleniumLibrary en prend une **automatiquement à chaque échec**. Après un
test rouge, ouvrez `resultats/log.html` : l'image est incrustée dedans.
C'est souvent tout ce dont vous avez besoin pour comprendre.

---

## Comparer un texte ou un nombre ?

```robot
Element Text Should Be    id:prix-numerique    1.00 € / mois
```

Strict — le formatage fait partie de ce qu'on teste. Utile pour vérifier
qu'un prix s'affiche correctement.

```robot
${texte}=    Get Text    id:recap-montant
${montant}=  Convertir Le Prix En Nombre    ${texte}
Should Be Equal As Numbers    ${montant}    1.80
```

Souple — `1.8` et `1.80` sont le même montant. Utile quand vous testez une
**valeur**, pas son affichage. Comparer le texte brut vous rend dépendant du
symbole monétaire, de l'espace insécable et du nombre de décimales.

Les deux approches sont bonnes ; choisissez selon ce que le test prétend
vérifier.
