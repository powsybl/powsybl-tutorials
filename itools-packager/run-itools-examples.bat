@echo off
setlocal

set "MODULE_DIR=%~dp0"
rem strip the final '\'
set "MODULE_DIR=%MODULE_DIR:~0,-1%"
set "ROOT_DIR=%MODULE_DIR%\.."
for %%I in ("%MODULE_DIR%") do set "MODULE_NAME=%%~nxI"
set "ITOOLS=%MODULE_DIR%\target\powsybl\bin\itools.bat"
set "NETWORK_FILE=%ROOT_DIR%\security-analysis\src\main\resources\network.xiidm"

if not exist "%ITOOLS%" goto :not_packaged
if exist "%ITOOLS%\" goto :not_packaged
dir /b /a:-d "%MODULE_DIR%\target\powsybl\share\java\powsybl-count-network-lines-*.jar" >nul 2>&1 && goto :run_examples

:not_packaged
echo ERROR: iTools must be packaged first, with profile "extra-packages" enabled. Execute command: 1>&2
echo mvn clean package --file "%ROOT_DIR%\pom.xml" --projects "%MODULE_NAME%" --also-make --activate-profiles extra-packages 1>&2
exit /b 1

:run_examples
echo ### iTools plugins-info ###
call "%ITOOLS%" plugins-info
if errorlevel 1 exit /b

echo.
echo ### iTools custom command (count-network-lines) ###
call "%ITOOLS%" count-network-lines --case-file "%NETWORK_FILE%"
if errorlevel 1 exit /b

echo.
echo ### iTools run-script ###
for %%G in ("%ROOT_DIR%\groovy-modifications\src\main\groovy\com\powsybl\tutorials\groovy_modifications\*.groovy") do (
  echo # script :"%%~fG"
  call "%ITOOLS%" run-script --file "%%~fG"
  if errorlevel 1 exit /b
)
