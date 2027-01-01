@echo off
call "C:\Program Files\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvars64.bat" >nul
cd /d "%~dp0"
echo === blood check blood_mail ===
blood check blood_mail
if errorlevel 1 exit /b %errorlevel%
echo === blood lint blood_mail ===
blood lint blood_mail
if errorlevel 1 exit /b %errorlevel%
echo === blood test blood_mail ===
blood test blood_mail
exit /b %errorlevel%
