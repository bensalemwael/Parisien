"""Simulateur pedagogique du tunnel d'abonnement du Parisien.

Ce n'est PAS le vrai site. C'est une maquette locale, volontairement
simple, qui reproduit les situations qu'on rencontre en test :
formulaires, messages d'erreur, chargement asynchrone, session,
et une API REST.

Lancement :
    python -m app.server
    -> http://127.0.0.1:5055

Le port 5000 est deja pris sur beaucoup de postes Windows (service Intel
Graphics) et sur macOS (AirPlay). On utilise donc 5055 par defaut. Pour en
changer : PARISIEN_PORT=6000 python -m app.server

Preferez 127.0.0.1 a localhost dans vos URL de test : voir la note dans
resources/config/environnement.resource.
"""

import os

from flask import (
    Flask,
    jsonify,
    redirect,
    render_template,
    request,
    session,
    url_for,
)

from .data import BASE, CARTE_OK, CARTE_REFUSEE, OFFRES, offre
from .validation import prix_final, valider_inscription, valider_paiement

app = Flask(__name__)
app.secret_key = "cle-de-demo-non-secrete"
app.config["JSON_AS_ASCII"] = False


# ===========================================================================
#  SITE WEB (ce que pilote SeleniumLibrary)
# ===========================================================================


@app.route("/")
def accueil():
    return render_template("accueil.html", offres=OFFRES)


@app.route("/offres")
def offres():
    # Les tarifs sont reveles en JavaScript apres un court delai : c'est fait
    # expres, pour que vous appreniez a attendre au lieu de faire Sleep.
    #
    # Le delai est reglable : /offres?delai=3000 pour observer confortablement
    # ce qui se passe avant l'affichage.
    try:
        delai = max(0, min(int(request.args.get("delai", 800)), 30000))
    except ValueError:
        delai = 800
    return render_template("offres.html", offres=OFFRES, delai=delai)


@app.route("/inscription", methods=["GET", "POST"])
def inscription():
    offre_id = request.values.get("offre", "")

    if request.method == "GET":
        return render_template(
            "inscription.html",
            offres=OFFRES,
            offre_id=offre_id,
            erreurs={},
            valeurs={},
        )

    donnees = {
        "email": request.form.get("email", ""),
        "mot_de_passe": request.form.get("mot_de_passe", ""),
        "confirmation": request.form.get("confirmation", ""),
        "code_promo": request.form.get("code_promo", ""),
        "cgv": request.form.get("cgv") is not None,
        "offre": offre_id,
    }
    erreurs = valider_inscription(donnees)

    if erreurs:
        return (
            render_template(
                "inscription.html",
                offres=OFFRES,
                offre_id=offre_id,
                erreurs=erreurs,
                valeurs=donnees,
            ),
            200,
        )

    session["inscription"] = {
        "email": donnees["email"].strip().lower(),
        "mot_de_passe": donnees["mot_de_passe"],
        "offre": offre_id,
        "code_promo": donnees["code_promo"].strip().upper(),
    }
    return redirect(url_for("paiement"))


@app.route("/paiement", methods=["GET", "POST"])
def paiement():
    en_cours = session.get("inscription")
    if not en_cours:
        return redirect(url_for("offres"))

    montant = prix_final(en_cours["offre"], en_cours.get("code_promo"))
    contexte = {
        "offre": offre(en_cours["offre"]),
        "montant": montant,
        "email": en_cours["email"],
        "carte_ok": CARTE_OK,
        "carte_refusee": CARTE_REFUSEE,
    }

    if request.method == "GET":
        return render_template("paiement.html", erreurs={}, valeurs={}, **contexte)

    donnees = {
        "numero_carte": request.form.get("numero_carte", ""),
        "expiration": request.form.get("expiration", ""),
        "cvv": request.form.get("cvv", ""),
    }
    erreurs = valider_paiement(donnees)

    if erreurs:
        return render_template(
            "paiement.html", erreurs=erreurs, valeurs=donnees, **contexte
        )

    abo = BASE.creer_compte(
        en_cours["email"], en_cours["mot_de_passe"], en_cours["offre"], montant
    )
    session.pop("inscription", None)
    session["email"] = abo["email"]
    session["dernier_abonnement"] = abo["numero"]
    return redirect(url_for("confirmation"))


@app.route("/confirmation")
def confirmation():
    numero = session.get("dernier_abonnement")
    abo = BASE.abonnement(numero) if numero else None
    if abo is None:
        return redirect(url_for("offres"))
    return render_template("confirmation.html", abo=abo, offre=offre(abo["offre"]))


