@echo off
echo ========================================
echo   Demarrage du serveur AgriWeather
echo ========================================
echo.

cd backend

echo Installation des dependances (si necessaire)...
call npm install

echo.
echo Demarrage du serveur sur le port 3000...
echo.
echo ========================================
echo   Serveur pret !
echo   API: http://localhost:3000/api
echo   Appuyez sur Ctrl+C pour arreter
echo ========================================
echo.

node server.js

pause