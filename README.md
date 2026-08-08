# Apprendre Robot Framework — périmètre abonnement presse

Dépôt d'auto-formation pour quelqu'un qui **n'a jamais utilisé Robot
Framework** et qui va travailler sur un tunnel d'abonnement.

Tout est en français, tout tourne en local, et rien ne touche à un vrai site :
le dépôt embarque un **faux site « Le Parisien Abonnement »** que vous lancez
sur votre machine. Vous pouvez donc casser ce que vous voulez.

- **SeleniumLibrary** pour l'interface web
- **RequestsLibrary** pour l'API REST
- 109 tests d'exemple commentés ligne par ligne, 6 exercices avec corrigés

---

## Démarrage

```powershell
# 1. Installation (une seule fois)
.\installer.ps1

# 2. Dans un premier terminal : le faux site
.\simulateur.ps1

# 3. Dans un second terminal : les tests
.\tester.ps1
```

Sous macOS ou Linux : `./installer.sh`, `./simulateur.sh`, `./tester.sh`.

Prérequis : Python 3.9 ou plus récent, et Chrome (le pilote se télécharge
tout seul).

**Avant même de lancer un test**, ouvrez <http://127.0.0.1:5055> et cliquez
partout : choisissez une offre, remplissez le formulaire, faites-le râler,
payez avec `4242 4242 4242 4242`. Connaître l'application qu'on teste vaut
mieux que la deviner.

---

## Par où commencer

**[docs/07_parcours_apprentissage.md](docs/07_parcours_apprentissage.md)** —
cinq demi-journées, dans l'ordre. C'est le fil à suivre.

Si vous n'avez que dix minutes maintenant :

```powershell
.\tester.ps1 -Chapitre 1        # pas besoin du simulateur
```

puis ouvrez [tests/01_bases/01_mes_premiers_tests.robot](tests/01_bases/01_mes_premiers_tests.robot).

---

## Ce que contient le dépôt

```
app/            le faux site (Flask) : pages web + API REST
tests/          les 6 chapitres de cours, commentés
exercices/      6 exercices à trous + corrigés
resources/      la couche réutilisable : config, page objects, librairies
donnees/        jeux de données CSV
docs/           aide-mémoires et guides
```

### Les chapitres

| Chapitre | Sujet | Simulateur requis |
|---|---|---|
| [01_bases](tests/01_bases/) | syntaxe, mots-clés, setup/teardown, tags | non |
| [02_variables](tests/02_variables/) | scalaires, listes, dictionnaires, portées | non |
| [03_interface](tests/03_interface/) | Selenium : repérage, **attentes**, formulaires, page objects | oui |
| [04_api](tests/04_api/) | REST : lecture, écriture, authentification | oui |
| [05_donnees](tests/05_donnees/) | `[Template]`, DataDriver, fichiers CSV | oui |
| [06_parcours](tests/06_parcours/) | souscription et résiliation de bout en bout | oui |

Le chapitre 3 fichier 2, sur les **attentes**, est le plus important du
dépôt. C'est là que se joue la différence entre une suite fiable et une
suite que plus personne ne regarde.

### Les documents

