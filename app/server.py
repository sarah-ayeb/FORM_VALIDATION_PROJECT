"""
Formulaire de contact local de démonstration (environnement contrôlé).

Ce serveur sert de cible aux tests de sécurité (XSS, injection SQL, données
très longues) qui ne doivent JAMAIS être lancés contre un site tiers.

- GET  /                   : formulaire (validation JavaScript côté client)
- GET  /?client_validation=off : même formulaire SANS validation JavaScript
                             (permet de tester la validation côté serveur)
- POST /submit             : validation côté serveur + enregistrement SQLite
                             (requête paramétrée) + page de confirmation
                             (données échappées avec html.escape)
- GET  /api/messages       : liste JSON des messages enregistrés (vérification)
- POST /api/reset          : vide la base (isolation des tests)
- GET  /health             : sonde de disponibilité

Lancement : python app/server.py [--port 8000]
Uniquement la bibliothèque standard Python est utilisée.
"""
import argparse
import html
import json
import re
import sqlite3
import sys
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import parse_qs, urlparse

BASE_DIR = Path(__file__).resolve().parent
DB_PATH = BASE_DIR / "data" / "messages.db"
FORM_HTML = (BASE_DIR / "static" / "form.html").read_text(encoding="utf-8")

EMAIL_RE = re.compile(r"^[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}$")
URL_RE = re.compile(r"^https?://[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)+(:\d{1,5})?(/[^\s]*)?$")
SUBJECTS = {"information": "Demande d'information",
            "support": "Support technique",
            "reclamation": "Réclamation",
            "autre": "Autre"}
LIMITS = {"first_name": 50, "last_name": 50, "email": 100, "website": 200, "message": 1000}
MESSAGE_MIN = 10


def init_db():
    DB_PATH.parent.mkdir(parents=True, exist_ok=True)
    with sqlite3.connect(DB_PATH) as con:
        con.execute("""CREATE TABLE IF NOT EXISTS messages (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            first_name TEXT NOT NULL, last_name TEXT NOT NULL,
            email TEXT NOT NULL, website TEXT, subject TEXT NOT NULL,
            message TEXT NOT NULL,
            created_at TEXT DEFAULT CURRENT_TIMESTAMP)""")


def validate(data):
    """Retourne un dict {champ: message d'erreur} (vide si tout est valide)."""
    errors = {}
    first = data.get("first_name", "").strip()
    last = data.get("last_name", "").strip()
    email = data.get("email", "").strip()
    website = data.get("website", "").strip()
    subject = data.get("subject", "").strip()
    message = data.get("message", "").strip()

    if not first:
        errors["first_name"] = "Le prénom est obligatoire."
    elif len(first) > LIMITS["first_name"]:
        errors["first_name"] = f"Le prénom ne doit pas dépasser {LIMITS['first_name']} caractères."
    if not last:
        errors["last_name"] = "Le nom est obligatoire."
    elif len(last) > LIMITS["last_name"]:
        errors["last_name"] = f"Le nom ne doit pas dépasser {LIMITS['last_name']} caractères."
    if not email:
        errors["email"] = "L'adresse email est obligatoire."
    elif len(email) > LIMITS["email"] or not EMAIL_RE.match(email):
        errors["email"] = "Format d'email invalide (exemple : nom@domaine.com)."
    if website and (len(website) > LIMITS["website"] or not URL_RE.match(website)):
        errors["website"] = "URL invalide : elle doit commencer par http:// ou https://."
    if subject not in SUBJECTS:
        errors["subject"] = "Veuillez choisir un sujet."
    if not message:
        errors["message"] = "Le message est obligatoire."
    elif len(message) < MESSAGE_MIN or len(message) > LIMITS["message"]:
        errors["message"] = (f"Le message doit contenir entre {MESSAGE_MIN} et "
                             f"{LIMITS['message']} caractères.")
    return errors


def page(title, body, status_class):
    return f"""<!DOCTYPE html>
<html lang="fr"><head><meta charset="utf-8"><title>{html.escape(title)}</title>
<link rel="stylesheet" href="/static/style.css"></head>
<body><main class="card {status_class}">{body}
<p><a id="back_link" href="/">&larr; Retour au formulaire</a></p></main></body></html>"""


