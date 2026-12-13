@echo off
setlocal enabledelayedexpansion

REM ===========================================================================
REM  make-portable.bat  --  Build a self-contained, portable Pixee for Windows.
REM
REM  Produces  <repo>\Pixee-portable\           (folder that runs with no Qt
REM                                               installed) and a matching
REM            <repo>\Pixee-<ver>-portable.zip   archive, where <ver> is read
REM                                               from the repo-root VERSION.txt.
REM
REM  Usage:
REM      scripts\make-portable.bat [QtKitDir]
REM
REM      QtKitDir   Optional. Path to the Qt kit to build with, e.g.
REM                 C:\Qt\6.11.1\mingw_64  or  C:\Qt\6.11.1\msvc2022_64
REM                 Defaults to the MinGW kit below. May also be set via the
REM                 PIXEE_QT_KIT environment variable.
REM
REM  MinGW kits build with mingw32-make and self-contain the compiler runtime.
REM  MSVC kits need nmake, so run this from an "x64 Native Tools Command Prompt
REM  for VS" (or after vcvars64.bat) so nmake and cl are on PATH.
REM
REM  WebP, AVIF, HEIC and PSD are REQUIRED: the build fails if the portable
REM  would lack any of them (see "Required image formats" in CLAUDE.md).
REM  HEIC / AVIF / PSD / XCF come from the prebuilt DLLs in
REM  thirdparty\imageformats\ (see the README there); WebP from Qt's own
REM  "Qt Image Formats" component. The kimg_*.dll plugins link Qt6-MSVC and
REM  won't load into a MinGW build, so a MinGW kit is refused up front.
REM ===========================================================================

REM ---- Config (edit these defaults if your Qt lives elsewhere) --------------
set "QT_KIT=C:\Qt\6.11.1\msvc2022_64"
set "MINGW_TOOLS=C:\Qt\Tools\mingw1310_64\bin"
REM Prebuilt HEIC/AVIF/PSD/XCF plugins + codecs (codecs\ and plugins\ subdirs).
set "EXTRA_FORMATS_DIR=%~dp0..\thirdparty\imageformats"

REM Kit override: command-line arg wins, then PIXEE_QT_KIT env var.
if not "%~1"=="" set "QT_KIT=%~1"
if defined PIXEE_QT_KIT set "QT_KIT=%PIXEE_QT_KIT%"

REM ---- Resolve paths --------------------------------------------------------
pushd "%~dp0.."
set "REPO_ROOT=%CD%"
popd

REM Version: single source is the repo-root VERSION.txt, so the zip name matches
REM the app and the installer. Fall back to 0.0.0 if the file is somehow missing.
set "APPVER="
if exist "%REPO_ROOT%\VERSION.txt" set /p APPVER=<"%REPO_ROOT%\VERSION.txt"
if not defined APPVER set "APPVER=0.0.0"

set "WORK_DIR=%REPO_ROOT%\build-portable-work"
set "OUT_DIR=%REPO_ROOT%\Pixee-portable"
set "ZIP_FILE=%REPO_ROOT%\Pixee-%APPVER%-portable.zip"
REM qmake is happiest with forward slashes in DESTDIR.
set "OUT_DIR_FS=%OUT_DIR:\=/%"

REM ---- Pick the make tool based on the kit ----------------------------------
REM KIT_IS_MINGW gates both the make-tool choice and the (MSVC-only) extra
REM image-format bundling further down.
set "KIT_IS_MINGW="
echo %QT_KIT% | find /i "mingw" >nul
if not errorlevel 1 set "KIT_IS_MINGW=1"

REM Refuse what cannot produce a complete portable before spending a build on
REM it: the required-format plugins are MSVC-only and must be in the repo.
if defined KIT_IS_MINGW goto :mingw_refused
if not exist "%EXTRA_FORMATS_DIR%\plugins\kimg_heif.dll" goto :formats_dir_missing

if defined KIT_IS_MINGW (
    set "MAKE_TOOL=mingw32-make"
    set "PATH=%QT_KIT%\bin;%MINGW_TOOLS%;%PATH%"
) else (
    set "MAKE_TOOL=nmake"
    set "PATH=%QT_KIT%\bin;%PATH%"
)