@app.route("/connexion", methods=["GET", "POST"])
def connexion():
    if request.method == "GET":
        return render_template("connexion.html", erreur=None, email="")

    email = request.form.get("email", "")
    mot_de_passe = request.form.get("mot_de_passe", "")
    compte = BASE.compte(email)

    if compte is None or compte["mot_de_passe"] != mot_de_passe:
        return render_template(
            "connexion.html",
            erreur="Identifiants incorrects. Veuillez reessayer.",
            email=email,
        )

    session["email"] = compte["email"]
    return redirect(url_for("mon_compte"))


@app.route("/mon-compte")
def mon_compte():
    email = session.get("email")
    compte = BASE.compte(email) if email else None
    if compte is None:
        return redirect(url_for("connexion"))
    abo = BASE.abonnement(compte["numero_abonnement"])
    return render_template("mon_compte.html", abo=abo, offre=offre(abo["offre"]))


@app.route("/resiliation", methods=["POST"])
def resiliation():
    email = session.get("email")
    compte = BASE.compte(email) if email else None
    if compte is None:
        return redirect(url_for("connexion"))
    BASE.resilier(compte["numero_abonnement"])
    return redirect(url_for("mon_compte"))


@app.route("/deconnexion")
def deconnexion():
    session.clear()
    return redirect(url_for("accueil"))


# ===========================================================================
#  API REST (ce que pilote RequestsLibrary)
# ===========================================================================

API = "/api/v1"


@app.get(API + "/offres")
def api_offres():
    return jsonify({"offres": OFFRES, "total": len(OFFRES)})


@app.get(API + "/offres/<offre_id>")
def api_offre(offre_id):
    o = offre(offre_id)
    if o is None:
        return jsonify({"erreur": "offre_introuvable", "id": offre_id}), 404
    return jsonify(o)


@app.post(API + "/abonnements")
def api_creer_abonnement():
    corps = request.get_json(silent=True) or {}
    donnees = {
        "email": corps.get("email", ""),
        "mot_de_passe": corps.get("mot_de_passe", ""),
        "confirmation": corps.get("mot_de_passe", ""),
        "code_promo": corps.get("code_promo", ""),
        "cgv": corps.get("cgv", False),
        "offre": corps.get("offre", ""),
    }
    erreurs = valider_inscription(donnees)
    if erreurs:
        return jsonify({"erreur": "donnees_invalides", "details": erreurs}), 400

    montant = prix_final(donnees["offre"], donnees["code_promo"])
    abo = BASE.creer_compte(
        donnees["email"], donnees["mot_de_passe"], donnees["offre"], montant
    )
    return jsonify(abo), 201


@app.get(API + "/abonnements/<numero>")
def api_abonnement(numero):
    abo = BASE.abonnement(numero)
    if abo is None:
        return jsonify({"erreur": "abonnement_introuvable", "numero": numero}), 404
    return jsonify(abo)


@app.delete(API + "/abonnements/<numero>")
def api_resilier(numero):
    abo = BASE.resilier(numero)
    if abo is None:
        return jsonify({"erreur": "abonnement_introuvable", "numero": numero}), 404
    return jsonify(abo)


@app.post(API + "/auth/login")
def api_login():
    corps = request.get_json(silent=True) or {}
    compte = BASE.compte(corps.get("email", ""))
    if compte is None or compte["mot_de_passe"] != corps.get("mot_de_passe"):
        return jsonify({"erreur": "identifiants_invalides"}), 401
    return jsonify({"jeton": BASE.creer_jeton(compte["email"]), "type": "Bearer"})


@app.get(API + "/moncompte")
def api_mon_compte():
    entete = request.headers.get("Authorization", "")
    jeton = entete[7:] if entete.startswith("Bearer ") else ""
    email = BASE.email_du_jeton(jeton)
    if email is None:
        return jsonify({"erreur": "non_authentifie"}), 401
    compte = BASE.compte(email)
    return jsonify(BASE.abonnement(compte["numero_abonnement"]))


@app.post(API + "/_reset")
def api_reset():
    """Remet la base a son etat initial. A appeler en Suite Setup."""
    BASE.reset()
    return jsonify({"statut": "reinitialise"})


@app.get(API + "/_sante")
def api_sante():
    """Sonde de disponibilite : sert a attendre que le serveur soit pret."""
    return jsonify({"statut": "ok"})


if __name__ == "__main__":
    port = int(os.environ.get("PARISIEN_PORT", "5055"))
    app.run(host="127.0.0.1", port=port, debug=False, threaded=True)
