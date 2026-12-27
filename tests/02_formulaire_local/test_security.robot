*** Settings ***
Documentation     Tests de sécurité de base (injection SQL, XSS, HTML, données longues). Exécutés UNIQUEMENT sur le formulaire local, environnement contrôlé et autorisé.
Resource          ../../resources/local_form_keywords.robot
Suite Setup       Start Local Environment
Suite Teardown    Stop Local Environment
Test Setup        Open Local Contact Form
Test Teardown     Capture Screenshot If Test Failed
Test Tags         formulaire-local    securite

*** Test Cases ***
SEC01 Injection SQL Dans Le Prenom Stockee Comme Texte
    [Documentation]    « ' OR '1'='1 » est enregistré littéralement (requête paramétrée) ;
    ...                exactement 1 ligne ajoutée, aucune erreur serveur.
    ${before}=    Get Stored Message Count
    Fill Local Contact Form    ${SQLI_PAYLOAD}    ${VALID_LAST_NAME}    ${VALID_EMAIL}
    ...    ${EMPTY}    ${VALID_SUBJECT}    ${VALID_MESSAGE}
    Submit Local Contact Form
    Local Submission Should Succeed
    Recap Should Show Literal Text    first_name    ${SQLI_PAYLOAD}
    Stored Message Count Should Be    ${before + 1}
    Last Stored Message Field Should Be    first_name    ${SQLI_PAYLOAD}

SEC02 Injection SQL Destructrice Sans Effet Sur La Base
    [Documentation]    « Robert'); DROP TABLE messages;-- » ne supprime pas la table.
    Fill Local Contact Form    ${VALID_FIRST_NAME}    ${VALID_LAST_NAME}    ${VALID_EMAIL}
    ...    ${EMPTY}    ${VALID_SUBJECT}    ${SQLI_DROP_PAYLOAD}
    Submit Local Contact Form
    Local Submission Should Succeed
    ${count}=    Get Stored Message Count
    Should Be True    ${count} >= 1    msg=La table messages doit toujours exister
    Last Stored Message Field Should Be    message    ${SQLI_DROP_PAYLOAD}

SEC03 Injection SQL Dans L Email Refusee
    [Documentation]    Côté client puis côté serveur, un email contenant une injection est refusé.
    Fill Local Contact Form    ${VALID_FIRST_NAME}    ${VALID_LAST_NAME}    ${SQLI_PAYLOAD}
    ...    ${EMPTY}    ${VALID_SUBJECT}    ${VALID_MESSAGE}
    Submit Local Contact Form
    Field Error Should Be    email    ${MSG_LOC_EMAIL_BAD}
    Open Local Contact Form Without Client Validation
    Fill Local Contact Form    ${VALID_FIRST_NAME}    ${VALID_LAST_NAME}    admin'--@example.com
    ...    ${EMPTY}    ${VALID_SUBJECT}    ${VALID_MESSAGE}
    Submit Local Contact Form
    Server Should Reject Field    email    ${MSG_LOC_EMAIL_BAD}

SEC04 XSS Balise Script Non Executee
    [Documentation]    « <script>alert('XSS')</script> » : aucune alerte, texte affiché littéralement.
    [Tags]    demo
    Fill Local Contact Form    ${VALID_FIRST_NAME}    ${VALID_LAST_NAME}    ${VALID_EMAIL}
    ...    ${EMPTY}    ${VALID_SUBJECT}    ${XSS_SCRIPT_PAYLOAD}
    Submit Local Contact Form
    Local Submission Should Succeed
    No JavaScript Alert Should Be Present
    Recap Should Show Literal Text    message    ${XSS_SCRIPT_PAYLOAD}
    ${scripts}=    Get Element Count    css:main script
    Should Be Equal As Integers    ${scripts}    0
    Last Stored Message Field Should Be    message    ${XSS_SCRIPT_PAYLOAD}
    Capture Evidence    SEC04_xss_affiche_comme_texte

SEC05 XSS Attribut Onerror Non Execute
    Fill Local Contact Form    ${XSS_IMG_PAYLOAD}    ${VALID_LAST_NAME}    ${VALID_EMAIL}
    ...    ${EMPTY}    ${VALID_SUBJECT}    ${VALID_MESSAGE}
    Submit Local Contact Form
    Local Submission Should Succeed
    No JavaScript Alert Should Be Present
    Recap Should Show Literal Text    first_name    ${XSS_IMG_PAYLOAD}
    Page Should Not Contain Element    css:#recap img

SEC06 Caracteres HTML Speciaux Affiches Litteralement
    Fill Local Contact Form    ${VALID_FIRST_NAME}    ${VALID_LAST_NAME}    ${VALID_EMAIL}
    ...    ${EMPTY}    ${VALID_SUBJECT}    ${HTML_SPECIAL_PAYLOAD}
    Submit Local Contact Form
    Local Submission Should Succeed
    Recap Should Show Literal Text    message    ${HTML_SPECIAL_PAYLOAD}

SEC07 Donnees Tres Longues Limitees Cote Client
    [Documentation]    L'attribut maxlength limite le prénom à 50 caractères.
    ${long}=    Evaluate    'A' * 300
    Input Text    ${LOC_FIRST_NAME}    ${long}
    ${value}=    Get Value    ${LOC_FIRST_NAME}
    Length Should Be    ${value}    50

SEC08 Donnees Tres Longues Refusees Cote Serveur
    [Documentation]    maxlength contourné par JavaScript (client malveillant) : le serveur
    ...                refuse 5000 caractères dans le prénom et le message.
    [Setup]    Open Local Contact Form Without Client Validation
    ${before}=    Get Stored Message Count
    Fill Local Form With Valid Data
    ${long}=    Evaluate    'A' * 5000
    Set Field Value With JavaScript    first_name    ${long}
    Set Field Value With JavaScript    message    ${long}
    Submit Local Contact Form
    Server Should Reject Field    first_name    Le prénom ne doit pas dépasser 50 caractères.
    Server Should Reject Field    message       ${MSG_LOC_MESSAGE_LEN}
    Stored Message Count Should Be    ${before}
