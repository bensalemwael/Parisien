# Aide-mémoire — RequestsLibrary (tests d'API)

---

## Pourquoi tester l'API quand on teste un site

Un test d'API est **20 à 50 fois plus rapide** qu'un test d'interface, et il
ne casse pas quand un graphiste déplace un bouton.

La règle du métier : on descend chaque vérification au niveau le plus bas
possible.

| À vérifier | Où le tester |
|---|---|
| « l'offre Intégral coûte 2 € » | API |
| « le code promo ETUDIANT50 fait −50 % » | API |
| « un e-mail invalide est refusé » | API |
| « l'abonné peut aller jusqu'au paiement » | interface |
| « le montant affiché est le montant prélevé » | interface **et** API |

C'est ce qu'on appelle la pyramide des tests : beaucoup d'API, quelques
parcours d'interface.

---

## Session

```robot
*** Settings ***
Library    RequestsLibrary
Library    Collections

*** Keywords ***
Ouvrir La Session API
    Create Session    parisien    ${URL_API}
```

Une session garde la connexion ouverte entre les appels : c'est plus rapide,
et ça conserve les cookies.

---

## Appels

```robot
${r}=    GET On Session       parisien    /offres
${r}=    GET On Session       parisien    /offres    params=${filtres}
${r}=    POST On Session      parisien    /abonnements    json=${corps}
${r}=    PUT On Session       parisien    /abonnements/AB-1    json=${corps}
${r}=    DELETE On Session    parisien    /abonnements/AB-1
${r}=    PATCH On Session     parisien    /abonnements/AB-1    json=${corps}
```

Options utiles :

```robot
expected_status=201        assertion intégrée sur le code HTTP
expected_status=anything   n'échoue jamais sur le code
headers=${entetes}
timeout=10
```

---

## Lire la réponse

```robot
${r.status_code}                     200
${r.json()}                          le corps décodé
${r.json()}[total]                   une clé
${r.json()}[offres][0][id]           un chemin imbriqué
${r.text}                            le corps brut
${r.headers}[Content-Type]
${r.elapsed.total_seconds()}         durée de l'appel
```

---

## Vérifier

```robot
Status Should Be    200    ${r}
Should Be Equal As Integers    ${r.json()}[total]    3
Should Be Equal    ${r.json()}[statut]    actif
Dictionary Should Contain Key    ${r.json()}    numero
Length Should Be    ${r.json()}[offres]    3
```

Deux réflexes :

1. **Vérifier le code HTTP avant le contenu.** Un 500 qui renvoie du JSON
   valide reste un 500.
2. **Tester les cas d'erreur autant que le cas nominal.** 400, 401, 404, 409
   — c'est là que se trouvent les vrais problèmes.

---

## Construire un corps

```robot
${corps}=    Create Dictionary
...    email=${email}
...    mot_de_passe=${mot_de_passe}
...    offre=integral
...    cgv=${TRUE}

${r}=    POST On Session    parisien    /abonnements    json=${corps}
...    expected_status=201
```

Attention : `${TRUE}` est un booléen, `TRUE` est la chaîne « TRUE ».

---

## Authentification

```robot
${corps}=    Create Dictionary    email=${EMAIL}    mot_de_passe=${MDP}
${r}=        POST On Session    parisien    /auth/login    json=${corps}
${jeton}=    Set Variable    ${r.json()}[jeton]

${entetes}=  Create Dictionary    Authorization=Bearer ${jeton}
${r}=        GET On Session    parisien    /moncompte    headers=${entetes}
```

Les trois tests à ne jamais oublier : **sans jeton**, **avec un jeton
invalide**, **avec de mauvais identifiants**.

Point de sécurité classique : le message d'erreur doit être **identique**
pour « mot de passe faux » et « compte inconnu ». Sinon on permet d'énumérer
les adresses e-mail des abonnés — c'est une fuite de données personnelles.

---

## Préparer les données par l'API

Le principe le plus rentable de tout ce dépôt :

> **On prépare par l'API, on teste par l'interface.**

Pour tester la résiliation, il faut un abonné actif. Deux façons :

| Méthode | Durée | Fragilité |
|---|---|---|
| rejouer tout le tunnel dans le navigateur | ~8 s | casse si le paiement casse |
| `POST /abonnements` | ~30 ms | indépendante |

La seconde est 200 fois plus rapide **et** plus fiable : si le tunnel de
paiement tombe en panne, le test de résiliation continue de dire la vérité.

> Un test ne doit échouer que pour la raison qu'il annonce.

Exemple, dans [tests/06_parcours/02_espace_abonne_et_resiliation.robot](../tests/06_parcours/02_espace_abonne_et_resiliation.robot) :

```robot
Creer Un Abonne Actif
    ${email}=         Generer Un Email Unique    abonne
    ${abonnement}=    Creer Un Abonnement Par L'API    ${email}    ${MDP}    integral
    Set Test Variable    ${EMAIL_COURANT}     ${email}
    Set Test Variable    ${NUMERO_COURANT}    ${abonnement}[numero]
    Delete All Cookies
```

---

## Repartir d'un état connu

Un test qui dépend de ce qu'a laissé le test précédent est un test qu'on ne
peut pas rejouer.

```robot
Suite Setup    Reinitialiser Les Donnees
```

Et **jamais d'adresse e-mail fixe** : sans ça, le test passe la première fois
et échoue toutes les suivantes avec « un compte existe déjà ». C'est le grand
classique.

```robot
${email}=    Generer Un Email Unique    monTest
```
