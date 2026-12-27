*** Settings ***
Documentation     Keywords métier du formulaire local de démonstration (app/server.py).
...               Ce formulaire est l'environnement contrôlé utilisé pour les tests de
...               sécurité, les règles de validation étendues (URL, sujet, longueur)
...               et la validation côté serveur.
Resource          keywords.robot
Library           LocalServerLibrary.py    ${LOCAL_PORT}

*** Keywords ***
Start Local Environment
    Start Local Form Server
    Open Test Browser

Stop Local Environment
    Close Test Browser
    Stop Local Form Server

Open Local Contact Form
    [Arguments]    ${url}=${LOCAL_URL}
    Go To    ${url}
    Wait Until Element Is Visible    ${LOC_SUBMIT}
    Title Should Be    ${LOC_TITLE}

Open Local Contact Form Without Client Validation
    [Documentation]    JavaScript de validation désactivé : seul le serveur valide.
    Open Local Contact Form    ${LOCAL_URL_NO_JS}

Fill Local Contact Form
    [Arguments]    ${first_name}=${EMPTY}    ${last_name}=${EMPTY}    ${email}=${EMPTY}
    ...            ${website}=${EMPTY}    ${subject}=${EMPTY}    ${message}=${EMPTY}
    Input Text    ${LOC_FIRST_NAME}    ${first_name}
    Input Text    ${LOC_LAST_NAME}     ${last_name}
    Input Text    ${LOC_EMAIL}         ${email}
    Input Text    ${LOC_WEBSITE}       ${website}
    Select From List By Value    ${LOC_SUBJECT}    ${subject}
    Input Text    ${LOC_MESSAGE}       ${message}

Fill Local Form With Valid Data
    Fill Local Contact Form    ${VALID_FIRST_NAME}    ${VALID_LAST_NAME}    ${VALID_EMAIL}
    ...    ${VALID_WEBSITE}    ${VALID_SUBJECT}    ${VALID_MESSAGE}

Submit Local Contact Form
    Click Element    ${LOC_SUBMIT}

Local Form Should Display All Fields
    FOR    ${locator}    IN    ${LOC_FIRST_NAME}    ${LOC_LAST_NAME}    ${LOC_EMAIL}
    ...    ${LOC_WEBSITE}    ${LOC_SUBJECT}    ${LOC_MESSAGE}    ${LOC_SUBMIT}    ${LOC_RESET}
        Element Should Be Visible    ${locator}
    END

Field Error Should Be
    [Arguments]    ${field}    ${expected_message}
    Wait Until Element Is Visible    id:error_${field}
    Element Text Should Be    id:error_${field}    ${expected_message}

Field Should Have No Error
    [Arguments]    ${field}
    Element Text Should Be    id:error_${field}    ${EMPTY}

Submission Should Be Blocked By Client
    [Documentation]    L'envoi est bloqué : on reste sur le formulaire et le résumé
    ...                d'erreurs est affiché.
    Wait Until Element Is Visible    ${LOC_SUMMARY}
    Element Should Contain    ${LOC_SUMMARY}    erreur(s) à corriger
    Page Should Not Contain Element    ${LOC_SUCCESS_TITLE}
    Element Should Be Visible    ${LOC_SUBMIT}

Local Submission Should Succeed
    Wait Until Element Is Visible    ${LOC_SUCCESS_TITLE}
    Element Text Should Be    ${LOC_SUCCESS_TITLE}    ${MSG_LOC_SUCCESS}

Server Should Reject Field
    [Arguments]    ${field}    ${expected_message}
    Wait Until Element Is Visible    ${LOC_SERVER_ERRORS}
    Element Text Should Be    css:#server_errors li[data-field="${field}"]    ${expected_message}
    Page Should Not Contain Element    ${LOC_SUCCESS_TITLE}

Recap Should Show Literal Text
    [Documentation]    Le texte saisi doit apparaître tel quel (échappé), sans être
    ...                interprété comme du HTML.
    [Arguments]    ${field}    ${expected_text}
    ${shown}=    Get Text    id:recap_${field}
    Should Be Equal    ${shown}    ${expected_text}
    ${children}=    Get Element Count    css:#recap_${field} *
    Should Be Equal As Integers    ${children}    0
    ...    msg=Des balises HTML ont été interprétées dans le récapitulatif (${field})

No JavaScript Alert Should Be Present
    Alert Should Not Be Present    timeout=1s

Last Stored Message Field Should Be
    [Arguments]    ${field}    ${expected}
    ${row}=    Get Last Stored Message
    Should Be Equal    ${row}[${field}]    ${expected}

Stored Message Count Should Be
    [Arguments]    ${expected}
    ${count}=    Get Stored Message Count
    Should Be Equal As Integers    ${count}    ${expected}

Set Field Value With JavaScript
    [Documentation]    Contourne l'attribut maxlength (simulation d'un client malveillant).
    [Arguments]    ${field_id}    ${value}
    Execute Javascript
    ...    const el = document.getElementById(arguments[0]);
    ...    el.removeAttribute('maxlength'); el.value = arguments[1];
    ...    ARGUMENTS    ${field_id}    ${value}
