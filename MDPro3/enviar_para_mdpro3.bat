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
REM  - As imagens (pics\*.jpg) vao para duas pastas do MDPro3:
REM    Expansions\pics e Picture\Art2 (a pasta que o jogo le).
REM ============================================================

REM Pasta de teste do MDPro3 (altere se mudar de lugar)
set "DST=D:\Games\MDPro3\Expansions"

REM Pasta de imagens que o MDPro3 le (altere se mudar de lugar)
set "ART2=D:\Games\MDPro3\Picture\Art2"

REM Pasta de origem = pasta onde este .bat esta
set "SRC=%~dp0"
if "%SRC:~-1%"=="\" set "SRC=%SRC:~0,-1%"

if not exist "%DST%\" (
    echo ERRO: pasta de destino nao encontrada: "%DST%"
    pause
    exit /b 1
)

if not exist "%ART2%\" (
    echo ERRO: pasta de imagens nao encontrada: "%ART2%"
    pause
    exit /b 1
)

echo Origem : "%SRC%"
echo Destino: "%DST%"
echo Imagens: "%ART2%"
echo.

set "OPTS=/XO /R:1 /W:1 /NJH /NJS /NDL /NP"
set "FAIL=0"

echo [1/4] Arquivos da raiz...
robocopy "%SRC%" "%DST%" "Deck G.cdb" "Deck G.ypk" lflist.conf strings.conf convert_to_ypk.bat %OPTS%
if errorlevel 8 set "FAIL=1"

echo [2/4] Scripts (script\*.lua)...
robocopy "%SRC%\script" "%DST%\script" *.lua %OPTS%
if errorlevel 8 set "FAIL=1"

echo [3/4] Imagens (pics\*.jpg) para Expansions\pics...
robocopy "%SRC%\pics" "%DST%\pics" *.jpg %OPTS%
if errorlevel 8 set "FAIL=1"

echo [4/4] Imagens (pics\*.jpg) para Picture\Art2...
robocopy "%SRC%\pics" "%ART2%" *.jpg %OPTS%
if errorlevel 8 set "FAIL=1"

echo.
if "%FAIL%"=="1" (
    echo Houve ERROS na copia. Veja as mensagens acima.
) else (
    echo Envio concluido! Arquivos listados acima foram copiados.
)
pause
endlocal
