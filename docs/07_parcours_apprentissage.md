# Parcours d'apprentissage — cinq demi-journées

Un plan réaliste pour quelqu'un qui n'a jamais touché à Robot Framework.
Comptez **trois heures par étape**. Ne sautez pas les exercices : lire du
code Robot donne l'impression d'avoir compris, l'écrire prouve le contraire.

---

## Étape 1 — La syntaxe (aucun navigateur)

**Lire** : [docs/01_aide_memoire_syntaxe.md](01_aide_memoire_syntaxe.md)

**Exécuter puis lire ligne par ligne** :
- [tests/01_bases/01_mes_premiers_tests.robot](../tests/01_bases/01_mes_premiers_tests.robot)
- [tests/01_bases/02_setup_teardown_et_tags.robot](../tests/01_bases/02_setup_teardown_et_tags.robot)
- [tests/02_variables/01_scalaires_listes_dictionnaires.robot](../tests/02_variables/01_scalaires_listes_dictionnaires.robot)
- [tests/02_variables/02_portees_et_surcharge.robot](../tests/02_variables/02_portees_et_surcharge.robot)

```powershell
.\tester.ps1 -Chapitre 1
.\tester.ps1 -Chapitre 2
```

**Faire** : [exercices/exercice_1_syntaxe.robot](../exercices/exercice_1_syntaxe.robot)

**À la fin, vous savez** : écrire un test, un mot-clé avec arguments et
valeur de retour, un `IF`, une boucle `FOR`. Vous ne vous faites plus avoir
par la règle des deux espaces.

---

## Étape 2 — L'API

**Lire** : [docs/03_aide_memoire_api.md](03_aide_memoire_api.md)

On commence par l'API et pas par le navigateur, volontairement : c'est plus
rapide, plus simple, et ça évite de confondre « mon test est faux » avec
« Selenium fait n'importe quoi ».

**Exécuter** :
- [tests/04_api/01_consulter_les_offres.robot](../tests/04_api/01_consulter_les_offres.robot)
- [tests/04_api/02_souscrire_et_resilier.robot](../tests/04_api/02_souscrire_et_resilier.robot)
- [tests/04_api/03_authentification.robot](../tests/04_api/03_authentification.robot)

```powershell
.\tester.ps1 -Chapitre 4
```

**Faire** : [exercices/exercice_2_api.robot](../exercices/exercice_2_api.robot)

**À la fin, vous savez** : appeler une API REST, vérifier un code HTTP et un
corps JSON, tester les cas d'erreur, préparer un jeu de données.

---

## Étape 3 — Le navigateur

**Lire** : [docs/02_aide_memoire_selenium.md](02_aide_memoire_selenium.md)

**Exécuter, avec le navigateur visible** :

```powershell
.\tester.ps1 -Chapitre 3 -Visible -Lent
```

- [01_reperer_les_elements.robot](../tests/03_interface/01_reperer_les_elements.robot)
- [02_attentes_et_synchronisation.robot](../tests/03_interface/02_attentes_et_synchronisation.robot) ← **le chapitre le plus important de tout le dépôt**
- [03_remplir_le_formulaire.robot](../tests/03_interface/03_remplir_le_formulaire.robot)
- [04_structurer_avec_des_page_objects.robot](../tests/03_interface/04_structurer_avec_des_page_objects.robot)

**Faire** :
- [exercices/exercice_3_interface.robot](../exercices/exercice_3_interface.robot)
- [exercices/exercice_4_page_objects.robot](../exercices/exercice_4_page_objects.robot)

**À la fin, vous savez** : désigner un élément proprement, attendre un état
plutôt qu'une durée, remplir un formulaire, et surtout structurer vos tests
en page objects.

---

## Étape 4 — Les données

**Exécuter** :
- [tests/05_donnees/01_tests_pilotes_par_donnees.robot](../tests/05_donnees/01_tests_pilotes_par_donnees.robot)
- [tests/05_donnees/02_donnees_externes.robot](../tests/05_donnees/02_donnees_externes.robot)
- [tests/05_donnees/03_lire_un_fichier_de_donnees.robot](../tests/05_donnees/03_lire_un_fichier_de_donnees.robot)

```powershell
.\tester.ps1 -Chapitre 5
```

**Faire** : [exercices/exercice_5_donnees.robot](../exercices/exercice_5_donnees.robot)

**À la fin, vous savez** : couvrir vingt jeux de données sans écrire vingt
tests, et sortir le plan de test du code pour que l'équipe produit puisse
le modifier.

---

## Étape 5 — Les parcours complets

**Lire** : [docs/04_bonnes_pratiques.md](04_bonnes_pratiques.md) et
[docs/06_glossaire_abonnement.md](06_glossaire_abonnement.md)

**Exécuter** :
- [tests/06_parcours/01_souscription_de_bout_en_bout.robot](../tests/06_parcours/01_souscription_de_bout_en_bout.robot)
- [tests/06_parcours/02_espace_abonne_et_resiliation.robot](../tests/06_parcours/02_espace_abonne_et_resiliation.robot)

**Faire** : [exercices/exercice_6_parcours_complet.robot](../exercices/exercice_6_parcours_complet.robot)
— l'exercice de synthèse, sans indices ligne par ligne. C'est celui qui
ressemble le plus à ce qu'on vous demandera en vrai.

**À la fin, vous savez** : écrire un parcours d'abonnement complet, vérifier
côté serveur autant qu'à l'écran, et préparer vos données par l'API.

---

## Et ensuite

Une fois les cinq étapes faites, deux choses valent le coup :

1. **Casser le simulateur exprès.** Modifiez un prix dans
   [app/data.py](../app/data.py), relancez la suite, regardez quels tests
   deviennent rouges et si leurs messages d'erreur sont exploitables. C'est
   le meilleur moyen de juger la qualité d'une suite de tests — la vôtre
   comme celle que vous trouverez sur place.

2. **Ajouter une fonctionnalité au simulateur**, puis ses tests. Par exemple
   un changement de formule (passer de Numérique à Intégral) : il faut une
   route, une page, et les tests qui vont avec. C'est exactement le travail
   réel.

Et le jour où vous arrivez : les sept questions à poser sont à la fin du
[glossaire](06_glossaire_abonnement.md).
