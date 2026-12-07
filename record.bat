@echo off
setlocal enabledelayedexpansion

rem ============================================================
rem  LagRec - One-click time-lapse recorder for Windows
rem  Wrapper around Chronolapse (MIT) by Collin 'Keeyai' Green
rem  https://github.com/dhx-334/LagRec
rem ============================================================

set ROOT=%~dp0
set APP=%ROOT%app
set SRC=%APP%\captures
set SEQTMP=%ROOT%_tmp_seq
set RUNTMP=%ROOT%_tmp_runtime
set OUT=%APP%\videos
set EXE=%APP%\chronolapse.exe
set FIND=%SystemRoot%\System32\find.exe
set FPS=24
set DRIVE=%ROOT:~0,2%

if not exist "%SRC%" mkdir "%SRC%"
if not exist "%OUT%" mkdir "%OUT%"

tasklist /fi "imagename eq chronolapse.exe" 2>nul | "%FIND%" /i "chronolapse.exe" >nul
if errorlevel 1 goto START
goto STOP

:START
echo ==========================================
echo   START RECORDING
echo ==========================================
for /d %%d in ("%DRIVE%\_MEI*") do rd /s /q "%%~d" >nul 2>&1

set n=0
for %%f in ("%SRC%\*.jpg") do set /a n+=1
if %n% GTR 0 (
  del /q "%SRC%\*.jpg" >nul 2>&1
  echo Cleaned %n% leftover screenshots.
) else (
  echo Fresh start, no leftovers.
)

if exist "%RUNTMP%" rd /s /q "%RUNTMP%" >nul 2>&1
mkdir "%RUNTMP%"
set TMP=%RUNTMP%
set TEMP=%RUNTMP%
start "" /d "%APP%" "%EXE%" -a
echo.
echo Recording started. Minimize the window and go to work.
echo When done, double-click this file AGAIN to stop and export.
echo.
ping -n 4 127.0.0.1 >nul
exit /b 0

:STOP
echo ==========================================
echo   STOP AND EXPORT
echo ==========================================
where ffmpeg >nul 2>&1
if errorlevel 1 (
  echo.
  echo ERROR: ffmpeg was not found in PATH.
  echo Install it first: https://ffmpeg.org/download.html
  echo Then make sure "ffmpeg" runs from a new Command Prompt.
  echo.
  pause
  exit /b 1
)

taskkill /im chronolapse.exe >nul 2>&1
ping -n 3 127.0.0.1 >nul
taskkill /f /im chronolapse.exe >nul 2>&1
ping -n 3 127.0.0.1 >nul
echo Stopped.

rd /s /q "%RUNTMP%" >nul 2>&1
for /d %%d in ("%DRIVE%\_MEI*") do rd /s /q "%%~d" >nul 2>&1

if exist "%SEQTMP%" rd /s /q "%SEQTMP%"
mkdir "%SEQTMP%"

set n=0
for /f "delims=" %%f in ('dir /b /on "%SRC%\*.jpg"') do (
  set /a n+=1
  set num=000000!n!
  set num=!num:~-6!
  copy "%SRC%\%%f" "%SEQTMP%\!num!.jpg" >nul
)

if %n%==0 (
  echo.
  echo No screenshots found. Nothing to export.
  pause
  exit /b 1
)

echo Encoding %n% frames at %FPS% fps ...

set D=%date:~0,4%%date:~5,2%%date:~8,2%
set T=%time: =0%
set T=%T:~0,2%%T:~3,2%%T:~6,2%
set STAMP=%D%_%T%

ffmpeg -y -framerate %FPS% -i "%SEQTMP%\%%06d.jpg" -c:v libx264 -preset veryfast -crf 30 -pix_fmt yuv420p -vf "scale=2240:720" "%OUT%\timelapse_%STAMP%.mp4"

if errorlevel 1 (
  echo.
  echo FAILED - screenshots are kept in %SRC%
) else (
  echo.
  echo DONE: %OUT%\timelapse_%STAMP%.mp4
  ping -n 3 127.0.0.1 >nul
  del /q "%SRC%\*.jpg" >nul 2>&1
  if exist "%SRC%\*.jpg" (
    ping -n 4 127.0.0.1 >nul
    del /q "%SRC%\*.jpg" >nul 2>&1
  )
  echo Screenshots cleared.
  explorer /select,"%OUT%\timelapse_%STAMP%.mp4"
)

rd /s /q "%SEQTMP%"
echo.
pause
