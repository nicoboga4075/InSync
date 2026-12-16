@echo off
chcp 65001 >nul

set "LOG_FILE=C:\Workspace\InSync\stdio.log"
set "LTS_NODE_VERSION=22.24.0"

node -v >nul 2>&1
IF %ERRORLEVEL% EQU 0 (
    node -v >> "%LOG_FILE%" 2>&1
    goto run_host
)

set "NVM_HOME=%LOCALAPPDATA%\nvm"
IF EXIST "%NVM_HOME%" (
    "%NVM_HOME%\nvm.exe" version >> "%LOG_FILE%" 2>&1
    IF NOT EXIST "%NVM_HOME%\v%LTS_NODE_VERSION%\node.exe" "%NVM_HOME%\nvm.exe" install %LTS_NODE_VERSION% >nul 2>&1
)

IF EXIST "%NVM_HOME%\v%LTS_NODE_VERSION%\node.exe" (
    "%NVM_HOME%\v%LTS_NODE_VERSION%\node.exe" -v >> "%LOG_FILE%" 2>&1
    call "%NVM_HOME%\v%LTS_NODE_VERSION%\npm.cmd" -v >> "%LOG_FILE%" 2>&1
    "%NVM_HOME%\v%LTS_NODE_VERSION%\node.exe" "C:\Workspace\InSync\host.js" 2>> "%LOG_FILE%"
    goto :end
)

set "NODE_HOME=%LOCALAPPDATA%\Programs\nodejs"
IF NOT EXIST "%NODE_HOME%" ( 
	mkdir "%LOCALAPPDATA%\Programs\nodejs"
	curl -L -o "%TEMP%\node-v%LTS_NODE_VERSION%-win-x64.zip" https://nodejs.org/dist/v%LTS_NODE_VERSION%/node-v%LTS_NODE_VERSION%-win-x64.zip
	tar -xf "%TEMP%\node-v%LTS_NODE_VERSION%-win-x64.zip" -C "%LOCALAPPDATA%\Programs\nodejs" --strip-components=1
	del "%TEMP%\node-v%LTS_NODE_VERSION%-win-x64.zip"
)

IF EXIST "%LOCALAPPDATA%\Programs\nodejs\node.exe" (
    "%NODE_HOME%\node.exe" -v >> "%LOG_FILE%" 2>&1
    call "%NODE_HOME%\npm.cmd" -v >> "%LOG_FILE%" 2>&1
	"%NODE_HOME%\node.exe" "C:\Workspace\InSync\host.js" 2>> "%LOG_FILE%"
	goto :end
)

:run_host
node "C:\Workspace\InSync\host.js" 2>> "%LOG_FILE%"

:end