- [Aide-mémoire syntaxe](docs/01_aide_memoire_syntaxe.md)
- [Aide-mémoire SeleniumLibrary](docs/02_aide_memoire_selenium.md)
- [Aide-mémoire API](docs/03_aide_memoire_api.md)
- [Bonnes pratiques](docs/04_bonnes_pratiques.md) — les 12 règles
- [Déboguer](docs/05_deboguer.md) — les erreurs courantes et leur cause
- [Glossaire abonnement](docs/06_glossaire_abonnement.md) — le vocabulaire métier
- [Parcours d'apprentissage](docs/07_parcours_apprentissage.md)

---

## Lancer les tests

```powershell
.\tester.ps1                          # tout
.\tester.ps1 -Chapitre 3              # un chapitre
.\tester.ps1 -Visible                 # avec le navigateur à l'écran
.\tester.ps1 -Visible -Lent           # au ralenti, pour observer
.\tester.ps1 -Tag smoke               # les tests critiques seulement
.\tester.ps1 -Cible exercices\solutions
```

Ou directement, ce qui est la vraie commande à connaître :

```bash
robot --outputdir resultats tests/
robot --outputdir resultats -v HEADLESS:false tests/03_interface/
robot --outputdir resultats --include smoke tests/
```

Les rapports arrivent dans `resultats/` :

- `report.html` — la synthèse, à ouvrir en premier
- `log.html` — le détail pas à pas, **avec les captures d'écran des échecs**

---

## Le simulateur

Un site d'abonnement réduit à l'essentiel, mais complet : offres, création de
compte, paiement, confirmation, espace abonné, résiliation. Plus une API REST
qui fait la même chose.

**Comptes et cartes de test**

| | |
|---|---|
| Compte de démonstration | `abonne@leparisien.fr` / `Motdepasse1!` |
| Carte acceptée | `4242 4242 4242 4242` |
| Carte refusée | `4000 0000 0000 0002` |
| Codes promo | `PARISIEN10` (−10 %), `ETUDIANT50` (−50 %) |

**Les offres**

| Identifiant | Libellé | Prix d'appel | Puis | Engagement |
|---|---|---|---|---|
| `numerique` | Le Parisien Numérique | 1,00 € | 9,99 € | non |
| `integral` | Le Parisien Intégral | 2,00 € | 19,99 € | oui, 12 mois |
| `weekend` | Le Parisien Weekend | 1,50 € | 12,99 € | non |

**L'API** — `http://127.0.0.1:5055/api/v1`

| Verbe | Chemin | Effet |
|---|---|---|
| `GET` | `/offres` | catalogue |
| `GET` | `/offres/<id>` | une offre |
| `POST` | `/abonnements` | souscrire |
| `GET` | `/abonnements/<numero>` | consulter |
| `DELETE` | `/abonnements/<numero>` | résilier |
| `POST` | `/auth/login` | obtenir un jeton |
| `GET` | `/moncompte` | son abonnement (jeton requis) |
| `POST` | `/_reset` | remettre les données à zéro |

Quelques comportements sont **volontairement pénibles**, parce que c'est ce
que vous trouverez en vrai :

- la page des offres affiche ses tarifs après 800 ms → vous apprenez à
  attendre un état, pas une durée. Réglable : `/offres?delai=3000`
- le formulaire renvoie toutes ses erreurs d'un coup, avec des messages précis
- une carte refusée ne doit créer aucun abonnement — le test qui vérifie ça
  est le plus important de la page de paiement

---

## Trois choses à savoir avant de commencer

**1. Deux espaces minimum.** Le séparateur entre un mot-clé et ses arguments,
c'est au moins deux espaces. Un seul espace fait partie du nom du mot-clé.
C'est l'erreur du premier jour, pour tout le monde.

**2. Jamais de `Sleep`.** On attend un état (`Wait Until Element Is Visible`),
jamais une durée. Voir
[le chapitre 3.2](tests/03_interface/02_attentes_et_synchronisation.robot).

**3. Aucun sélecteur dans un test.** Les `id:` et les `css:` vivent dans
[resources/pages/](resources/pages/). Un test décrit *ce que fait* un abonné ;
un page object décrit *comment* on le fait.

---

## Outils utiles

```powershell
# Formater tous les fichiers (formateur officiel)
.venv\Scripts\robotidy tests\ resources\ exercices\

# Extension VS Code recommandée
# "Robot Framework Language Server" — complétion, navigation, coloration
```

---

## Adapter le dépôt à votre futur projet

Rien ici n'est spécifique au simulateur, sauf `app/` et les sélecteurs des
page objects. Pour viser un autre environnement :

```bash
robot -v URL_BASE:https://recette.example.fr tests/
robot --variablefile resources/config/recette.yaml tests/
```

Voir [resources/config/environnement.resource](resources/config/environnement.resource) :
toutes les valeurs qui changent d'un environnement à l'autre y sont
regroupées, et nulle part ailleurs.

Si l'équipe que vous rejoignez utilise **Browser (Playwright)** plutôt que
Selenium, la structure reste identique — seuls les mots-clés des page objects
changent. C'est précisément l'intérêt d'avoir isolé les sélecteurs.
