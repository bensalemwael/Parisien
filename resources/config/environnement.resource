*** Comments ***
Toutes les valeurs qui changent d'un environnement a l'autre vivent ICI,
et nulle part ailleurs. Jamais d'URL en dur dans un test.

On peut surcharger n'importe quelle variable en ligne de commande :

    robot -v URL_BASE:https://recette.leparisien.fr -v HEADLESS:false tests/


*** Variables ***
# --- Adresses ---------------------------------------------------------------
# Deux choix qui ne sont pas anodins :
#
# 1. Le port 5055, et pas 5000 : ce dernier est souvent deja pris sous Windows
#    (service Intel Graphics) et sous macOS (AirPlay).
#
# 2. 127.0.0.1, et pas "localhost" : sous Windows, "localhost" est d'abord
#    resolu en IPv6 (::1). Le serveur n'ecoutant qu'en IPv4, chaque requete
#    attend l'echec du premier essai avant de retomber sur IPv4 : 2 secondes
#    perdues A CHAQUE APPEL. Mesure faite sur ce poste : 2,05 s contre 0,03 s.
#    Si un jour vos tests sont inexplicablement lents, pensez-y en premier.
${URL_BASE}             http://127.0.0.1:5055
${URL_API}              http://127.0.0.1:5055/api/v1

# --- Navigateur -------------------------------------------------------------
# chrome | firefox | edge
${NAVIGATEUR}           chrome
# ${TRUE} par defaut. Pour VOIR le navigateur : robot -v HEADLESS:false ...
${HEADLESS}             ${TRUE}
${DELAI_SELENIUM}       10 seconds
# Ralentit chaque action, pratique pour observer : -v VITESSE:0.3 seconds
${VITESSE}              0 seconds

# --- Compte de demonstration (toujours present apres un reset) --------------
${EMAIL_DEMO}           abonne@leparisien.fr
${MOT_DE_PASSE_DEMO}    Motdepasse1!
${ABONNEMENT_DEMO}      AB-100000

# --- Cartes bancaires de test ----------------------------------------------
${CARTE_OK}             4242424242424242
${CARTE_REFUSEE}        4000000000000002
${EXPIRATION_OK}        12/30
${CVV_OK}               123

# --- Codes promo ------------------------------------------------------------
${PROMO_10}             PARISIEN10
${PROMO_50}             ETUDIANT50
