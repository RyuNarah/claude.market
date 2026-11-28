@echo off
rem MCP entry point. stdout is the MCP channel, so nothing but the server may write to it.
rem prepare.ps1 prints KEY=VALUE lines (JAVA, JAR, STORAGE_PATH, SONARQUBE_TOKEN, SONARQUBE_URL) and
rem reports problems on stderr. cmd, not PowerShell, starts java so the server
rem inherits the stdio pipes untouched.
setlocal
set "JAVA="
set "JAR="
for /f "usebackq tokens=1,* delims==" %%A in (`powershell -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "%~dp0prepare.ps1"`) do set "%%A=%%B"
if not defined JAR exit /b 1
"%JAVA%" -jar "%JAR%"
