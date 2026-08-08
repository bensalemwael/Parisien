# Déboguer un test qui échoue

---

## Le réflexe : ouvrir `log.html`, pas relire le code

Après chaque exécution, Robot écrit trois fichiers dans `resultats/` :

| Fichier | À quoi ça sert |
|---|---|
| `report.html` | la synthèse. Vert / rouge, durées, tags. **À ouvrir en premier.** |
| `log.html` | le détail pas à pas de chaque mot-clé, avec les captures d'écran |
| `output.xml` | le brut, pour la CI et `--rerunfailed` |

```powershell
start resultats\report.html
```

Dans `log.html`, dépliez le test rouge : vous voyez la valeur de chaque
argument à chaque étape. **La capture d'écran du moment de l'échec est
incrustée dedans** — SeleniumLibrary la prend automatiquement.

---

## Voir le navigateur travailler

```powershell
.\tester.ps1 -Chapitre 3 -Visible
.\tester.ps1 -Chapitre 3 -Visible -Lent      # 0,3 s entre chaque action
```

Ou directement :

```bash
robot -v HEADLESS:false -v VITESSE:0.3s tests/03_interface/
```

Neuf fois sur dix, regarder le navigateur suffit à comprendre.

---

## Mettre le test en pause

```robot
*** Settings ***
Library    Dialogs

*** Test Cases ***
Mon Test
    Aller Sur La Page Des Offres
    Pause Execution    Regardez la page, puis cliquez sur OK
    Choisir L'Offre    integral
```

Le test s'arrête, le navigateur reste ouvert, vous inspectez avec F12.
À retirer avant de livrer, évidemment.

---

## La console interactive

```bash
robot --listener RobotStackTracer tests/
```

Plus simple et souvent suffisant : `Log` avec `console=${TRUE}`.

```robot
${valeur}=    Get Text    id:recap-montant
Log    Montant lu à l'écran : "${valeur}"    console=${TRUE}
```

Les guillemets autour de la variable sont importants : ils révèlent les
espaces parasites, qui sont une cause d'échec fréquente et invisible.

---

## Les erreurs les plus fréquentes

### « No keyword with name 'X' found »

Trois causes, par ordre de fréquence :

1. **Un seul espace** au lieu de deux entre le mot-clé et son argument.
   Robot a lu `Should Be Equal ${a} ${b}` comme un seul nom de mot-clé.
2. La bibliothèque ou la ressource n'est pas importée dans ce fichier.
3. Faute de frappe. Les noms sont insensibles à la casse et aux espaces,
   mais pas aux fautes.

### « Element with locator 'id:x' not found »

- La page n'est pas encore chargée → il manque un `Wait Until`.
- L'élément est dans une `iframe` → `Select Frame` d'abord.
- L'identifiant a changé → ouvrez la page, F12, vérifiez.
- Vous êtes sur une autre page que celle que vous croyez → `Get Location`.

### « Element should be visible, but it is not »

L'élément existe dans le HTML mais il est masqué (`display: none`,
`visibility: hidden`, hauteur nulle). `Page Should Contain Element` passerait,
`Element Should Be Visible` non. C'est souvent le signe d'une attente
manquante.

### Le test passe seul mais échoue dans la suite

C'est **toujours** un problème d'état partagé :

- une session restée ouverte → `Delete All Cookies` dans le setup
- une donnée créée par un test précédent → e-mail unique, reset en setup
- une variable de suite modifiée par un test
- une navigation pas terminée → il manque une attente après un clic

Pour reproduire : `robot --randomize tests` change l'ordre d'exécution.

### « ValueError: Unassigned requiered argument detected »

Message de DataDriver. Presque toujours un problème de **séparateur** dans le
CSV : DataDriver attend un point-virgule par défaut (dialecte « Excel-EU »),
pas une virgule. Voir
[tests/05_donnees/02_donnees_externes.robot](../tests/05_donnees/02_donnees_externes.robot).

### Les accents sont illisibles dans la console Windows

```powershell
$env:PYTHONIOENCODING = "utf-8"
```

C'est déjà fait dans `tester.ps1`. Les fichiers HTML, eux, sont toujours
corrects.

---

## Les tests sont anormalement lents

Vérifiez d'abord vos URL. **Sous Windows, `localhost` est résolu en IPv6
avant IPv4.** Si le serveur n'écoute qu'en IPv4, chaque requête attend l'échec
du premier essai : **2 secondes perdues par appel**.

Mesure faite pendant la construction de ce dépôt :

| URL | Durée par appel |
|---|---|
| `http://localhost:5055` | 2,05 s |
| `http://127.0.0.1:5055` | 0,03 s |

70 fois plus rapide. C'est pour ça que
[resources/config/environnement.resource](../resources/config/environnement.resource)
utilise `127.0.0.1`.

---

## Rejouer seulement ce qui a échoué

```bash
robot --rerunfailed resultats/output.xml --outputdir resultats2 tests/
```

Puis fusionner les deux exécutions pour un rapport unique :

```bash
rebot --merge resultats/output.xml resultats2/output.xml
```

---

## Isoler un test

```bash
robot --test "Souscrire A L'Offre Numerique Du Debut A La Fin" tests/
robot --include smoke tests/
robot --suite "01 Consulter Les Offres" tests/
```
