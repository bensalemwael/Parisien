"""Lecture de fichiers de donnees metier (CSV, YAML) depuis Robot.

Volontairement minimaliste : l'interet pedagogique est de montrer qu'une
librairie maison de 20 lignes remplace souvent une dependance de plus.
"""

import csv
from pathlib import Path

from robot.api.deco import keyword, library

# resources/libs/FichiersDeDonnees.py -> on remonte de deux crans
RACINE = Path(__file__).resolve().parent.parent.parent


@library(scope="GLOBAL", version="1.0.0")
class FichiersDeDonnees:
    @keyword("Chemin Du Dossier De Donnees")
    def chemin_du_dossier_de_donnees(self) -> str:
        """Chemin absolu du dossier donnees/, quel que soit l'endroit d'ou
        Robot a ete lance.

        Ne construisez jamais un chemin relatif au repertoire courant dans un
        test : il change selon que vous lancez depuis la racine, depuis votre
        editeur ou depuis la CI.
        """
        return str(RACINE / "donnees")

    @keyword("Lire Le Fichier CSV")
    def lire_le_fichier_csv(self, chemin: str, separateur: str = ","):
        """Retourne une liste de dictionnaires, un par ligne du fichier.

        La premiere ligne du CSV donne les noms de colonnes, donc les cles.
        Cote Robot on ecrit ensuite ${ligne}[offre].
        """
        fichier = Path(chemin)
        if not fichier.is_absolute():
            fichier = RACINE / chemin
        if not fichier.exists():
            raise FileNotFoundError(f"Fichier de donnees introuvable : {fichier}")

        with fichier.open(encoding="utf-8-sig", newline="") as flux:
            lecteur = csv.DictReader(flux, delimiter=separateur)
            lignes = [dict(ligne) for ligne in lecteur]

        if not lignes:
            raise ValueError(
                f"Le fichier {fichier} ne contient aucune ligne de donnees. "
                "Un plan de test vide donne une campagne verte qui ne teste rien."
            )
        return lignes
