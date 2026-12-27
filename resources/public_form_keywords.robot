*** Settings ***
Documentation     Keywords métier du formulaire public WebDriverUniversity « Contact Us ».
...               Comportement observé (code JavaScript de la page) : la validation est
...               faite côté client ; en cas d'erreur le contenu de la page est remplacé
...               par « Error: all fields are required » et/ou « Error: Invalid email
...               address » ; en cas de succès par « Thank You for your Message! ».
Resource          keywords.robot

*** Keywords ***
Open Public Contact Form
    Go To    ${PUBLIC_URL}
    Wait Until Element Is Visible    ${PUB_SUBMIT}
    Wait Until Element Is Enabled    ${PUB_FIRST_NAME}

Fill Public Contact Form
    [Documentation]    Remplit les champs ; une valeur vide laisse le champ vide.
    [Arguments]    ${first_name}=${EMPTY}    ${last_name}=${EMPTY}    ${email}=${EMPTY}    ${message}=${EMPTY}
    Input Text    ${PUB_FIRST_NAME}    ${first_name}
    Input Text    ${PUB_LAST_NAME}     ${last_name}
    Input Text    ${PUB_EMAIL}         ${email}
    Input Text    ${PUB_MESSAGE}       ${message}

Fill Public Form With Valid Data
    Fill Public Contact Form    ${VALID_FIRST_NAME}    ${VALID_LAST_NAME}    ${VALID_EMAIL}    ${VALID_MESSAGE}

Submit Public Contact Form
    Click Element    ${PUB_SUBMIT}
    # Attente explicite : le formulaire disparaît quand la page de réponse est affichée
    Wait Until Page Does Not Contain Element    ${PUB_SUBMIT}

Public Form Should Display All Fields
    Element Should Be Visible    ${PUB_FIRST_NAME}
    Element Should Be Visible    ${PUB_LAST_NAME}
    Element Should Be Visible    ${PUB_EMAIL}
    Element Should Be Visible    ${PUB_MESSAGE}
    Element Should Be Visible    ${PUB_SUBMIT}
    Element Should Be Visible    ${PUB_RESET}
    Element Attribute Value Should Be    ${PUB_FIRST_NAME}    placeholder    First Name
    Element Attribute Value Should Be    ${PUB_LAST_NAME}     placeholder    Last Name
    Element Attribute Value Should Be    ${PUB_EMAIL}         placeholder    Email Address
    Element Attribute Value Should Be    ${PUB_MESSAGE}       placeholder    Comments

Public Page Should Show Error
    [Arguments]    ${error_message}
    Wait Until Page Contains    ${error_message}

Public Page Should Not Show Error
    [Arguments]    ${error_message}
    Page Should Not Contain    ${error_message}

Public Submission Should Succeed
    Wait Until Element Is Visible    ${PUB_SUCCESS_TITLE}
    Element Text Should Be    ${PUB_SUCCESS_TITLE}    ${MSG_PUB_SUCCESS}
    Page Should Not Contain Element    css:.err-nav

Public Submission Should Be Rejected
    Page Should Not Contain Element    ${PUB_SUCCESS_TITLE}
    Page Should Contain Element    css:.err-nav

Public Field Value Should Be
    [Arguments]    ${locator}    ${expected}
    Field Value Should Be    ${locator}    ${expected}

Public Form Should Be Empty
    Public Field Value Should Be    ${PUB_FIRST_NAME}    ${EMPTY}
    Public Field Value Should Be    ${PUB_LAST_NAME}     ${EMPTY}
    Public Field Value Should Be    ${PUB_EMAIL}         ${EMPTY}
    Public Field Value Should Be    ${PUB_MESSAGE}       ${EMPTY}

Email Should Be Rejected By Public Form
    [Documentation]    Keyword-template : tous les autres champs sont valides, seul
    ...                l'email varie. Attendu : message « Invalid email address ».
    [Arguments]    ${email}
    Open Public Contact Form
    Fill Public Contact Form    ${VALID_FIRST_NAME}    ${VALID_LAST_NAME}    ${email}    ${VALID_MESSAGE}
    Submit Public Contact Form
    Public Page Should Show Error    ${MSG_PUB_BAD_EMAIL}
    Public Page Should Not Show Error    ${MSG_PUB_REQUIRED}
    Public Submission Should Be Rejected
