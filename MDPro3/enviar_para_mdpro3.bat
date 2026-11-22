@echo off
setlocal

REM ============================================================
REM  Copia os arquivos do Deck G desta pasta (MDPro3 do repo
REM  forbidden-memories-g) para a pasta de teste do MDPro3.
REM  Caminho inverso de sincronizar_do_mdpro3.bat.
REM
REM  - Copia apenas arquivos novos ou modificados.
REM  - NAO apaga nada no MDPro3.
REM  - NAO sobrescreve arquivos do MDPro3 que sejam mais novos
REM    que os do repo (protege testes ainda nao salvos no repo).
REM  - Nao mexe em orichalcos.cdb nem em ygopro-super-pre.ypk.
REM ============================================================

REM Pasta de teste do MDPro3 (altere se mudar de lugar)
set "DST=D:\Games\MDPro3\Expansions"

REM Pasta de origem = pasta onde este .bat esta
set "SRC=%~dp0"
if "%SRC:~-1%"=="\" set "SRC=%SRC:~0,-1%"

if not exist "%DST%\" (
    echo ERRO: pasta de destino nao encontrada: "%DST%"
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
    echo Envio concluido! Arquivos listados acima foram copiados.
)
pause
endlocal
