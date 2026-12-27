*** Settings ***
Documentation     Keywords communs : navigateur, captures d'écran, mesures de temps.
Library           SeleniumLibrary    timeout=10s    run_on_failure=Nothing
Library           OperatingSystem
Library           String
Library           Collections
Resource          variables.robot

*** Variables ***
${SCREENSHOT_DIR}       ${CURDIR}${/}..${/}screenshots
${PERF_FILE}            ${CURDIR}${/}..${/}results${/}performance_measures.csv

*** Keywords ***
Open Test Browser
    [Documentation]    Ouvre Chrome (visible ou headless selon ${HEADLESS}) sur une page vide,
    ...                fixe la taille de fenêtre, le timeout implicite des attentes et
    ...                le dossier des captures d'écran.
    ${browser}=    Set Variable If    ${HEADLESS}    headlesschrome    ${BROWSER}
    Open Browser    about:blank    ${browser}
    ...    options=add_argument("--disable-search-engine-choice-screen");add_argument("--no-first-run");add_argument("--lang=fr-FR")
    Set Window Position    0    0
    Set Window Size    ${WINDOW_WIDTH}    ${WINDOW_HEIGHT}
    Set Selenium Timeout    ${TIMEOUT}
    Set Selenium Speed    ${SELENIUM_SPEED}
    Create Directory    ${SCREENSHOT_DIR}
    Set Screenshot Directory    ${SCREENSHOT_DIR}

Close Test Browser
    Close All Browsers

Capture Screenshot If Test Failed
    [Documentation]    Teardown de test : capture d'écran automatique en cas d'échec.
    Run Keyword If Test Failed    Capture Failure Screenshot

Capture Failure Screenshot
    ${name}=    Safe File Name    ECHEC_${TEST NAME}
    Capture Page Screenshot    ${name}.png

Capture Evidence
    [Documentation]    Capture d'écran « preuve » utilisée dans le rapport.
    [Arguments]    ${label}
    ${name}=    Safe File Name    ${label}
    Capture Page Screenshot    ${name}.png

Field Value Should Be
    [Documentation]    Fonctionne pour <input> et <textarea> (propriété value).
    [Arguments]    ${locator}    ${expected}
    ${value}=    Get Value    ${locator}
    Should Be Equal    ${value}    ${expected}    msg=Valeur inattendue dans ${locator}

Safe File Name
    [Arguments]    ${text}
    ${clean}=    Replace String Using Regexp    ${text}    [^A-Za-z0-9_-]+    _
    RETURN    ${clean}

Get Elapsed Milliseconds Since
    [Arguments]    ${start}
    ${elapsed}=    Evaluate    round((time.perf_counter() - ${start}) * 1000, 1)    modules=time
    RETURN    ${elapsed}

Start Chronometer
    ${start}=    Evaluate    time.perf_counter()    modules=time
    RETURN    ${start}

Get Navigation Timings
    [Documentation]    Lit l'API Navigation Timing du navigateur (millisecondes depuis le
    ...                début de la navigation). Mesure côté client, pas un benchmark serveur.
    ${timings}=    Execute Javascript
    ...    const n = performance.getEntriesByType('navigation')[0];
    ...    return {ttfb: Math.round(n.responseStart - n.startTime),
    ...            dom_content_loaded: Math.round(n.domContentLoadedEventEnd - n.startTime),
    ...            load: Math.round(n.loadEventEnd - n.startTime)};
    RETURN    ${timings}

Record Performance Measure
    [Arguments]    ${measure}    ${value_ms}    ${threshold_ms}
    ${exists}=    Run Keyword And Return Status    File Should Exist    ${PERF_FILE}
    IF    not ${exists}
        Create File    ${PERF_FILE}    test;mesure;valeur_ms;seuil_ms\n
    END
    Append To File    ${PERF_FILE}    ${TEST NAME};${measure};${value_ms};${threshold_ms}\n
    Log    ${measure} = ${value_ms} ms (seuil ${threshold_ms} ms)    console=True
