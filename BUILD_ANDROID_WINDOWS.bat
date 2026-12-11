@echo off
setlocal
cd /d "%~dp0"
where node >nul 2>nul || (echo Node.js is required. Install Node.js 20 or newer. & pause & exit /b 1)
where npm >nul 2>nul || (echo npm is required. & pause & exit /b 1)
call npm install || (echo npm install failed. Check your internet connection. & pause & exit /b 1)
if not exist "android\settings.gradle" if not exist "android\settings.gradle.kts" (
  call npx cap add android || (echo Capacitor Android project creation failed. & pause & exit /b 1)
)
call npx cap sync android || (echo Capacitor sync failed. & pause & exit /b 1)
cd android
call gradlew.bat assembleDebug || (echo APK build failed. Check Android Studio and SDK installation. & pause & exit /b 1)
echo.
echo APK created at: android\app\build\outputs\apk\debug\app-debug.apk
pause
