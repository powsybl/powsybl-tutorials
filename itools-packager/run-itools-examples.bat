@echo off
setlocal

set "MODULE_DIR=%~dp0"
set "ROOT_DIR=%MODULE_DIR%.."
for %%I in ("%MODULE_DIR:~0,-1%") do set "MODULE_NAME=%%~nxI"
set "ITOOLS=%MODULE_DIR%target\powsybl\bin\itools.bat"
set "NETWORK_FILE=%ROOT_DIR%\security-analysis\src\main\resources\network.xiidm"

if not exist "%ITOOLS%" (
  echo ERROR: iTools must be packaged first. Execute command: 1>&2
  echo mvn clean package --file "%ROOT_DIR%\pom.xml" --projects "%MODULE_NAME%" --also-make --activate-profiles extra-packages 1>&2
  exit /b 1
)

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
