@echo off
REM One-off: install the toolchain needed to build the Pixee installer.
REM Qt itself is installed separately with the Qt online installer.
winget install Microsoft.VisualStudio.2022.BuildTools --override "--passive --wait --add Microsoft.VisualStudio.Workload.VCTools --includeRecommended"
winget install JRSoftware.InnoSetup
echo.
echo Done. Next: install Qt 6.11.1 (MSVC 2022 64-bit + Qt Image Formats) to C:\Qt
pause
