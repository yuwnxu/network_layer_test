@echo off
cd /d "%~dp0"
curl.exe -fL "https://cdn.jsdelivr.net/npm/swagger-ui-dist@5.17.14/swagger-ui.css" -o swagger-ui.css
if errorlevel 1 exit /b 1
curl.exe -fL "https://cdn.jsdelivr.net/npm/swagger-ui-dist@5.17.14/swagger-ui-bundle.js" -o swagger-ui-bundle.js
if errorlevel 1 exit /b 1
echo Swagger UI downloaded. Restart the server.
