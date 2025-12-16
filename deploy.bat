@echo off
REM Script de deployment para Win2Win Ecuador (Windows)
REM Uso: deploy.bat [all|functions|hosting|rules]

echo ========================================
echo Win2Win Ecuador - Deployment Script
echo ========================================
echo.

SET DEPLOY_TYPE=%1
IF "%DEPLOY_TYPE%"=="" SET DEPLOY_TYPE=all

IF "%DEPLOY_TYPE%"=="functions" GOTO deploy_functions
IF "%DEPLOY_TYPE%"=="hosting" GOTO deploy_hosting
IF "%DEPLOY_TYPE%"=="rules" GOTO deploy_rules
IF "%DEPLOY_TYPE%"=="all" GOTO deploy_all

echo Usage: %0 [all^|functions^|hosting^|rules]
EXIT /B 1

:deploy_functions
echo [Building Cloud Functions...]
cd functions
call npm install
call npm run build
cd ..

echo [Deploying Cloud Functions...]
call firebase deploy --only functions
echo [Cloud Functions deployed!]
IF "%DEPLOY_TYPE%"=="functions" GOTO end
GOTO :EOF

:deploy_hosting
echo [Building Admin Panel...]
cd admin_panel
call npm install
call npm run build
cd ..

echo [Deploying Hosting...]
call firebase deploy --only hosting
echo [Admin Panel deployed!]
IF "%DEPLOY_TYPE%"=="hosting" GOTO end
GOTO :EOF

:deploy_rules
echo [Deploying Security Rules...]
call firebase deploy --only firestore:rules,storage:rules
echo [Deploying Firestore Indexes...]
call firebase deploy --only firestore:indexes
echo [Security Rules deployed!]
IF "%DEPLOY_TYPE%"=="rules" GOTO end
GOTO :EOF

:deploy_all
echo [Deploying everything...]
CALL :deploy_rules
CALL :deploy_functions
CALL :deploy_hosting
echo.
echo ========================================
echo All components deployed successfully!
echo ========================================
GOTO end

:end
echo.
echo ========================================
echo Deployment completed!
echo Admin Panel: https://win2win-ecuador-9a148.web.app
echo ========================================

