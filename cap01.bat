@echo off
mode con: cols=120 lines=40
title Evidencia 01 - Suíte de pruebas BiblioTech
cd /d C:\Users\Carolina\Desktop\Kathi_Caro\parcial_II_ciclo_vida_software\bibliotech\auy1102-ep2-bibliotech
cls
echo === SUITE DE PRUEBAS: 30 pruebas en verde ===
echo.
.venv\Scripts\python.exe -m pytest -q
echo.
echo === PUERTA 2: Flake8 ===
.venv\Scripts\python.exe -m flake8 --count
echo === PUERTA 3: Bandit ===
.venv\Scripts\python.exe -m bandit -r bibliotech 2>&1 | findstr /C:"No issues" /C:"Total issues"
echo === PUERTA 4: pip-audit ===
.venv\Scripts\python.exe -m pip_audit -r requirements.txt --no-deps --disable-pip
pause
