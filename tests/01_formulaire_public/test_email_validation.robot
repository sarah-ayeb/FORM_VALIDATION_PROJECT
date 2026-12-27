*** Settings ***
Documentation     Validation du format de l'adresse email (TC06 à TC09).
Resource          ../../resources/public_form_keywords.robot
Suite Setup       Open Test Browser
Suite Teardown    Close Test Browser
Test Setup        Open Public Contact Form
Test Teardown     Capture Screenshot If Test Failed
Test Tags         formulaire-public    format-email

*** Test Cases ***
TC06 Adresse Email Valide
    [Documentation]    Email au bon format avec les autres champs valides : envoi accepté.
    Fill Public Contact Form    ${VALID_FIRST_NAME}    ${VALID_LAST_NAME}    ${VALID_EMAIL}    ${VALID_MESSAGE}
    Submit Public Contact Form
    Public Page Should Not Show Error    ${MSG_PUB_BAD_EMAIL}
    Public Submission Should Succeed

TC07 Adresse Email Invalide
    [Documentation]    Email contenant deux @ : refusé.
    [Tags]    demo
    Email Should Be Rejected By Public Form    sarah@@example.com
    Capture Evidence    TC07_email_invalide

TC07B Variantes D Emails Invalides
    [Documentation]    Test piloté par les données (template) : plusieurs formats invalides.
    [Template]    Email Should Be Rejected By Public Form
    sarah ayeb@example.com
    @example.com
    sarah@
    sarah@example
    sarah@.com

TC08 Email Sans Arobase
    [Documentation]    « sarah.ayebexample.com » ne contient pas d'@ : refusé.
    Email Should Be Rejected By Public Form    sarah.ayebexample.com

TC09 Email Sans Domaine Valide
    [Documentation]    « sarah@example » n'a pas d'extension de domaine : refusé.
    Email Should Be Rejected By Public Form    sarah@example

TC09B Email Avec Double Point Dans Le Domaine
    [Documentation]    « sarah@example..com » est invalide (RFC 5321 : pas de label de domaine
    ...                vide). Ce test vérifie si le formulaire le refuse.
    [Tags]    anomalie-potentielle    demo
    Email Should Be Rejected By Public Form    sarah@example..com
