"""Librairie Python maison, appelable depuis Robot Framework.

A retenir : des qu'un traitement devient penible a ecrire en Robot
(calcul, expression reguliere, manipulation de dates), on le descend en
Python. Le nom du mot-cle cote Robot est celui donne par @keyword.

On l'importe dans un test avec :

    Library    ../../resources/libs/DonneesAbonne.py
"""

import re
import uuid
from datetime import date

import requests
from robot.api.deco import keyword, library


@library(scope="GLOBAL", version="1.0.0")
class DonneesAbonne:
    """Generation de jeux de donnees et petits calculs d'abonnement."""

    @keyword("Generer Un Email Unique")
    def generer_un_email_unique(self, prefixe: str = "test") -> str:
        """Retourne une adresse jamais utilisee, du type test-a1b2c3d4@exemple.fr.

        Indispensable : un test qui reutilise toujours la meme adresse
        echoue au deuxieme lancement ("un compte existe deja").
        """
        return f"{prefixe}-{uuid.uuid4().hex[:8]}@exemple.fr"

    @keyword("Generer Un Mot De Passe Valide")
    def generer_un_mot_de_passe_valide(self) -> str:
        """Mot de passe qui respecte la politique du site."""
        return f"Parisien{uuid.uuid4().hex[:4]}!"

    @keyword("Convertir Le Prix En Nombre")
    def convertir_le_prix_en_nombre(self, texte: str) -> float:
        """Extrait 1.0 de "1,00 EUR / mois" ou de "1.00 EUR".

        Accepte la virgule comme separateur decimal : c'est le cas dans la
        plupart des interfaces francaises.
        """
        trouve = re.search(r"(\d+[.,]\d{2})", texte or "")
        if not trouve:
            raise ValueError(f"Aucun prix trouve dans : {texte!r}")
        return float(trouve.group(1).replace(",", "."))

    @keyword("Appliquer La Remise")
    def appliquer_la_remise(self, prix, pourcentage) -> float:
        """Prix apres remise, arrondi au centime."""
        return round(float(prix) * (100 - float(pourcentage)) / 100, 2)

    @keyword("Le Numero D'Abonnement Doit Etre Bien Forme")
    def le_numero_dabonnement_doit_etre_bien_forme(self, numero: str) -> None:
        """Verifie le format AB-###### et leve une erreur claire sinon."""
        if not re.fullmatch(r"AB-\d{6}", numero or ""):
            raise AssertionError(
                f"Numero d'abonnement invalide : {numero!r}. Format attendu : AB-123456"
            )

    @keyword("Date D'Expiration Future")
    def date_dexpiration_future(self, annees: int = 4) -> str:
        """Retourne une date de carte au format MM/AA, toujours dans le futur.

        Ecrire "12/30" en dur dans un test, c'est se preparer une panne
        en 2030. Ce mot-cle evite le probleme.
        """
        cible = date.today().year + int(annees)
        return f"12/{str(cible)[-2:]}"

    @keyword("Reinitialiser Le Simulateur")
    def reinitialiser_le_simulateur(
        self, url_api: str = "http://127.0.0.1:5055/api/v1"
    ) -> None:
        """Remet les donnees du simulateur a zero, sans passer par RequestsLibrary.

        Pratique dans les suites d'interface, qui n'ont pas besoin d'ouvrir
        une session HTTP juste pour ca.
        """
        reponse = requests.post(f"{url_api}/_reset", timeout=10)
        reponse.raise_for_status()
