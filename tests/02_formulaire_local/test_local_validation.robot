*** Settings ***
Documentation     Règles de validation étendues sur le formulaire local : messages d'erreur par champ, sujet, URL, longueur, cohérence client/serveur.
Resource          ../../resources/local_form_keywords.robot
Suite Setup       Start Local Environment
Suite Teardown    Stop Local Environment
Test Setup        Open Local Contact Form
Test Teardown     Capture Screenshot If Test Failed
Test Tags         formulaire-local    validation-etendue

*** Test Cases ***
LOC01 Ouverture Et Presence Des Champs Du Formulaire Local
    [Tags]    smoke
    Local Form Should Display All Fields
    Element Should Not Be Visible    ${LOC_SUMMARY}
    Capture Evidence    LOC01_formulaire_local

LOC02 Formulaire Vide Affiche Un Message Clair Par Champ
    [Documentation]    Chaque champ obligatoire affiche son propre message en français ;
    ...                le site web (facultatif) n'affiche pas d'erreur.
    [Tags]    demo
    Submit Local Contact Form
    Submission Should Be Blocked By Client
    Element Text Should Be    ${LOC_SUMMARY}    5 erreur(s) à corriger avant l'envoi.
    Field Error Should Be    first_name    ${MSG_LOC_FIRST_REQ}
    Field Error Should Be    last_name     ${MSG_LOC_LAST_REQ}
    Field Error Should Be    email         ${MSG_LOC_EMAIL_REQ}
    Field Error Should Be    subject       ${MSG_LOC_SUBJECT_REQ}
    Field Error Should Be    message       ${MSG_LOC_MESSAGE_REQ}
    Field Should Have No Error    website
    Capture Evidence    LOC02_messages_erreur_par_champ

LOC03 Sujet Non Selectionne
    Fill Local Contact Form    ${VALID_FIRST_NAME}    ${VALID_LAST_NAME}    ${VALID_EMAIL}
    ...    ${EMPTY}    ${EMPTY}    ${VALID_MESSAGE}
    Submit Local Contact Form
    Submission Should Be Blocked By Client
    Field Error Should Be    subject    ${MSG_LOC_SUBJECT_REQ}

LOC04 URL Valide Acceptee
    Fill Local Form With Valid Data
    Submit Local Contact Form
    Local Submission Should Succeed
    Element Text Should Be    id:recap_website    ${VALID_WEBSITE}

LOC05 URL Invalides Refusees
    [Documentation]    Test piloté par les données : formats d'URL refusés.
    [Template]    Website Should Be Rejected
    www.example.com
    htp://example.com
    https://
    javascript:alert(1)
    http://exemple com

LOC06 Message Trop Court
    Fill Local Contact Form    ${VALID_FIRST_NAME}    ${VALID_LAST_NAME}    ${VALID_EMAIL}
    ...    ${EMPTY}    ${VALID_SUBJECT}    Court
    Submit Local Contact Form
    Submission Should Be Blocked By Client
    Field Error Should Be    message    ${MSG_LOC_MESSAGE_LEN}

LOC07 Champs Remplis D Espaces Refuses
    Fill Local Contact Form    ${SPACES}    ${SPACES}    ${SPACES}    ${EMPTY}    ${VALID_SUBJECT}    ${SPACES}
    Submit Local Contact Form
    Submission Should Be Blocked By Client
    Field Error Should Be    first_name    ${MSG_LOC_FIRST_REQ}
    Field Error Should Be    email         ${MSG_LOC_EMAIL_REQ}
    Field Error Should Be    message       ${MSG_LOC_MESSAGE_REQ}

LOC08 Correction D Une Erreur Fait Disparaitre Le Message
    [Documentation]    Cohérence : après correction de l'email, l'erreur disparaît et l'envoi passe.
    Fill Local Contact Form    ${VALID_FIRST_NAME}    ${VALID_LAST_NAME}    sarah@example
    ...    ${EMPTY}    ${VALID_SUBJECT}    ${VALID_MESSAGE}
    Submit Local Contact Form
    Field Error Should Be    email    ${MSG_LOC_EMAIL_BAD}
    Input Text    ${LOC_EMAIL}    ${VALID_EMAIL}
    Submit Local Contact Form
    Local Submission Should Succeed

LOC09 Validation Cote Serveur Sans JavaScript
    [Documentation]    Validation client désactivée : le serveur doit refuser seul les
    ...                données invalides (défense en profondeur).
    [Setup]    Open Local Contact Form Without Client Validation
    ${before}=    Get Stored Message Count
    Fill Local Contact Form    ${EMPTY}    ${VALID_LAST_NAME}    sarah@example..com
    ...    ${EMPTY}    ${VALID_SUBJECT}    ${VALID_MESSAGE}
    Submit Local Contact Form
    Server Should Reject Field    first_name    ${MSG_LOC_FIRST_REQ}
    Server Should Reject Field    email         ${MSG_LOC_EMAIL_BAD}
    Stored Message Count Should Be    ${before}
    Capture Evidence    LOC09_validation_serveur

LOC10 Soumission Valide Enregistree Avec Exactitude
    [Documentation]    Données valides : confirmation + enregistrement exact en base.
    [Tags]    smoke
    ${before}=    Get Stored Message Count
    Fill Local Form With Valid Data
    Submit Local Contact Form
    Local Submission Should Succeed
    Stored Message Count Should Be    ${before + 1}
    Last Stored Message Field Should Be    first_name    ${VALID_FIRST_NAME}
    Last Stored Message Field Should Be    email         ${VALID_EMAIL}
    Last Stored Message Field Should Be    message       ${VALID_MESSAGE}
    Capture Evidence    LOC10_confirmation_locale

LOC11 Reinitialisation Efface Champs Et Messages D Erreur
    Fill Local Contact Form    ${VALID_FIRST_NAME}    ${EMPTY}    invalide
    ...    ${EMPTY}    ${VALID_SUBJECT}    ${EMPTY}
    Submit Local Contact Form
    Submission Should Be Blocked By Client
    Click Element    ${LOC_RESET}
    FOR    ${field}    IN    first_name    last_name    email    website    message
        Field Value Should Be    id:${field}    ${EMPTY}
        Field Should Have No Error    ${field}
    END
    List Selection Should Be    ${LOC_SUBJECT}    ${EMPTY}
    Element Should Not Be Visible    ${LOC_SUMMARY}

*** Keywords ***
Website Should Be Rejected
    [Arguments]    ${url}
    Open Local Contact Form
    Fill Local Contact Form    ${VALID_FIRST_NAME}    ${VALID_LAST_NAME}    ${VALID_EMAIL}
    ...    ${url}    ${VALID_SUBJECT}    ${VALID_MESSAGE}
    Submit Local Contact Form
    Submission Should Be Blocked By Client
    Field Error Should Be    website    ${MSG_LOC_URL_BAD}
