# Glossaire — le vocabulaire de l'abonnement presse

Ce glossaire est **générique au secteur de la presse**, pas spécifique aux
outils internes du Parisien : je ne les connais pas. Considérez-le comme une
base pour comprendre les réunions la première semaine, et complétez-le avec
ce que vous entendrez sur place.

---

## Le tunnel

**Tunnel de souscription** (ou *funnel*) — l'enchaînement d'écrans entre
« je clique sur l'offre » et « je suis abonné ». Typiquement :
offres → création de compte → paiement → confirmation.

C'est l'objet le plus critique du périmètre : chaque écran perd des visiteurs.

**Taux de conversion** — proportion de visiteurs qui vont jusqu'au bout. Une
régression sur le tunnel se mesure directement en chiffre d'affaires, d'où
l'importance des tests de non-régression dessus.

**Étape bloquante** — une validation qui empêche de continuer (CGV non
cochées, carte refusée). Ce sont les cas de test les plus rentables : ils
protègent contre les blocages accidentels.

---

## Les offres

**Offre / Formule** — le produit vendu. Numérique, Intégral (numérique +
papier), Week-end…

**Prix d'appel** — le tarif promotionnel des premiers mois (1 € / mois
pendant 3 mois). À ne pas confondre avec le **tarif plein** appliqué ensuite.

C'est une source de bugs classique : le prix affiché sur la page d'offres est
le prix d'appel, celui du prélèvement du 4ᵉ mois est le tarif plein. Les deux
doivent être testés.

**Engagement** — durée pendant laquelle l'abonné ne peut pas résilier
librement (souvent 12 mois). Une offre « sans engagement » est résiliable
à tout moment.

**Code promotionnel** — réduction supplémentaire. Attention aux règles de
cumul avec le prix d'appel : c'est là que se cachent les erreurs de calcul.

**Période d'essai** — accès gratuit ou à prix réduit sur une durée limitée.

---

## Le paiement

**PSP** (*Payment Service Provider*) — le prestataire de paiement (Stripe,
Adyen, Payline…). En recette, il fournit des **cartes de test** avec des
comportements déterministes : une carte qui passe, une qui est refusée, une
qui déclenche une authentification forte.

Dans le simulateur de ce dépôt : `4242 4242 4242 4242` passe,
`4000 0000 0000 0002` est refusée.

**3-D Secure / authentification forte (SCA)** — la validation par
l'application bancaire. Rend les tests d'interface nettement plus délicats :
il faut souvent un mode de contournement en recette.

**Prélèvement récurrent** — le débit mensuel automatique. Le tester demande
soit un moyen d'avancer l'horloge, soit des tests d'API sur le planificateur.

**Échec de prélèvement / impayé** — le débit mensuel est refusé. Déclenche
généralement des relances puis une suspension. Circuit à couvrir en test :
un abonné en impayé ne doit plus avoir accès au contenu payant.

---

## Le cycle de vie

**Statut d'abonnement** — `actif`, `suspendu`, `résilié`, `expiré`. Toute
transition entre deux statuts est un cas de test.

**Résiliation** — l'arrêt volontaire. En France, la **résiliation en trois
clics** est une obligation légale depuis 2023 pour les contrats souscrits en
ligne : le parcours doit être aussi simple que la souscription. C'est une
fonctionnalité qu'on veut couverte par des tests, pas seulement pour la
qualité — pour la conformité.

**Préavis** — délai entre la demande de résiliation et la fin effective.
L'abonné garde généralement l'accès jusqu'à la fin de la période payée.

**Réengagement / reconquête** — les parcours pour faire revenir un abonné
résilié.

**Churn** — le taux de résiliation. L'indicateur que suit toute l'équipe.

---

## L'accès au contenu

**Paywall** — le mur payant. Le mécanisme qui décide si un article est
lisible.

**Métered paywall** — « n articles gratuits par mois, puis payant ».

**Hard paywall** — tout est payant, rien de gratuit.

**Article premium / abonnés** — contenu réservé.

**Droits d'accès (*entitlements*)** — ce à quoi un abonné a droit selon sa
formule. Le test essentiel : un abonné Numérique ne doit **pas** accéder aux
contenus réservés à l'Intégral, et un abonné résilié perd ses droits à la
bonne date.

---

## Les comptes

**SSO** (*Single Sign-On*) — un compte unique pour le site, l'application
mobile et le journal numérique.

**Compte vs abonnement** — un compte peut exister sans abonnement (simple
inscription à une newsletter). Distinction importante : « créer un compte »
et « souscrire » sont deux actions différentes.

**Multi-comptes / foyer** — plusieurs utilisateurs sur un même abonnement.

---

## Côté test

**Environnements** — `local`, `dev`, `recette` (ou *staging*), `préprod`,
`prod`. Les tests automatisés tournent en recette et en préprod. **Jamais de
souscription de test en production** sans procédure explicite : ça crée de
vraies écritures comptables.

**Jeu de données** — les comptes et abonnements préparés pour les tests.
En presse, on a souvent besoin d'un abonné par statut et par formule.

**Non-régression** — la campagne qu'on rejoue à chaque livraison pour
vérifier que rien de connu n'est cassé.

**Smoke test** — le sous-ensemble minimal lancé juste après une mise en
production. Sur un périmètre abonnement, c'est typiquement : « la page des
offres s'affiche », « on peut aller jusqu'au paiement », « un abonné peut se
connecter ». Dans ce dépôt, ce sont les tests tagués `smoke` :

```powershell
.\tester.ps1 -Tag smoke
```

---

## Questions à poser dès la première semaine

Elles vous feront gagner un mois :

1. Quel est l'environnement de recette, et qui a le droit d'y créer des données ?
2. Y a-t-il déjà des tests automatisés ? Où ? Qui les lance ? Passent-ils ?
3. Selenium ou Browser (Playwright) ? Quelle version de Robot Framework ?
4. Le PSP a-t-il un mode test, et le 3-D Secure est-il contournable en recette ?
5. Existe-t-il des `data-test` dans le HTML, ou faut-il les demander ?
6. Comment remet-on les données de recette à zéro ?
7. Quels sont les trois parcours qu'il ne faut **jamais** casser ?
