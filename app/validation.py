"""Regles metier du tunnel d'abonnement.

On isole les regles ici pour qu'elles soient identiques cote site web
et cote API. C'est aussi ce qui rend les messages d'erreur previsibles,
donc testables.
"""

import re

from .data import BASE, CARTE_OK, CARTE_REFUSEE, CODES_PROMO, offre

EMAIL_RE = re.compile(r"^[^@\s]+@[^@\s]+\.[a-z]{2,}$", re.IGNORECASE)


def valider_inscription(donnees):
    """Valide le formulaire d'inscription.

    Retourne un dictionnaire {champ: message}. Vide si tout est bon.
    """
    erreurs = {}

    email = (donnees.get("email") or "").strip()
    if not email:
        erreurs["email"] = "L'adresse e-mail est obligatoire."
    elif not EMAIL_RE.match(email):
        erreurs["email"] = "L'adresse e-mail n'est pas valide."
    elif BASE.compte(email):
        erreurs["email"] = "Un compte existe deja avec cette adresse."

    mot_de_passe = donnees.get("mot_de_passe") or ""
    if not mot_de_passe:
        erreurs["mot_de_passe"] = "Le mot de passe est obligatoire."
    elif not mot_de_passe_valide(mot_de_passe):
        erreurs["mot_de_passe"] = (
            "8 caracteres minimum, avec une majuscule, un chiffre "
            "et un caractere special."
        )

    confirmation = donnees.get("confirmation") or ""
    if mot_de_passe and confirmation != mot_de_passe:
        erreurs["confirmation"] = "Les deux mots de passe ne correspondent pas."

    if not donnees.get("cgv"):
        erreurs["cgv"] = "Vous devez accepter les conditions generales."

    code = (donnees.get("code_promo") or "").strip().upper()
    if code and code not in CODES_PROMO:
        erreurs["code_promo"] = "Ce code promotionnel n'existe pas."

    if offre(donnees.get("offre")) is None:
        erreurs["offre"] = "Veuillez choisir une offre."

    return erreurs


def mot_de_passe_valide(mot_de_passe):
    return (
        len(mot_de_passe) >= 8
        and re.search(r"[A-Z]", mot_de_passe)
        and re.search(r"[0-9]", mot_de_passe)
        and re.search(r"[^A-Za-z0-9]", mot_de_passe)
    )


def prix_final(offre_id, code_promo=None):
    """Prix du premier mois, remise appliquee, arrondi au centime."""
    o = offre(offre_id)
    if o is None:
        return None
    prix = o["prix"]
    remise = CODES_PROMO.get((code_promo or "").strip().upper(), 0)
    return round(prix * (100 - remise) / 100, 2)


def valider_paiement(donnees):
    """Valide la carte bancaire. Retourne {champ: message}."""
    erreurs = {}

    numero = (donnees.get("numero_carte") or "").replace(" ", "")
    if not numero:
        erreurs["numero_carte"] = "Le numero de carte est obligatoire."
    elif not numero.isdigit() or len(numero) != 16:
        erreurs["numero_carte"] = "Le numero de carte doit contenir 16 chiffres."
    elif numero == CARTE_REFUSEE:
        erreurs["numero_carte"] = "Paiement refuse par votre banque."
    elif numero != CARTE_OK:
        erreurs["numero_carte"] = "Carte inconnue. Utilisez une carte de test."

    expiration = (donnees.get("expiration") or "").strip()
    if not re.match(r"^(0[1-9]|1[0-2])/\d{2}$", expiration):
        erreurs["expiration"] = "Format attendu : MM/AA."

    cvv = (donnees.get("cvv") or "").strip()
    if not re.match(r"^\d{3}$", cvv):
        erreurs["cvv"] = "Le cryptogramme doit contenir 3 chiffres."

    return erreurs
