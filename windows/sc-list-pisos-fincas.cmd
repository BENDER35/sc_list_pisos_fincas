@echo off
rem Lanzador Windows para Ver todos los anuncios (delega en el .ps1 de esta carpeta)
setlocal
powershell -ExecutionPolicy Bypass -File "%~dp0sc-list-pisos-fincas.ps1" %*
exit /b %ERRORLEVEL%
