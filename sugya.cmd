@echo off
setlocal EnableExtensions

set "home=%~dp0"
if "%home:~-1%"=="\" set "home=%home:~0,-1%"

if "%~1"=="" goto usage
if /I "%~1"=="run" goto valid_mode
if /I "%~1"=="asm" goto valid_mode
if /I "%~1"=="build" goto valid_mode
goto usage

:valid_mode
if "%~2"=="" goto usage
set "source=%~f2"
set "target=%~dpn2"
if /I not "%~x2"==".sugya" (
    echo Expected .sugya file 1>&2
    exit /b 1
)
if not exist "%source%" (
    echo Cannot open "%source%" 1>&2
    exit /b 1
)

set "optimize="
if /I "%~3"=="-O" set "optimize=-O"
if not "%~3"=="" if /I not "%~3"=="-O" goto usage
if not "%~4"=="" goto usage

where cl >nul 2>nul
if errorlevel 1 (
    echo Run this command from an x64 Native Tools Command Prompt for Visual Studio. 1>&2
    exit /b 1
)
where ml64 >nul 2>nul
if errorlevel 1 (
    echo ml64.exe was not found. Install the x64 Visual C++ build tools. 1>&2
    exit /b 1
)

set "tmp=%TEMP%\sugya-%RANDOM%-%RANDOM%"
mkdir "%tmp%" >nul 2>nul
if errorlevel 1 (
    echo Cannot create temporary directory 1>&2
    exit /b 1
)

pushd "%tmp%"
cl /nologo /std:c++17 /EHsc /Fo:"%tmp%\sugya.obj" /Fe:"%tmp%\sugyac.exe" "%home%\sugya.cpp"
if errorlevel 1 goto failed

"%tmp%\sugyac.exe" "%source%" %optimize% --platform windows --arch x86_64 > "%tmp%\out.asm"
if errorlevel 1 goto failed

if /I "%~1"=="asm" (
    type "%tmp%\out.asm"
    popd
    rd /s /q "%tmp%"
    exit /b 0
)

cl /nologo /c /TC /Fo:"%tmp%\runtime.obj" "%home%\runtime.c"
if errorlevel 1 goto failed

ml64 /nologo /c /Fo:"%tmp%\program.obj" "%tmp%\out.asm"
if errorlevel 1 goto failed

cl /nologo /Fe:"%tmp%\program.exe" "%tmp%\program.obj" "%tmp%\runtime.obj"
if errorlevel 1 goto failed

if /I "%~1"=="run" (
    "%tmp%\program.exe"
    set "status=%ERRORLEVEL%"
    popd
    rd /s /q "%tmp%"
    exit /b %status%
)

if exist "%target%.exe" (
    echo Output already exists: "%target%.exe". Move it first. 1>&2
    goto failed
)
move /Y "%tmp%\program.exe" "%target%.exe" >nul
if errorlevel 1 goto failed
echo %target%.exe
popd
rd /s /q "%tmp%"
exit /b 0

:failed
popd
rd /s /q "%tmp%"
exit /b 1

:usage
echo Usage: sugya.cmd build^|run^|asm file.sugya [-O] 1>&2
exit /b 1
