@echo off
setlocal

REM ===========================================================================
REM  build-installer.bat  --  Build the portable, then compile the installer.
REM
REM  Produces  <repo>\dist\Pixee-<ver>-setup.exe   (unsigned).
REM
REM  Usage:
REM      scripts\build-installer.bat [QtKitDir]
REM
REM      scripts\build-installer.bat --installer-only
REM
REM      --installer-only   Skip the portable build and just compile the
REM                 installer from the existing Pixee-portable\ folder.
REM
REM      QtKitDir   Optional. Qt kit to build with. Defaults to the MSVC kit
REM                 (needed for HEIC/AVIF/PSD/XCF). Run from an "x64 Native
REM                 Tools Command Prompt for VS" so nmake/cl are on PATH and
REM                 the VC++ runtime gets bundled.
REM
REM  Requires Inno Setup 6 or 7 (ISCC.exe). If missing:
REM      winget install JRSoftware.InnoSetup
REM  or download from https://jrsoftware.org/isdl.php
REM ===========================================================================

if /i "%~1"=="--installer-only" goto :have_portable

set "QTKIT=%~1"
if "%QTKIT%"=="" set "QTKIT=C:\Qt\6.11.1\msvc2022_64"

REM ---- 1. Build the self-contained portable folder --------------------------
call "%~dp0make-portable.bat" "%QTKIT%"
if errorlevel 1 (
    echo *** Portable build failed - installer not compiled. ***
    exit /b 1
)

:have_portable
if not exist "%~dp0..\Pixee-portable\Pixee.exe" (
    echo ERROR: Pixee-portable\Pixee.exe is missing - build the portable first.
    exit /b 1
)

REM ---- 2. Locate the Inno Setup compiler ------------------------------------
REM winget installs Inno Setup per-user by default (under %LOCALAPPDATA%), and
REM since Inno Setup 7 the folder name carries that major version. Newest first.
set "ISCC="
for %%V in (7 6) do for %%D in ("%LOCALAPPDATA%\Programs" "%ProgramFiles%" "%ProgramFiles(x86)%") do (
    if not defined ISCC if exist "%%~D\Inno Setup %%V\ISCC.exe" set "ISCC=%%~D\Inno Setup %%V\ISCC.exe"
)
if not defined ISCC (
    echo(
    echo ERROR: Inno Setup 6 or 7 not found ^(ISCC.exe^).
    echo   Install it:  winget install JRSoftware.InnoSetup
    echo   or download: https://jrsoftware.org/isdl.php
    exit /b 1
)

REM ---- 3. Compile the installer ---------------------------------------------
REM Version: single source is the repo-root VERSION file. Read its first line
REM and hand it to ISCC so the setup filename/metadata match the app exactly.
set "APPVER="
set /p APPVER=<"%~dp0..\VERSION.txt"
echo(
echo === Compiling installer with Inno Setup (v%APPVER%) ===
"%ISCC%" /DAppVersion=%APPVER% "%~dp0..\installer\Pixee.iss"
if errorlevel 1 (
    echo *** Installer compile FAILED. ***
    exit /b 1
)

echo(
echo === Installer built ===
dir /b "%~dp0..\dist\Pixee-*-setup.exe"
echo   ^(in %~dp0..\dist^)
echo(
echo NOTE: unsigned - SmartScreen will warn on first run. See docs\installer.md
echo       Part 3 to add Azure signing.
endlocal
exit /b 0
