@echo off
setlocal EnableDelayedExpansion
title IngeTrazo (versao CAD-IFC)
rem Instala e abre o IngeTrazo da branch cadifc-desenhos-ifc (cortes e cenas exportados para o CAD-IFC).
rem Primeira vez: baixa e instala (alguns minutos). Depois: so abre. Tecle U nos 3 segundos para atualizar.

set "BASE=%USERPROFILE%\IngeTrazo-CADIFC"
set "APP=%BASE%\app"
set "VENV=%BASE%\venv"
set "ZIPURL=https://github.com/renancadastros01-gif/ingetrazo/archive/refs/heads/cadifc-desenhos-ifc.zip"

if exist "%VENV%\Scripts\pythonw.exe" if exist "%APP%\main.py" (
  echo IngeTrazo CAD-IFC ja instalado.
  choice /c AU /t 3 /d A /n /m "Abrindo em 3 s... (U = atualizar antes)"
  if errorlevel 2 goto baixar
  goto abrir
)

:python
set "PY="
for %%V in (3.13 3.12) do if not defined PY (py -%%V -c "import sys" >nul 2>&1 && set "PY=py -%%V")
if not defined PY (python -c "import sys; assert (3,12)<=sys.version_info[:2]<=(3,13)" >nul 2>&1 && set "PY=python")
if not defined PY (
  echo Python 3.12/3.13 nao encontrado. Instalando o Python 3.12 pelo winget...
  winget install -e --id Python.Python.3.12 --scope user --accept-package-agreements --accept-source-agreements
  py -3.12 -c "import sys" >nul 2>&1 && set "PY=py -3.12"
)
if not defined PY (
  echo.
  echo Nao consegui instalar o Python sozinho.
  echo Instale o Python 3.12 em https://www.python.org/downloads/ marcando "Add python.exe to PATH"
  echo e rode este arquivo de novo.
  pause
  exit /b 1
)

:baixar
if not defined PY goto python
echo.
echo [1/3] Baixando o IngeTrazo (branch cadifc-desenhos-ifc)...
if not exist "%BASE%" mkdir "%BASE%"
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$ErrorActionPreference='Stop'; $z=Join-Path $env:TEMP 'ingetrazo-cadifc.zip'; $t=Join-Path $env:TEMP 'ingetrazo-cadifc'; Invoke-WebRequest '%ZIPURL%' -OutFile $z -UseBasicParsing; if(Test-Path $t){Remove-Item $t -Recurse -Force}; Expand-Archive $z $t; if(Test-Path '%APP%'){Remove-Item '%APP%' -Recurse -Force}; Move-Item (Get-ChildItem $t -Directory)[0].FullName '%APP%'; Remove-Item $z,$t -Recurse -Force"
if errorlevel 1 (echo Falha ao baixar. Verifique a internet. & pause & exit /b 1)

echo [2/3] Preparando o ambiente Python...
if not exist "%VENV%\Scripts\python.exe" %PY% -m venv "%VENV%"
if errorlevel 1 (echo Falha ao criar o ambiente Python. & pause & exit /b 1)
rem o openskp vem do GitHub: baixa como zip para nao precisar do Git instalado
powershell -NoProfile -Command ^
  "(Get-Content '%APP%\requirements.txt') -replace 'git\+https://github.com/iamahsanmehmood/openskp@([0-9a-f]+)#','https://github.com/iamahsanmehmood/openskp/archive/$1.zip#' | Set-Content '%BASE%\requirements-win.txt'"

echo [3/3] Instalando dependencias (pode levar alguns minutos)...
"%VENV%\Scripts\python.exe" -m pip install --upgrade pip -q
"%VENV%\Scripts\python.exe" -m pip install -r "%BASE%\requirements-win.txt"
if errorlevel 1 (echo Falha ao instalar dependencias. & pause & exit /b 1)
echo Pronto!

:abrir
cd /d "%APP%"
start "" "%VENV%\Scripts\pythonw.exe" main.py
exit /b 0
