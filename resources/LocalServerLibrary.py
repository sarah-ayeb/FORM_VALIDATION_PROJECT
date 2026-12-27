"""Bibliothèque Python utilisée par Robot Framework pour piloter le serveur local.

Elle démarre / arrête le formulaire local et interroge son API de vérification
(nombre de messages enregistrés, dernier message) afin de contrôler ce qui a
réellement été stocké en base après une tentative d'injection.
"""
import json
import subprocess
import sys
import time
import urllib.error
import urllib.request
from pathlib import Path

from robot.api import logger
from robot.api.deco import keyword, library

PROJECT_DIR = Path(__file__).resolve().parent.parent


@library(scope="GLOBAL")
class LocalServerLibrary:

    def __init__(self, port=8000):
        self.port = int(port)
        self.base = f"http://127.0.0.1:{self.port}"
        self._proc = None

    def _get(self, path, timeout=3):
        with urllib.request.urlopen(self.base + path, timeout=timeout) as r:
            return r.status, r.read().decode("utf-8")

    @keyword("Local Server Should Be Running")
    def local_server_should_be_running(self):
        try:
            status, _ = self._get("/health")
        except (urllib.error.URLError, OSError) as err:
            raise AssertionError(f"Serveur local indisponible : {err}")
        if status != 200:
            raise AssertionError(f"Statut inattendu : {status}")

    @keyword("Start Local Form Server")
    def start_local_form_server(self, timeout=15):
        """Démarre app/server.py s'il ne tourne pas déjà, puis attend /health."""
        try:
            self.local_server_should_be_running()
            logger.info("Serveur local déjà démarré, réutilisation.")
            return
        except AssertionError:
            pass
        log = open(PROJECT_DIR / "results" / "local_server.log", "w", encoding="utf-8")
        self._proc = subprocess.Popen(
            [sys.executable, str(PROJECT_DIR / "app" / "server.py"), "--port", str(self.port)],
            stdout=log, stderr=subprocess.STDOUT, cwd=str(PROJECT_DIR))
        end = time.time() + float(timeout)
        while time.time() < end:
            try:
                self.local_server_should_be_running()
                logger.info(f"Serveur local démarré (PID {self._proc.pid}) sur {self.base}")
                return
            except AssertionError:
                time.sleep(0.2)   # attente active bornée (pas un Sleep fixe)
        raise AssertionError("Le serveur local n'a pas démarré à temps.")

    @keyword("Stop Local Form Server")
    def stop_local_form_server(self):
        if self._proc and self._proc.poll() is None:
            self._proc.terminate()
            self._proc.wait(timeout=10)
            logger.info("Serveur local arrêté.")
        self._proc = None

    @keyword("Clear Stored Messages")
    def clear_stored_messages(self):
        req = urllib.request.Request(self.base + "/api/reset", data=b"", method="POST")
        urllib.request.urlopen(req, timeout=3).close()

    @keyword("Get Stored Messages")
    def get_stored_messages(self):
        _, body = self._get("/api/messages")
        return json.loads(body)

    @keyword("Get Stored Message Count")
    def get_stored_message_count(self):
        return len(self.get_stored_messages())

    @keyword("Get Last Stored Message")
    def get_last_stored_message(self):
        rows = self.get_stored_messages()
        if not rows:
            raise AssertionError("Aucun message enregistré en base.")
        return rows[-1]
