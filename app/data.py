"""Donnees en memoire du simulateur d'abonnement.

Tout est volatil : un appel a POST /api/v1/_reset remet l'etat d'origine.
C'est exactement ce qu'on veut pour des tests : un etat de depart connu.
"""

import copy
import itertools
import threading

# ---------------------------------------------------------------------------
# Catalogue d'offres (statique, ne change jamais)
# ---------------------------------------------------------------------------

OFFRES = [
    {
        "id": "numerique",
        "nom": "Numerique",
        "libelle": "Le Parisien Numerique",
        "prix": 1.00,
        "prix_apres": 9.99,
        "duree_promo_mois": 3,
        "engagement": False,
        "avantages": [
            "Tous les articles en illimite",
            "Le journal en version numerique",
            "Newsletters exclusives",
        ],
    },
    {
        "id": "integral",
        "nom": "Integral",
        "libelle": "Le Parisien Integral",
        "prix": 2.00,
        "prix_apres": 19.99,
        "duree_promo_mois": 3,
        "engagement": True,
        "avantages": [
            "Tout le Numerique",
            "Le journal papier livre chaque matin",
            "Acces aux archives depuis 1944",
        ],
    },
    {
        "id": "weekend",
        "nom": "Weekend",
        "libelle": "Le Parisien Weekend",
        "prix": 1.50,
        "prix_apres": 12.99,
        "duree_promo_mois": 2,
        "engagement": False,
        "avantages": [
            "Tous les articles en illimite",
            "Le magazine Weekend du vendredi",
        ],
    },
]

# ---------------------------------------------------------------------------
# Codes promo acceptes
# ---------------------------------------------------------------------------

CODES_PROMO = {
    "PARISIEN10": 10,  # -10 %
    "ETUDIANT50": 50,  # -50 %
}

# ---------------------------------------------------------------------------
# Cartes bancaires de test (comme chez un vrai PSP type Stripe)
# ---------------------------------------------------------------------------

CARTE_OK = "4242424242424242"
CARTE_REFUSEE = "4000000000000002"

# ---------------------------------------------------------------------------
# Compte de demonstration, toujours present apres un reset
# ---------------------------------------------------------------------------

COMPTE_DEMO = {
    "email": "abonne@leparisien.fr",
    "mot_de_passe": "Motdepasse1!",
    "numero_abonnement": "AB-100000",
    "offre": "integral",
    "statut": "actif",
}


class Base:
    """Petit magasin de donnees protege par un verrou.

    Flask sert plusieurs requetes en parallele : on evite les surprises.
    """

    def __init__(self):
        self._verrou = threading.Lock()
        self.reset()

    def reset(self):
        with self._verrou:
            self.comptes = {COMPTE_DEMO["email"]: copy.deepcopy(COMPTE_DEMO)}
            self.abonnements = {
                COMPTE_DEMO["numero_abonnement"]: {
                    "numero": COMPTE_DEMO["numero_abonnement"],
                    "email": COMPTE_DEMO["email"],
                    "offre": COMPTE_DEMO["offre"],
                    "statut": "actif",
                    "prix_paye": 2.00,
                }
            }
            self._compteur = itertools.count(100001)
            self.jetons = {}

    # -- comptes ------------------------------------------------------------

    def compte(self, email):
        return self.comptes.get((email or "").strip().lower())

    def creer_compte(self, email, mot_de_passe, offre, prix_paye):
        with self._verrou:
            numero = "AB-%d" % next(self._compteur)
            email = email.strip().lower()
            self.comptes[email] = {
                "email": email,
                "mot_de_passe": mot_de_passe,
                "numero_abonnement": numero,
                "offre": offre,
                "statut": "actif",
            }
            self.abonnements[numero] = {
                "numero": numero,
                "email": email,
                "offre": offre,
                "statut": "actif",
                "prix_paye": prix_paye,
            }
            return self.abonnements[numero]

    # -- abonnements --------------------------------------------------------

    def abonnement(self, numero):
        return self.abonnements.get((numero or "").strip().upper())

    def resilier(self, numero):
        with self._verrou:
            abo = self.abonnements.get((numero or "").strip().upper())
            if abo is None:
                return None
            abo["statut"] = "resilie"
            compte = self.comptes.get(abo["email"])
            if compte:
                compte["statut"] = "resilie"
            return abo

    # -- jetons d'API -------------------------------------------------------

    def creer_jeton(self, email):
        with self._verrou:
            jeton = "tok_%s" % abs(hash((email, len(self.jetons))))
            self.jetons[jeton] = email
            return jeton

    def email_du_jeton(self, jeton):
        return self.jetons.get(jeton)


BASE = Base()


def offre(offre_id):
    """Retourne l'offre demandee, ou None."""
    for o in OFFRES:
        if o["id"] == offre_id:
            return o
    return None
