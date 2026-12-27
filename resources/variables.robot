*** Settings ***
Documentation     Variables globales du projet : URLs, navigateur, délais, sélecteurs
...               et jeux de données. Aucun scénario ici : uniquement des données.

*** Variables ***
# ---------------------------------------------------------------- Navigateur
${BROWSER}                chrome
${HEADLESS}               False
${WINDOW_WIDTH}           1600
${WINDOW_HEIGHT}          1000
${TIMEOUT}                10s
${SELENIUM_SPEED}         0s

# ------------------------------------------------- Formulaire public (cible 1)
${PUBLIC_URL}             https://webdriveruniversity.com/Contact-Us/contactus.html
${PUBLIC_TITLE}           WebDriver | Contact Us
${PUB_FIRST_NAME}         name:first_name
${PUB_LAST_NAME}          name:last_name
${PUB_EMAIL}              name:email
${PUB_MESSAGE}            name:message
${PUB_SUBMIT}             css:#form_buttons input[type="submit"]
${PUB_RESET}              css:#form_buttons input[type="reset"]
${PUB_SUCCESS_TITLE}      css:#contact_reply h1
${MSG_PUB_SUCCESS}        Thank You for your Message!
${MSG_PUB_REQUIRED}       Error: all fields are required
${MSG_PUB_BAD_EMAIL}      Error: Invalid email address

# ---------------------------------------------- Formulaire local (cible 2)
${LOCAL_PORT}             8000
${LOCAL_URL}              http://127.0.0.1:${LOCAL_PORT}/
${LOCAL_URL_NO_JS}        http://127.0.0.1:${LOCAL_PORT}/?client_validation=off
${LOC_TITLE}              Formulaire de contact - Démo locale
${LOC_FIRST_NAME}         id:first_name
${LOC_LAST_NAME}          id:last_name
${LOC_EMAIL}              id:email
${LOC_WEBSITE}            id:website
${LOC_SUBJECT}            id:subject
${LOC_MESSAGE}            id:message
${LOC_SUBMIT}             id:submit_button
${LOC_RESET}              id:reset_button
${LOC_SUMMARY}            id:error_summary
${LOC_SUCCESS_TITLE}      id:success_title
${LOC_SERVER_ERRORS}      id:server_errors
${MSG_LOC_SUCCESS}        Merci, votre message a bien été envoyé !
${MSG_LOC_FIRST_REQ}      Le prénom est obligatoire.
${MSG_LOC_LAST_REQ}       Le nom est obligatoire.
${MSG_LOC_EMAIL_REQ}      L'adresse email est obligatoire.
${MSG_LOC_EMAIL_BAD}      Format d'email invalide (exemple : nom@domaine.com).
${MSG_LOC_URL_BAD}        URL invalide : elle doit commencer par http:// ou https://.
${MSG_LOC_SUBJECT_REQ}    Veuillez choisir un sujet.
${MSG_LOC_MESSAGE_REQ}    Le message est obligatoire.
${MSG_LOC_MESSAGE_LEN}    Le message doit contenir entre 10 et 1000 caractères.

# ------------------------------------------------------------- Jeux de données
${VALID_FIRST_NAME}       Sarah
${VALID_LAST_NAME}        Ayeb
${VALID_EMAIL}            sarah.ayeb@example.com
${VALID_WEBSITE}          https://www.example.com
${VALID_SUBJECT}          information
${VALID_MESSAGE}          Bonjour, ceci est un message de test automatisé avec Robot Framework.
${SPECIAL_FIRST_NAME}     Sârah-Éloïse
${SPECIAL_LAST_NAME}      D'Ayeb Ben-Ali
${SPECIAL_MESSAGE}        Caractères spéciaux : é è à ç ù € £ $ % & * ( ) # @ ! ? « » ü ñ 你好
${SPACES}                 ${SPACE * 5}

# ----------------------------------------------------- Charges de sécurité
${SQLI_PAYLOAD}           ' OR '1'='1
${SQLI_DROP_PAYLOAD}      Robert'); DROP TABLE messages;--
${XSS_SCRIPT_PAYLOAD}     <script>alert('XSS')</script>
${XSS_IMG_PAYLOAD}        <img src=x onerror=alert('XSS')>
${HTML_SPECIAL_PAYLOAD}   <b>gras</b> & "guillemets" 'apostrophes' < > &amp;

# ------------------------------------------------------- Seuils de performance
${MAX_LOCAL_LOAD_MS}      3000
${MAX_PUBLIC_LOAD_MS}     8000
${MAX_SUBMIT_MS}          2000
