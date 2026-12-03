@echo off
mode con: cols=118 lines=34
title Evidencia 01b - Un test en rojo y luego en verde
cd /d C:\Users\Carolina\Desktop\Kathi_Caro\parcial_II_ciclo_vida_software\bibliotech\auy1102-ep2-bibliotech
cls
echo ============ 1. ESTADO ACTUAL: LAS 30 PRUEBAS EN VERDE ============
.venv\Scripts\python.exe -m pytest -q 2>&1 | findstr /C:"passed" /C:"failed"
echo.
echo ============ 2. SE CAMBIA LA REGLA DE NEGOCIO A PROPOSITO ============
copy /y bibliotech\prestamos.py "%TEMP%\prestamos_backup.py" > nul
powershell -Command "(Get-Content bibliotech\prestamos.py) -replace 'DIAS_GRACIA_DOCENTE = 2','DIAS_GRACIA_DOCENTE = 3' | Set-Content bibliotech\prestamos.py"
echo   Antes: DIAS_GRACIA_DOCENTE = 2   Ahora: 3  (los docentes tendrian 3 dias de gracia)
echo.
.venv\Scripts\python.exe -m pytest -q 2>&1 | findstr /C:"passed" /C:"failed" /C:"FAILED" /C:"assert"
echo.
echo ============ 3. SE RESTAURA EL CODIGO Y VUELVE A VERDE ============
copy /y "%TEMP%\prestamos_backup.py" bibliotech\prestamos.py > nul
.venv\Scripts\python.exe -m pytest -q 2>&1 | findstr /C:"passed" /C:"failed"
echo.
echo   Conclusion: la prueba freno el cambio antes de llegar a produccion.
pause
