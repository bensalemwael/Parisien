# Bonnes pratiques

Ce qui sépare une suite de tests qu'on garde trois ans d'une suite qu'on
finit par désactiver parce que « de toute façon elle est rouge ».

---

## 1. Un test ne contient ni sélecteur, ni URL, ni attente

```robot
# Non
Go To    http://127.0.0.1:5055/offres
Wait Until Element Is Visible    id:liste-offres
Click Element    id:choisir-integral

# Oui
Aller Sur La Page Des Offres
Choisir L'Offre    integral
```

Le jour où l'équipe renomme « Je m'abonne » en « Je découvre », combien de
fichiers devez-vous modifier ? Avec des page objects : **un seul**.

> Un test décrit **ce que fait** un abonné.
> Un page object décrit **comment** on le fait dans cette page-là.

Voir [resources/pages/](../resources/pages/).

---

## 2. Chaque test repart d'un état connu

Un test qui dépend du test précédent :
- ne peut pas être rejoué seul,
- ne peut pas tourner en parallèle,
- casse quand on réordonne la suite.

```robot
Suite Setup    Reinitialiser Les Donnees
Test Setup     Creer Un Abonne Actif
```

Et **jamais de donnée fixe** pour ce qui doit être unique :

```robot
${email}=    Generer Un Email Unique    monTest
```

---

## 3. Le teardown n'est pas optionnel

```robot
Suite Teardown    Fermer Le Navigateur
```

Sans lui, un test qui échoue laisse le navigateur ouvert, la session active,
la donnée en base — et fait tomber les quarante tests suivants. C'est l'effet
domino, première cause de suites « instables ».

Le teardown s'exécute **même après un échec**. C'est toute sa raison d'être.

---

## 4. On attend un état, jamais une durée

```robot
Sleep    3s                                    ← INTERDIT
Wait Until Element Is Visible    id:liste      ← OUI
```

Si vous croyez avoir besoin d'un `Sleep`, c'est presque toujours qu'il vous
manque une condition à attendre. Les rares cas légitimes (attendre un
traitement asynchrone sans API de statut) se traitent avec
`Wait Until Keyword Succeeds`.

---

## 5. On vérifie le serveur, pas seulement l'écran

Une page verte ne prouve pas que la donnée a été enregistrée.

```robot
${numero}=    L'Abonnement Doit Etre Confirme

${abonnement}=    Lire Un Abonnement    ${numero}
Should Be Equal    ${abonnement}[statut]    actif
```

Le cas typique : l'interface affiche « résilié », mais le serveur n'a rien
enregistré. Sans la double vérification, vous ne le voyez jamais.

---

## 6. Les messages d'erreur sont pour celui qui lira le rapport à 8 h du matin

```robot
# Inutilisable
Should Be Equal As Numbers    ${montant}    1.80

# Exploitable
Should Be Equal As Numbers    ${montant}    1.80
...    msg=Offre integral + code PARISIEN10 : montant prélevé ${montant}, attendu 1.80
```

Un test rouge doit dire ce qui ne va pas **sans qu'on ait à ouvrir le code**.

---

## 7. On teste au niveau le plus bas possible

| Règle métier | Niveau |
|---|---|
| le tarif d'une offre | API |
| la politique de mot de passe | API |
| le calcul d'un code promo | API |
| l'abonné peut payer et voir sa confirmation | interface |

Un parcours d'interface par offre suffit. Tout le reste en API.

---

## 8. On prépare par l'API, on teste par l'interface

Pour tester la résiliation, on crée l'abonné par un `POST` (30 ms) au lieu de
rejouer tout le tunnel (8 s). C'est 200 fois plus rapide, et le test continue
de dire la vérité même si le tunnel de paiement est cassé.

---

## 9. Les mots de passe ne fuient pas dans les rapports

```robot
Input Password    id:mot_de_passe    ${MOT_DE_PASSE}
```

`Input Text` écrirait la valeur en clair dans `log.html`, qui finit souvent
publié par la CI.

Et jamais de secret réel dans un fichier versionné : variable d'environnement
ou coffre de la CI.

---

## 10. Un test connu comme défaillant reste visible

```robot
Un Test Connu Comme Defaillant
    [Tags]    robot:skip-on-failure    bug-ABO-1234
```

Le test apparaît en jaune au lieu de faire rougir la CI, mais il reste dans
le rapport. C'est plus honnête que de le commenter — un test commenté est un
test oublié. Toujours avec un numéro de ticket en face.

---

## 11. On nomme les tests en français, comme des phrases

```robot
Souscrire Avec Un Code Promo Applique La Remise Jusqu'Au Prelevement
Une Carte Refusee N'Ouvre Aucun Abonnement
L'Espace Abonne Est Inaccessible Sans Connexion
```

L'objectif : que le responsable produit abonnement puisse lire le rapport et
comprendre ce qui est couvert. Si le nom du test ne dit pas ce qu'il vérifie,
personne ne saura si sa suppression est grave.

---

## 12. On formate avec l'outil, pas à la main

```bash
.venv\Scripts\robotidy tests\ resources\ exercices\
```

`robotidy` est le formateur officiel. Il aligne tout, uniformise les
séparateurs et met fin aux débats d'indentation en revue de code.

---

## À garder en tête

Les trois causes d'échec d'une suite de tests, dans l'ordre :

1. **Instabilité** — des tests qui échouent au hasard. Plus personne ne les
   regarde. Cause principale : les attentes manquantes.
2. **Coût de maintenance** — pas de page objects, tout casse à chaque
   livraison.
3. **Illisibilité** — personne dans l'équipe produit ne sait ce qui est
   couvert, donc personne ne défend le temps passé dessus.

Les douze points ci-dessus visent exactement ces trois-là.
