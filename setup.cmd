@echo off
setlocal

for /f "delims=" %%G in ('where.exe git 2^>nul') do (
    set "GIT=%%G"
    goto :found
)

echo Git not found.
exit /b 1

:found
for %%I in ("%GIT%") do set "GITDIR=%%~dpI"
set "BASH=%GITDIR%..\bin\bash.exe"

if not exist "%BASH%" set "BASH=%GITDIR%bash.exe"

if not exist "%BASH%" (
    echo Git Bash not found.
    exit /b 1
)

"%BASH%" "%~dp0setup.sh" %*
exit /b %errorlevel%
