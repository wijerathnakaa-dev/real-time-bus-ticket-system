@echo off
REM One-time setup: adds the Android project files and downloads packages.
cd /d "%~dp0"
call flutter create --org lk.citybusgo --project-name citybus_go --platforms=android .
call flutter pub get
echo.
echo Done. Open this folder in Android Studio, pick an emulator or phone, and press Run.
pause
