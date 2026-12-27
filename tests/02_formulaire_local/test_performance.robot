*** Settings ***
Documentation     Mesures de temps côté navigateur (Navigation Timing API et chronométrage Selenium). Ces mesures sont indicatives : elles ne constituent pas un benchmark de performance serveur (pas de charge, pas de concurrence, réseau variable).
Resource          ../../resources/local_form_keywords.robot
Suite Setup       Start Local Environment
Suite Teardown    Stop Local Environment
Test Setup        Open Local Contact Form
Test Teardown     Capture Screenshot If Test Failed
Test Tags         formulaire-local    performance

*** Test Cases ***
PERF01 Temps De Chargement Du Formulaire Local
    ${t}=    Get Navigation Timings
    Record Performance Measure    local_ttfb    ${t}[ttfb]    ${MAX_LOCAL_LOAD_MS}
    Record Performance Measure    local_load    ${t}[load]    ${MAX_LOCAL_LOAD_MS}
    Should Be True    ${t}[load] < ${MAX_LOCAL_LOAD_MS}

PERF02 Temps De Chargement Du Formulaire Public
    [Documentation]    Lecture des temps de navigation du site public (aucune charge envoyée).
    [Setup]    Go To    ${PUBLIC_URL}
    Wait Until Element Is Visible    ${PUB_SUBMIT}
    Wait For Condition    return document.readyState === 'complete'
    ${t}=    Get Navigation Timings
    Record Performance Measure    public_ttfb    ${t}[ttfb]    ${MAX_PUBLIC_LOAD_MS}
    Record Performance Measure    public_dom_content_loaded    ${t}[dom_content_loaded]    ${MAX_PUBLIC_LOAD_MS}
    Record Performance Measure    public_load    ${t}[load]    ${MAX_PUBLIC_LOAD_MS}
    Should Be True    ${t}[load] < ${MAX_PUBLIC_LOAD_MS}

PERF03 Temps De Reponse A La Soumission Locale
    [Documentation]    Du clic sur « Envoyer » à l'affichage de la confirmation.
    Fill Local Form With Valid Data
    ${start}=    Start Chronometer
    Submit Local Contact Form
    Local Submission Should Succeed
    ${elapsed}=    Get Elapsed Milliseconds Since    ${start}
    Record Performance Measure    local_submit_response    ${elapsed}    ${MAX_SUBMIT_MS}
    Should Be True    ${elapsed} < ${MAX_SUBMIT_MS}

PERF04 Temps De Reponse De La Validation Client
    [Documentation]    Du clic sur « Envoyer » (formulaire vide) à l'affichage des erreurs.
    ${start}=    Start Chronometer
    Submit Local Contact Form
    Submission Should Be Blocked By Client
    ${elapsed}=    Get Elapsed Milliseconds Since    ${start}
    Record Performance Measure    local_client_validation    ${elapsed}    ${MAX_SUBMIT_MS}
    Should Be True    ${elapsed} < ${MAX_SUBMIT_MS}
