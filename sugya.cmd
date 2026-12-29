@echo off
setlocal EnableExtensions DisableDelayedExpansion
set "home=%~dp0"

set "mode="
if /I "%~1"=="run" set "mode=run"
if /I "%~1"=="asm" set "mode=asm"
if /I "%~1"=="build" set "mode=build"
if not defined mode goto usage
if "%~2"=="" goto usage
set "optimize="
if /I "%~3"=="-O" set "optimize=-O"
if not "%~3"=="" if not defined optimize goto usage
if not "%~4"=="" goto usage

set "source=%~f2"
set "target=%~dpn2.exe"
if /I not "%~x2"==".sugya" goto not_sugya
if not exist "%source%" goto no_source
if "%mode%"=="build" if exist "%target%" goto exists

where cl >nul 2>nul
if errorlevel 1 goto no_tools
where ml64 >nul 2>nul
if errorlevel 1 goto no_tools

set "work=%TEMP%\sugya-%RANDOM%-%RANDOM%"
mkdir "%work%"
if errorlevel 1 exit /b 1
set "status=1"
set "log=%work%\log.txt"

rem The tools print file names even on success, so show their output only on failure.
cl /nologo /std:c++17 /utf-8 /O2 /EHsc /Fo"%work%\sugyac.obj" /Fe"%work%\sugyac.exe" "%home%sugya.cpp" >"%log%" 2>&1
if errorlevel 1 goto tool_failed

rem A fixed name keeps paths outside the ANSI code page away from the compiler.
copy /Y "%source%" "%work%\source.sugya" >nul
if errorlevel 1 goto finish
"%work%\sugyac.exe" "%work%\source.sugya" %optimize% --platform windows --arch x86_64 >"%work%\out.asm"
if errorlevel 1 goto finish
if "%mode%"=="asm" goto show

cl /nologo /c /TC /utf-8 /O2 /Fo"%work%\runtime.obj" "%home%runtime.c" >"%log%" 2>&1
if errorlevel 1 goto tool_failed
ml64 /nologo /c /Fo "%work%\program.obj" "%work%\out.asm" >"%log%" 2>&1
if errorlevel 1 goto tool_failed
rem Only programs that open a window need the graphics libraries.
set "window="
findstr /C:"sugya_window_" "%work%\out.asm" >nul
if errorlevel 1 goto link
cl /nologo /c /TC /utf-8 /O2 /Fo"%work%\window.obj" "%home%window.c" >"%log%" 2>&1
if errorlevel 1 goto tool_failed
cl /nologo /c /std:c++17 /utf-8 /O2 /EHsc /Fo"%work%\window_windows.obj" "%home%window_windows.cpp" >"%log%" 2>&1
if errorlevel 1 goto tool_failed
set "window="%work%\window.obj" "%work%\window_windows.obj" user32.lib gdi32.lib gdiplus.lib usp10.lib ole32.lib"
:link
cl /nologo /Fe"%work%\program.exe" "%work%\program.obj" "%work%\runtime.obj" %window% >"%log%" 2>&1
if errorlevel 1 goto tool_failed
if "%mode%"=="build" goto install

"%work%\program.exe"
set "status=%ERRORLEVEL%"
goto finish

:show
type "%work%\out.asm"
set "status=0"
goto finish

:install
move "%work%\program.exe" "%target%" >nul
if errorlevel 1 goto finish
for %%F in ("%target%") do echo %%~fF
set "status=0"
goto finish

:tool_failed
type "%log%" 1>&2

:finish
rd /s /q "%work%" 2>nul
exit /b %status%

:not_sugya
echo Expected .sugya file 1>&2
exit /b 1

:no_source
echo Cannot open "%source%" 1>&2
exit /b 1

:exists
echo Output already exists: "%target%". Move it first or use run. 1>&2
exit /b 1

:no_tools
echo cl.exe and ml64.exe are required. 1>&2
echo Run this command from an x64 Native Tools Command Prompt for Visual Studio. 1>&2
exit /b 1

:usage
echo Usage: sugya.cmd build^|run^|asm file.sugya [-O] 1>&2
exit /b 1
