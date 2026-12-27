@echo off
REM Lance toute la campagne de tests et génère results\log.html et results\report.html
REM Usage : run_tests.bat            (Chrome visible)
REM         run_tests.bat headless   (Chrome sans fenêtre)
chcp 65001 >nul
set PYTHONIOENCODING=utf-8
cd /d "%~dp0"
if exist results\performance_measures.csv del results\performance_measures.csv
set HEADLESS=False
if /I "%1"=="headless" set HEADLESS=True
python -m robot --outputdir results --variable HEADLESS:%HEADLESS% --name "Validation Formulaire" tests
start "" results\report.html
