@echo off
REM ===========================================================
REM KiCad project scaffolding + Git init + submodule add
REM Uses the current folder name as project name
REM ASCII-only, no BOM
REM ===========================================================

setlocal

REM ---- User settings ---------------------------------------------------------
REM Set the shared library repo URL (SSH or HTTPS). Edit as needed.
set SUBMODULE_URL=git@github.com:ta-bow/common-kicad-lib.git
REM Submodule target path inside this project:
set SUBMODULE_PATH=hardware\libs\common
REM ---------------------------------------------------------------------------

REM Get current folder name as project name
for %%I in (.) do set PROJECT=%%~nxI

echo.
echo === KiCad Project Setup ===
echo Project: %PROJECT%
echo CWD    : %cd%
echo.

REM Create directories
mkdir "hardware\schematics"  2>nul
mkdir "hardware\pcb"         2>nul
mkdir "hardware\libs"        2>nul
mkdir "hardware\outputs"     2>nul
mkdir "hardware\rules"       2>nul

REM Create README.md (append-safe)
if not exist "README.md" (
  echo # %PROJECT% Project> "README.md"
  echo.>> "README.md"
  echo KiCad project initialized on %date% %time%>> "README.md"
)

echo.
echo === Git Init ===
where git >nul 2>&1
if errorlevel 1 (
  echo [ERROR] git not found in PATH. Install Git for Windows and retry.
  goto :END
)

REM Initialize git repo only if not already a repo
git rev-parse --is-inside-work-tree >nul 2>&1
if errorlevel 1 (
  git init -b main
)

REM First commit (ignore if nothing to commit)
git add .
git commit -m "chore: init %PROJECT% project" >nul 2>&1
if errorlevel 1 (
  echo Note: no files to commit or commit already exists.
) else (
  echo Created initial commit.
)

echo.
echo === Add Submodule ===
REM Ensure destination path does not already exist as a non-empty dir
if exist "%SUBMODULE_PATH%" (
  dir /b "%SUBMODULE_PATH%" >nul 2>&1
  if not errorlevel 1 (
    echo [ERROR] %SUBMODULE_PATH% already exists and is not empty. Remove or rename it, then rerun.
    goto :END
  )
)

REM Add submodule
git submodule add "%SUBMODULE_URL%" "%SUBMODULE_PATH%"
if errorlevel 1 (
  echo [ERROR] Failed to add submodule. Check SUBMODULE_URL and network/SSH settings.
  goto :END
)

REM Initialize and update submodule content
git submodule update --init --recursive

REM Commit submodule pointer
git add .gitmodules "%SUBMODULE_PATH%"
git commit -m "feat: add common KiCad library as submodule" >nul 2>&1
if errorlevel 1 (
  echo Note: no submodule changes to commit.
) else (
  echo Submodule committed.
)

echo.
echo [OK] Project directories created, Git initialized, submodule added.
echo If you want to push to GitHub:
echo   git remote add origin git@github.com:YOUR_USER/%PROJECT%.git
echo   git push -u origin main

:END
echo.
pause
endlocal
