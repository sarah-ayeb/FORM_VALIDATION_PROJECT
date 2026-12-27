*** Settings ***
Documentation     Réinitialisation du formulaire (TC15).
Resource          ../../resources/public_form_keywords.robot
Suite Setup       Open Test Browser
Suite Teardown    Close Test Browser
Test Setup        Open Public Contact Form
Test Teardown     Capture Screenshot If Test Failed
Test Tags         formulaire-public    reinitialisation

*** Test Cases ***
TC15 Reinitialisation Du Formulaire
    [Documentation]    Tous les champs remplis puis RESET : tous les champs sont vidés et
    ...                le formulaire reste affiché (pas de soumission).
    [Tags]    demo
    Fill Public Form With Valid Data
    Public Field Value Should Be    ${PUB_EMAIL}    ${VALID_EMAIL}
    Click Element    ${PUB_RESET}
    Public Form Should Be Empty
    Element Should Be Visible    ${PUB_SUBMIT}
    Page Should Not Contain Element    css:.err-nav
    Capture Evidence    TC15_apres_reinitialisation

TC15B Formulaire Reutilisable Apres Reinitialisation
    [Documentation]    Après RESET, une nouvelle saisie valide est soumise avec succès.
    Fill Public Contact Form    Ancien    Contenu    ancien@example.com    Message à effacer
    Click Element    ${PUB_RESET}
    Public Form Should Be Empty
    Fill Public Form With Valid Data
    Submit Public Contact Form
    Public Submission Should Succeed
