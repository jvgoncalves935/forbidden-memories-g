@echo off
setlocal

REM ============================================================
REM  Copia os arquivos do Deck G da pasta de teste do MDPro3
REM  para esta pasta (MDPro3 do repo forbidden-memories-g).
REM
REM  - Copia apenas arquivos novos ou modificados.
REM  - NAO apaga nada no repo.
REM  - NAO sobrescreve arquivos do repo que sejam mais novos
REM    que os do MDPro3 (protege edicoes feitas direto no repo).
REM  - Ignora orichalcos.cdb e ygopro-super-pre.ypk.
REM ============================================================

REM Pasta de teste do MDPro3 (altere se mudar de lugar)
set "SRC=D:\Games\MDPro3\Expansions"

REM Pasta de destino = pasta onde este .bat esta
set "DST=%~dp0"
if "%DST:~-1%"=="\" set "DST=%DST:~0,-1%"

if not exist "%SRC%\" (
    echo ERRO: pasta de origem nao encontrada: "%SRC%"
    pause
    exit /b 1
)

echo Origem : "%SRC%"
echo Destino: "%DST%"
echo.

set "OPTS=/XO /R:1 /W:1 /NJH /NJS /NDL /NP"
set "FAIL=0"

echo [1/3] Arquivos da raiz...
robocopy "%SRC%" "%DST%" "Deck G.cdb" "Deck G.ypk" lflist.conf strings.conf convert_to_ypk.bat %OPTS%
if errorlevel 8 set "FAIL=1"

echo [2/3] Scripts (script\*.lua)...
robocopy "%SRC%\script" "%DST%\script" *.lua %OPTS%
if errorlevel 8 set "FAIL=1"

echo [3/3] Imagens (pics\*.jpg)...
robocopy "%SRC%\pics" "%DST%\pics" *.jpg %OPTS%
if errorlevel 8 set "FAIL=1"

echo.
if "%FAIL%"=="1" (
    echo Houve ERROS na copia. Veja as mensagens acima.
) else (
    echo Sincronizacao concluida! Arquivos listados acima foram copiados.
)
pause
endlocal
