*** Settings ***
Documentation     Ouverture de la page et présence des champs (TC01, TC02).
Resource          ../../resources/public_form_keywords.robot
Suite Setup       Open Test Browser
Suite Teardown    Close Test Browser
Test Setup        Open Public Contact Form
Test Teardown     Capture Screenshot If Test Failed
Test Tags         formulaire-public    fonctionnel

*** Test Cases ***
TC01 Ouverture De La Page Du Formulaire
    [Documentation]    La page s'ouvre, le titre et l'URL sont corrects.
    [Tags]    smoke
    Title Should Be       ${PUBLIC_TITLE}
    Location Should Be    ${PUBLIC_URL}
    Element Should Be Visible    id:contact_form
    Capture Evidence    TC01_page_formulaire_public

TC02 Presence De Tous Les Champs
    [Documentation]    First Name, Last Name, Email, Comments, RESET et SUBMIT sont visibles
    ...                et identifiables (placeholders).
    [Tags]    smoke
    Public Form Should Display All Fields
    Element Attribute Value Should Be    ${PUB_SUBMIT}    value    SUBMIT
    Element Attribute Value Should Be    ${PUB_RESET}     value    RESET