class Handler(BaseHTTPRequestHandler):
    server_version = "DemoForm/1.0"

    def log_message(self, fmt, *args):  # journal discret
        sys.stderr.write("[server] " + fmt % args + "\n")

    def _send(self, code, content, ctype="text/html; charset=utf-8"):
        raw = content.encode("utf-8")
        self.send_response(code)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(raw)))
        # Défense en profondeur contre le XSS : aucun script inline autorisé
        # sur les pages de résultat.
        if ctype.startswith("text/html") and self.path.startswith("/submit"):
            self.send_header("Content-Security-Policy", "script-src 'none'")
        self.end_headers()
        self.wfile.write(raw)

    def do_GET(self):
        url = urlparse(self.path)
        if url.path == "/":
            qs = parse_qs(url.query)
            client = qs.get("client_validation", ["on"])[0] != "off"
            self._send(200, FORM_HTML.replace("__CLIENT_VALIDATION__", "true" if client else "false"))
        elif url.path.startswith("/static/"):
            f = (BASE_DIR / url.path.lstrip("/")).resolve()
            if BASE_DIR / "static" in f.parents and f.is_file():
                ctype = {".css": "text/css", ".js": "application/javascript"}.get(f.suffix, "text/plain")
                self._send(200, f.read_text(encoding="utf-8"), ctype + "; charset=utf-8")
            else:
                self._send(404, page("Introuvable", "<h1>404</h1>", "status-error"))
        elif url.path == "/api/messages":
            with sqlite3.connect(DB_PATH) as con:
                con.row_factory = sqlite3.Row
                rows = [dict(r) for r in con.execute("SELECT * FROM messages ORDER BY id")]
            self._send(200, json.dumps(rows, ensure_ascii=False), "application/json; charset=utf-8")
        elif url.path == "/health":
            self._send(200, '{"status": "ok"}', "application/json")
        else:
            self._send(404, page("Introuvable", "<h1>404 - Page introuvable</h1>", "status-error"))

    def do_POST(self):
        url = urlparse(self.path)
        length = int(self.headers.get("Content-Length", 0))
        if length > 100_000:
            self._send(413, page("Trop volumineux", "<h1>Requête trop volumineuse</h1>", "status-error"))
            return
        body = self.rfile.read(length).decode("utf-8", errors="replace")
        if url.path == "/api/reset":
            with sqlite3.connect(DB_PATH) as con:
                con.execute("DELETE FROM messages")
            self._send(200, '{"status": "reset"}', "application/json")
            return
        if url.path != "/submit":
            self._send(404, page("Introuvable", "<h1>404</h1>", "status-error"))
            return

        data = {k: v[0] for k, v in parse_qs(body, keep_blank_values=True).items()}
        errors = validate(data)
        if errors:
            items = "".join(
                f'<li class="server-error" data-field="{html.escape(k)}">{html.escape(v)}</li>'
                for k, v in errors.items())
            self._send(400, page("Erreur de validation",
                                 f'<h1 id="server_errors_title">Le formulaire contient des erreurs</h1>'
                                 f'<ul id="server_errors">{items}</ul>', "status-error"))
            return

        clean = {k: data.get(k, "").strip() for k in LIMITS}
        clean["subject"] = data["subject"]
        with sqlite3.connect(DB_PATH) as con:
            # Requête PARAMÉTRÉE : protège contre l'injection SQL
            cur = con.execute(
                "INSERT INTO messages (first_name, last_name, email, website, subject, message) "
                "VALUES (?, ?, ?, ?, ?, ?)",
                (clean["first_name"], clean["last_name"], clean["email"],
                 clean["website"], clean["subject"], clean["message"]))
            new_id = cur.lastrowid
        e = {k: html.escape(v) for k, v in clean.items()}  # échappement HTML contre le XSS
        recap = (f'<h1 id="success_title">Merci, votre message a bien été envoyé !</h1>'
                 f'<p>Référence : <strong id="message_id">{new_id}</strong></p>'
                 f'<dl id="recap">'
                 f'<dt>Prénom</dt><dd id="recap_first_name">{e["first_name"]}</dd>'
                 f'<dt>Nom</dt><dd id="recap_last_name">{e["last_name"]}</dd>'
                 f'<dt>Email</dt><dd id="recap_email">{e["email"]}</dd>'
                 f'<dt>Site web</dt><dd id="recap_website">{e["website"] or "-"}</dd>'
                 f'<dt>Sujet</dt><dd id="recap_subject">{html.escape(SUBJECTS[clean["subject"]])}</dd>'
                 f'<dt>Message</dt><dd id="recap_message">{e["message"]}</dd></dl>')
        self._send(200, page("Message envoyé", recap, "status-success"))


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--port", type=int, default=8000)
    args = parser.parse_args()
    init_db()
    srv = ThreadingHTTPServer(("127.0.0.1", args.port), Handler)
    print(f"Formulaire local disponible sur http://127.0.0.1:{args.port}/", flush=True)
    try:
        srv.serve_forever()
    except KeyboardInterrupt:
        pass


if __name__ == "__main__":
    main()
