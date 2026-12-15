@echo off
cd /d "%~dp0"
"C:\Program Files (x86)\NSIS\makensis.exe" /INPUTCHARSET UTF8 "%~dp0easyseeker_setup.nsi"
pause