echo(
echo === Pixee portable build ===
echo   Qt kit  : %QT_KIT%
echo   Make    : %MAKE_TOOL%
echo   Output  : %OUT_DIR%
echo(

REM ---- Sanity: qmake reachable? ---------------------------------------------
where qmake >nul 2>&1
if errorlevel 1 (
    echo ERROR: qmake not found on PATH. Check the Qt kit path: %QT_KIT%
    goto :error
)

REM ---- Sanity: 64-bit MSVC environment? ------------------------------------
REM The Qt kit is 64-bit only. The plain "Developer Command Prompt" and the x86
REM Native Tools prompt both target x86, which compiles for minutes and then
REM dies at link with ~1900 unresolved externals (LNK4272 machine type x64 vs
REM x86). vcvars sets VSCMD_ARG_TGT_ARCH, so refuse up front instead.
if not defined KIT_IS_MINGW if /i not "%VSCMD_ARG_TGT_ARCH%"=="x64" goto :wrongarch

REM ---- Clean previous artifacts ---------------------------------------------
if exist "%WORK_DIR%" rmdir /s /q "%WORK_DIR%"
if exist "%OUT_DIR%"  rmdir /s /q "%OUT_DIR%"
if exist "%ZIP_FILE%" del /q "%ZIP_FILE%"
mkdir "%WORK_DIR%"

REM ---- Enable the Exiv2 metadata backend if its lib is present --------------
REM Auto-detect the drop-in (thirdparty\exiv2\, per docs\metadata.md). When
REM present we build with PIXEE_HAVE_EXIV2=1 so the portable ships full
REM EXIF/IPTC/XMP; otherwise the panel shows Qt-only basics. The matching DLL
REM copy + licence bundling happen after the build (see below).
REM
REM MSVC-ONLY: the drop-in is the prebuilt MSVC Exiv2 (see docs\metadata.md).
REM Its C++ ABI / name-mangling is incompatible with MinGW's, so linking it
REM into a MinGW build fails with "undefined reference to __imp__ZN5Exiv2...".
REM Same story as the kimg plugins below - so gate it on the kit, exactly like
REM them, rather than letting a MinGW build trip the linker.
REM Flat goto-guard on purpose: a three-way if/else trips the batch parser.
set "EXIV2_QMAKE="
if defined KIT_IS_MINGW (
    echo   Exiv2 metadata backend: skipped - MinGW build ^(the thirdparty\exiv2 drop-in is MSVC-only^). Metadata panel shows basics only.
    goto :after_exiv2_cfg
)
if exist "%REPO_ROOT%\thirdparty\exiv2\lib\exiv2.lib" (
    set "EXIV2_QMAKE=PIXEE_HAVE_EXIV2=1"
    echo   Exiv2 metadata backend: ENABLED
) else (
    echo   Exiv2 metadata backend: not present - metadata panel shows basics only.
)
:after_exiv2_cfg

REM ---- Configure + build (release only, straight into OUT_DIR) ---------------
pushd "%WORK_DIR%"
echo [1/4] qmake...
qmake "%REPO_ROOT%\Pixee.pro" "CONFIG+=release" "CONFIG-=debug_and_release" "DESTDIR=%OUT_DIR_FS%" %EXIV2_QMAKE%
if errorlevel 1 ( popd & goto :error )

echo [2/4] %MAKE_TOOL%...
%MAKE_TOOL%
if errorlevel 1 ( popd & goto :error )
popd

if not exist "%OUT_DIR%\Pixee.exe" (
    echo ERROR: build finished but %OUT_DIR%\Pixee.exe is missing.
    goto :error
)

REM ---- Deploy Qt DLLs, plugins, and the compiler runtime --------------------
echo [3/4] windeployqt...
"%QT_KIT%\bin\windeployqt.exe" --release --compiler-runtime "%OUT_DIR%\Pixee.exe"
if errorlevel 1 goto :error

REM MSVC: windeployqt --compiler-runtime does NOT reliably drop the VC++ CRT
REM DLLs (observed empty on Qt 6.11), so the portable would fault on any clean
REM machine without the VC++ redistributable. Copy them straight from the
REM toolset's redist dir (VCToolsRedistDir is set by vcvars). MinGW self-
REM contains its runtime via windeployqt, so this is MSVC-only.
REM Flat goto-guards on purpose: nested if() blocks trip the batch parser --
REM and doubly so here, because a VS Build Tools install under
REM "C:\Program Files (x86)\..." puts a literal ")" (from "(x86)") into
REM %VCToolsRedistDir%. Echoing that path inside a parenthesised if-block
REM closes the block early ("\Microsoft was unexpected at this time."), so
REM every guard below is a flat goto with no ( ) body and paths stay quoted.
if defined KIT_IS_MINGW goto :after_crt
if not defined VCToolsRedistDir goto :crt_no_env
set "CRT_DIR=%VCToolsRedistDir%\x64\Microsoft.VC143.CRT"
if not exist "%CRT_DIR%\vcruntime140.dll" goto :crt_missing
copy /Y "%CRT_DIR%\vcruntime140.dll"   "%OUT_DIR%\" >nul
copy /Y "%CRT_DIR%\vcruntime140_1.dll" "%OUT_DIR%\" >nul
copy /Y "%CRT_DIR%\msvcp140.dll"       "%OUT_DIR%\" >nul
echo   Bundled MSVC runtime (VC143 CRT).
goto :after_crt
:crt_no_env
echo   WARNING: VCToolsRedistDir unset - VC++ runtime NOT bundled.
echo            Run from an x64 Native Tools Command Prompt to include it.
goto :after_crt
:crt_missing
echo   WARNING: CRT not found under "%CRT_DIR%" - VC++ runtime NOT bundled.
:after_crt

REM ---- Extra image formats: HEIC / AVIF / PSD / XCF (MSVC builds only) -------
REM The kimg_*.dll plugins link Qt6-MSVC, so they only load into an MSVC build.
REM Plugins go into imageformats\ next to Qt's own; their codec DLLs go next to
REM Pixee.exe (the app dir is on the plugin dependency search path).
echo [4/4] Extra image formats (HEIC/AVIF/PSD/XCF)...
copy /Y "%EXTRA_FORMATS_DIR%\plugins\kimg_*.dll" "%OUT_DIR%\imageformats\" >nul
if errorlevel 1 goto :error
copy /Y "%EXTRA_FORMATS_DIR%\codecs\*.dll" "%OUT_DIR%\" >nul
if errorlevel 1 goto :error
echo   Bundled kimg plugins + codec DLLs.

REM ---- Exiv2 metadata backend (only if built with PIXEE_HAVE_EXIV2) ---------
REM exiv2.dll (+ any dependency DLLs) must sit next to Pixee.exe for the
REM metadata panel's rich EXIF/IPTC/XMP. The binaries are a local drop-in
REM (thirdparty\exiv2\, git-ignored) — see docs\metadata.md. No-op when
REM absent, so a plain build without Exiv2 just skips this.
REM MinGW builds never enable Exiv2 (see above), so shipping the MSVC exiv2.dll
REM would be dead weight the exe doesn't even link against - skip it.
if defined KIT_IS_MINGW goto :after_exiv2_bundle
set "EXIV2_BIN=%REPO_ROOT%\thirdparty\exiv2\bin"
if exist "%EXIV2_BIN%\exiv2.dll" (
    copy /Y "%EXIV2_BIN%\*.dll" "%OUT_DIR%\" >nul
    if errorlevel 1 goto :error
    REM Exiv2 is GPLv2+; ship its licence next to the exe (see docs\metadata.md).
    if exist "%REPO_ROOT%\thirdparty\exiv2\COPYING" (
        copy /Y "%REPO_ROOT%\thirdparty\exiv2\COPYING" "%OUT_DIR%\Exiv2-COPYING.txt" >nul
    )
    echo   Bundled Exiv2 runtime DLLs + licence.
) else (
    echo   Skipped: no thirdparty\exiv2\bin\exiv2.dll - metadata panel shows basics only.
)
:after_exiv2_bundle

REM ---- Required image formats (see "Required image formats" in CLAUDE.md) --
REM Every build must read WebP, AVIF, HEIC and PSD. Checked on the finished
REM folder, before zipping, so an incomplete portable never gets packaged.
set "FORMATS_MISSING="
if not exist "%OUT_DIR%\imageformats\qwebp.dll"     set "FORMATS_MISSING=1" & echo   MISSING: WebP - install "Qt Image Formats" for this kit in the Qt Maintenance Tool.
if not exist "%OUT_DIR%\imageformats\kimg_avif.dll" set "FORMATS_MISSING=1" & echo   MISSING: AVIF - kimg_avif.dll not bundled.
if not exist "%OUT_DIR%\imageformats\kimg_heif.dll" set "FORMATS_MISSING=1" & echo   MISSING: HEIC - kimg_heif.dll not bundled.
if not exist "%OUT_DIR%\imageformats\kimg_psd.dll"  set "FORMATS_MISSING=1" & echo   MISSING: PSD - kimg_psd.dll not bundled.
if defined FORMATS_MISSING goto :formats_missing

REM ---- Zip it up (tar ships with Windows 10 1803+) --------------------------
where tar >nul 2>&1
if not errorlevel 1 (
    echo Creating %ZIP_FILE% ...
    tar -a -c -f "%ZIP_FILE%" -C "%REPO_ROOT%" Pixee-portable
) else (
    echo NOTE: tar not found, skipping zip. The folder %OUT_DIR% is ready.
)

echo(
echo === Done ===
echo   Portable folder: %OUT_DIR%
if exist "%ZIP_FILE%" echo   Zip archive    : %ZIP_FILE%
echo(
echo Tip: test it where Qt is NOT on PATH to confirm it is self-contained.
endlocal
exit /b 0

:wrongarch
echo ERROR: this is not a 64-bit MSVC environment ^(target: "%VSCMD_ARG_TGT_ARCH%"^).
echo   Run this from the "x64 Native Tools Command Prompt for VS 2022",
echo   not the plain Developer Command Prompt or the x86 one.
goto :error

:mingw_refused
echo ERROR: "%QT_KIT%" is a MinGW kit.
echo   Pixee must read WebP, AVIF, HEIC and PSD, and the AVIF / HEIC / PSD
echo   plugins only load into an MSVC build. Use the msvc2022_64 kit.
goto :error

:formats_dir_missing
echo ERROR: required image-format plugins not found in
echo   %EXTRA_FORMATS_DIR%\plugins
echo   They are checked into the repo; see thirdparty\imageformats\README.md.
goto :error

:formats_missing
echo ERROR: the portable lacks a required image format - see MISSING above.
echo   Every Pixee build must read WebP, AVIF, HEIC and PSD.
goto :error

:error
echo(
echo *** Build FAILED (see messages above). ***
endlocal
exit /b 1
