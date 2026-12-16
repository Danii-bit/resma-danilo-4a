@echo off
REM Serves the built Q-Tales web app at http://localhost:8080 and opens it.
REM
REM Why this file exists: opening build\web\index.html by double-clicking does
REM NOT work. Browsers block a web app from reading its own files over file://
REM (CORS policy), so the page stays on the cream "Q-Tales..." screen forever.
REM A Flutter web build must always be served over HTTP - even locally.
cd /d "%~dp0"

if not exist "build\web\index.html" (
  echo.
  echo build\web was not found. Build it first with:
  echo     flutter build web
  echo.
  pause
  exit /b 1
)

echo.
echo Q-Tales is being served at http://localhost:8080
echo Keep this window open while you use the app. Press Ctrl+C to stop.
echo.
start "" http://localhost:8080
python -m http.server 8080 --directory build\web
