@echo off
rem Ornek veritabanini SQL Server'a kurar. AVMDB zaten varsa hicbir seyi degistirmez.
rem Kullanim: VeritabaniKur.cmd [sunucu]   (varsayilan: localhost)
setlocal
set "SUNUCU=%~1"
if "%SUNUCU%"=="" set "SUNUCU=localhost"
where sqlcmd >nul 2>nul
if errorlevel 1 (
  echo sqlcmd bulunamadi. AVMDB.sql dosyasini SSMS ile acip calistirin.
  goto son
)
echo %SUNUCU% sunucusuna AVMDB kuruluyor...
sqlcmd -S "%SUNUCU%" -E -C -b -I -f 65001 -i "%~dp0AVMDB.sql"
if errorlevel 1 (
  echo.
  echo Kurulum tamamlanmadi. Yukaridaki mesaja bakin.
) else (
  echo Veritabani hazir.
)
:son
if not "%2"=="sessiz" pause
