*** Settings ***
Documentation     Exactitude des données et soumission réussie (TC11, TC12, TC13).
Resource          ../../resources/public_form_keywords.robot
Suite Setup       Open Test Browser
Suite Teardown    Close Test Browser
Test Setup        Open Public Contact Form
Test Teardown     Capture Screenshot If Test Failed
Test Tags         formulaire-public    soumission

*** Test Cases ***
TC11 Donnees Valides Dans Tous Les Champs
    [Documentation]    Les valeurs saisies sont conservées à l'identique dans chaque champ.
    Fill Public Form With Valid Data
    Public Field Value Should Be    ${PUB_FIRST_NAME}    ${VALID_FIRST_NAME}
    Public Field Value Should Be    ${PUB_LAST_NAME}     ${VALID_LAST_NAME}
    Public Field Value Should Be    ${PUB_EMAIL}         ${VALID_EMAIL}
    Public Field Value Should Be    ${PUB_MESSAGE}       ${VALID_MESSAGE}
    Capture Evidence    TC11_donnees_valides_saisies

TC12 Soumission Reussie
    [Documentation]    Données valides puis SUBMIT : message de remerciement affiché.
    [Tags]    smoke    demo
    Fill Public Form With Valid Data
    Submit Public Contact Form
    Public Submission Should Succeed
    Capture Evidence    TC12_soumission_reussie

TC13 Caracteres Speciaux
    [Documentation]    Accents, apostrophes, symboles et Unicode doivent être acceptés.
    Fill Public Contact Form    ${SPECIAL_FIRST_NAME}    ${SPECIAL_LAST_NAME}    ${VALID_EMAIL}    ${SPECIAL_MESSAGE}
    Public Field Value Should Be    ${PUB_FIRST_NAME}    ${SPECIAL_FIRST_NAME}
    Public Field Value Should Be    ${PUB_MESSAGE}       ${SPECIAL_MESSAGE}
    Submit Public Contact Form
    Public Submission Should Succeed
