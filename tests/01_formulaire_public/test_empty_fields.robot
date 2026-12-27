*** Settings ***
Documentation     Complétude des champs obligatoires (TC03, TC04, TC05, TC10, TC14).
Resource          ../../resources/public_form_keywords.robot
Suite Setup       Open Test Browser
Suite Teardown    Close Test Browser
Test Setup        Open Public Contact Form
Test Teardown     Capture Screenshot If Test Failed
Test Tags         formulaire-public    completude

*** Test Cases ***
TC03 Soumission Du Formulaire Vide
    [Documentation]    Aucun champ rempli : les deux messages d'erreur sont attendus.
    [Tags]    demo
    Submit Public Contact Form
    Public Page Should Show Error    ${MSG_PUB_REQUIRED}
    Public Page Should Show Error    ${MSG_PUB_BAD_EMAIL}
    Public Submission Should Be Rejected
    Capture Evidence    TC03_formulaire_vide_erreurs

TC04 Remplir Uniquement Le Prenom
    [Documentation]    Seul First Name est rempli : champs obligatoires manquants + email invalide.
    Fill Public Contact Form    first_name=${VALID_FIRST_NAME}
    Submit Public Contact Form
    Public Page Should Show Error    ${MSG_PUB_REQUIRED}
    Public Page Should Show Error    ${MSG_PUB_BAD_EMAIL}
    Public Submission Should Be Rejected

TC05 Remplir Uniquement L Email
    [Documentation]    Seul un email valide est saisi : seul « all fields are required » est attendu.
    Fill Public Contact Form    email=${VALID_EMAIL}
    Submit Public Contact Form
    Public Page Should Show Error    ${MSG_PUB_REQUIRED}
    Public Page Should Not Show Error    ${MSG_PUB_BAD_EMAIL}
    Public Submission Should Be Rejected

TC10 Message Vide
    [Documentation]    Tous les champs valides sauf Comments vide.
    Fill Public Contact Form    ${VALID_FIRST_NAME}    ${VALID_LAST_NAME}    ${VALID_EMAIL}    ${EMPTY}
    Submit Public Contact Form
    Public Page Should Show Error    ${MSG_PUB_REQUIRED}
    Public Page Should Not Show Error    ${MSG_PUB_BAD_EMAIL}
    Public Submission Should Be Rejected

TC14 Champs Remplis Uniquement D Espaces
    [Documentation]    Des espaces seuls ne doivent pas être acceptés comme valeur.
    Fill Public Contact Form    ${SPACES}    ${SPACES}    ${VALID_EMAIL}    ${SPACES}
    Submit Public Contact Form
    Public Page Should Show Error    ${MSG_PUB_REQUIRED}
    Public Submission Should Be Rejected
