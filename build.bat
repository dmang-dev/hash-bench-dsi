@echo off
REM Build wrapper for hash-bench-dsi (devkitARM + libnds DSi-mode + ndstool).
REM
REM Same shape as hash-bench-nds\build.bat. The Makefile picks up
REM dsi_arm9.specs (TWL-mode link) so the resulting .nds is a DSi-only
REM ROM — runs on DSi / DSi XL / 2DS / 3DS / New 3DS via the homebrew
REM launcher, NOT on original DS / DS Lite.

setlocal enableextensions enabledelayedexpansion

set DEVKITPRO=C:/devkitPro
set DEVKITARM=C:/devkitPro/devkitARM
set PATH=C:\devkitPro\msys2\usr\bin;C:\devkitPro\devkitARM\bin;C:\devkitPro\tools\bin;%PATH%

if not exist "C:\devkitPro\devkitARM\bin\arm-none-eabi-gcc.exe" (
    echo ERROR: devkitARM not found under C:\devkitPro\devkitARM.
    exit /b 1
)
if not exist "C:\devkitPro\tools\bin\ndstool.exe" (
    echo ERROR: ndstool.exe not found.
    exit /b 1
)

cd /d "%~dp0"

if "%1"=="clean" (
    make clean 2>nul
    exit /b 0
)

set OUTNAME=hash-bench-dsi.nds

make 2>nul

if not exist "%OUTNAME%" (
    echo.
    echo Build FAILED - no .nds produced.
    exit /b 1
)

if not exist "%~dp0artifacts" mkdir "%~dp0artifacts"
copy /Y "%OUTNAME%" "%~dp0artifacts\%OUTNAME%" >nul

echo.
echo Build OK. Fresh ROM at:
echo     %~dp0%OUTNAME%
echo     %~dp0artifacts\%OUTNAME%

endlocal
