@echo off
pushd "\\DS1\_project\Programming\delphi\COMport\TermiCOM\Tests" || exit /b 1
call "C:\Program Files (x86)\Embarcadero\Studio\23.0\bin\rsvars.bat" || exit /b 1
if not exist dcu mkdir dcu
dcc32 RunTests.pas -U..;..\Core -NUdcu -E.
if errorlevel 1 exit /b 1
RunTests.exe
if errorlevel 1 exit /b 1

dcc32 CheckScriptExamples.pas -U"..;..\Core;..\lib\lape;%BDS%\lib\win32\release" -NS"System;Winapi" -NUdcu -E.
if errorlevel 1 exit /b 1
CheckScriptExamples.exe "..\Scripts\Example_Echo.pas" "..\Scripts\Example_Telemetry.pas"
set code=%ERRORLEVEL%
popd
exit /b %code%
