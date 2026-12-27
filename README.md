# Projet 1 – Test et validation d'un formulaire web avec Robot Framework

Réalisé par **Sarah Ayeb** – Module Test et Validation – 2026-2027.

Automatisation de la validation d'un formulaire de contact avec **Python, Robot Framework,
RIDE, SeleniumLibrary, Selenium WebDriver et Google Chrome** (Windows 11).

## Cibles de test

| Cible | URL | Utilisation |
|---|---|---|
| Formulaire public WebDriverUniversity « Contact Us » (site d'entraînement à l'automatisation) | https://webdriveruniversity.com/Contact-Us/contactus.html | Tests fonctionnels TC01–TC15B |
| Formulaire local `app/server.py` (environnement contrôlé) | http://127.0.0.1:8000/ | Validation étendue (sujet, URL, longueur, validation serveur), **sécurité** (SQL, XSS), performance |

Les tests de sécurité (injection SQL, XSS, données très longues) sont exécutés **uniquement** sur le
formulaire local : aucune attaque n'est envoyée au site tiers.

## Résultats de la dernière campagne (exécution réelle du 27/12/2026)

| Tests | PASS | FAIL | Taux de réussite |
|---|---|---|---|
| 41 | 40 | 1 | 97,6 % |

Le seul échec, **TC09B**, signale une vraie anomalie du site public : l'adresse invalide
`sarah@example..com` est acceptée (« Thank You for your Message! »). Le test est conservé en échec
volontairement, car il documente ce défaut (voir le rapport, section 7.2).

## Architecture

```
form_validation_project/
├── app/                           formulaire local : server.py, static/form.html, static/style.css
├── resources/
│   ├── variables.robot            URLs, sélecteurs, messages attendus, jeux de données, seuils
│   ├── keywords.robot             navigateur, captures d'écran, mesures de temps
│   ├── public_form_keywords.robot keywords métier du formulaire public
│   ├── local_form_keywords.robot  keywords métier du formulaire local
│   └── LocalServerLibrary.py      démarre/arrête le serveur, lit la base (vérifs sécurité)
├── tests/
│   ├── 01_formulaire_public/      test_page_load, test_empty_fields, test_email_validation,
│   │                              test_valid_form, test_reset_form
│   └── 02_formulaire_local/       test_local_validation, test_security, test_performance
├── results/                       output.xml, log.html, report.html, performance_measures.csv
├── screenshots/                   captures « preuves » + captures automatiques d'échec (ECHEC_*)
├── video/                         make_demo_video.py + demo_projet_robot_framework.mp4
├── rapport/                       rapport_projet.docx + generate_rapport.py + figures/
├── requirements.txt
└── run_tests.bat
```

## Installation (Windows 11)

1. Installer **Python 3.10+** (cocher « Add Python to PATH ») et **Google Chrome**.
2. Dans un terminal, depuis le dossier du projet :

```bat
python -m pip install -r requirements.txt
python -m robot --version
```

chromedriver n'a pas besoin d'être installé : Selenium Manager le télécharge automatiquement
(une connexion Internet est nécessaire au premier lancement et pour le formulaire public).

## Exécution en ligne de commande

```bat
run_tests.bat              :: Chrome visible, puis ouverture de results\report.html
run_tests.bat headless     :: Chrome sans fenêtre (≈ 1 min 30)
```

Commandes équivalentes et variantes :

```bat
python -m robot --outputdir results tests
python -m robot --outputdir results --variable HEADLESS:True tests
python -m robot --outputdir results tests\02_formulaire_local\test_security.robot
python -m robot --outputdir results --include smoke tests
python -m robot --outputdir results --include demo --variable SELENIUM_SPEED:0.3s tests
```

Le serveur local est démarré et arrêté automatiquement par les suites `02_formulaire_local`.
Pour le lancer à la main et voir le formulaire : `python app\server.py` puis http://127.0.0.1:8000/.

Tags disponibles : `smoke`, `demo`, `formulaire-public`, `formulaire-local`, `completude`,
`format-email`, `soumission`, `reinitialisation`, `validation-etendue`, `securite`, `performance`,
`anomalie-potentielle`.

## Utilisation avec RIDE

1. Lancer RIDE : `python -m robotide` (ou `ride.exe`, dans le dossier `Scripts` de Python).
2. **File > Open Directory…** et choisir le dossier `form_validation_project`.
3. Le panneau *Test Suites* affiche `Tests > 01 Formulaire Public / 02 Formulaire Local` ;
   cliquer sur une suite pour voir ses tests (onglet *Editor*) ou son code source (onglet *Text Edit*).
4. Onglet **Run** : renseigner éventuellement le champ *Arguments*
   (ex. `--include demo --variable SELENIUM_SPEED:0.3s`) ou cocher les tests voulus dans l'arbre,
   puis cliquer sur **Start** (répondre *Yes* à « No tests selected. Continue anyway? » pour tout lancer).
5. À la fin, les boutons **Report** et **Log** ouvrent `report.html` et `log.html`.

Remarque : RIDE 2.2.4 affiche « Task Setup / Task Tags » dans *Text Edit* (synonymes) ;
les fichiers sur disque ne sont pas modifiés.

## Vidéo de démonstration

`video/demo_projet_robot_framework.mp4` : 1920×1080, 5 min 29 s, narration en français (voix
Windows « Hortense »), titres et annotations. Elle est enregistrée à partir de l'exécution réelle :
ouverture de RIDE, architecture du projet, lancement de 7 tests depuis RIDE avec Chrome visible
(données valides et invalides, messages d'erreur, XSS), puis `report.html` et `log.html` de la
campagne complète.

Pour la régénérer (ne pas toucher la souris pendant l'enregistrement, ≈ 5 min) :

```bat
python -m pip install pywinauto mss pillow pyttsx3 imageio-ffmpeg
python video\make_demo_video.py all
```

Le script suppose un écran principal de 3000×2000 à 200 % (logique 1500×1000) ; les coordonnées des
clics dans RIDE sont à adapter pour une autre résolution.

## Rapport

`rapport/rapport_projet.docx` (Word, modifiable). Il est généré à partir des résultats réels :

```bat
python rapport\capture_figures.py      :: captures de report.html / log.html
python rapport\generate_rapport.py     :: lit results\output.xml et performance_measures.csv
```

À l'ouverture dans Word : clic droit sur la table des matières > *Mettre à jour le champ*,
et compléter l'établissement, le département et l'encadrant sur la page de garde.
