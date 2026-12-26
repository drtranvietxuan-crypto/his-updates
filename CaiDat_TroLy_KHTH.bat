@echo off
chcp 65001 >nul
title Cai dat va Cap nhat Tro Ly Ke Hoach Tong Hop - Dr. Xuan

set "BASE_ZIP_URL=https://drxuan.io.vn/pkg_khth_2026_x4c8d.zip"
set "ZIP_URL=%BASE_ZIP_URL%?t=%RANDOM%%RANDOM%"
set "ICON_URL=https://drxuan.io.vn/assets/his_icon.ico"
set "TARGET_DIR=C:\VNPT_HIS_Tools"
set "TEMP_ZIP=%TEMP%\khth_pkg_tmp.zip"

set "PS_EXE=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
if not exist "%PS_EXE%" set "PS_EXE=powershell.exe"

set "CURL_EXE=%SystemRoot%\System32\curl.exe"
if not exist "%CURL_EXE%" set "CURL_EXE=curl.exe"

set "TAR_EXE=%SystemRoot%\System32\tar.exe"
set "CSCRIPT_EXE=%SystemRoot%\System32\cscript.exe"
set "REG_EXE=%SystemRoot%\System32\reg.exe"

set "BROWSER_EXE="
if exist "%ProgramFiles%\Google\Chrome\Application\chrome.exe" set "BROWSER_EXE=%ProgramFiles%\Google\Chrome\Application\chrome.exe"
if not defined BROWSER_EXE if exist "%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe" set "BROWSER_EXE=%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe"
if not defined BROWSER_EXE if exist "%LocalAppData%\Google\Chrome\Application\chrome.exe" set "BROWSER_EXE=%LocalAppData%\Google\Chrome\Application\chrome.exe"
if not defined BROWSER_EXE if exist "%LocalAppData%\CocCoc\Browser\Application\browser.exe" set "BROWSER_EXE=%LocalAppData%\CocCoc\Browser\Application\browser.exe"
if not defined BROWSER_EXE if exist "%ProgramFiles%\CocCoc\Browser\Application\browser.exe" set "BROWSER_EXE=%ProgramFiles%\CocCoc\Browser\Application\browser.exe"
if not defined BROWSER_EXE if exist "%ProgramFiles(x86)%\CocCoc\Browser\Application\browser.exe" set "BROWSER_EXE=%ProgramFiles(x86)%\CocCoc\Browser\Application\browser.exe"
if not defined BROWSER_EXE if exist "%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe" set "BROWSER_EXE=%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe"
if not defined BROWSER_EXE if exist "%ProgramFiles%\Microsoft\Edge\Application\msedge.exe" set "BROWSER_EXE=%ProgramFiles%\Microsoft\Edge\Application\msedge.exe"
if not defined BROWSER_EXE call :FIND_BROWSER_REG "chrome.exe"
if not defined BROWSER_EXE call :FIND_BROWSER_REG "browser.exe"
if not defined BROWSER_EXE call :FIND_BROWSER_REG "msedge.exe"

echo ====================================================================
echo   CAI DAT / CAP NHAT TRO LY KE HOACH TONG HOP - BS. TRAN VIET XUAN
echo   Ho tro: Windows 7 / 8 / 10 / 11  ^|  Chrome / Coc Coc / Edge
echo ====================================================================
echo.
echo [1/4] Dang tai goi Tro Ly Ke Hoach Tong Hop tu drxuan.io.vn...

del /f /q "%TEMP_ZIP%" >nul 2>&1

"%CURL_EXE%" -4 -L -f --ssl-no-revoke --connect-timeout 6 --max-time 25 -H "Cache-Control: no-cache" -s -S -o "%TEMP_ZIP%" "%ZIP_URL%" >nul 2>&1
call :VALIDATE_ZIP "%TEMP_ZIP%"
if not exist "%TEMP_ZIP%" (
    "%CURL_EXE%" -4 -L -f -k --connect-timeout 6 --max-time 25 -H "Cache-Control: no-cache" -s -S -o "%TEMP_ZIP%" "%ZIP_URL%" >nul 2>&1
    call :VALIDATE_ZIP "%TEMP_ZIP%"
)

if not exist "%TEMP_ZIP%" (
    "%PS_EXE%" -NoProfile -ExecutionPolicy Bypass -Command "try { [Net.ServicePointManager]::SecurityProtocol = 3072 -bor 768 -bor 192 } catch {}; try { [Net.ServicePointManager]::ServerCertificateValidationCallback = { $true } } catch {}; try { $wc = New-Object System.Net.WebClient; $wc.UseDefaultCredentials = $true; $wc.DownloadFile('%ZIP_URL%', '%TEMP_ZIP%') } catch { exit 1 }" >nul 2>&1
    call :VALIDATE_ZIP "%TEMP_ZIP%"
)

if not exist "%TEMP_ZIP%" (
    echo.
    echo [LOI] Khong the tai goi cong cu tu may chu drxuan.io.vn.
    echo Vui long kiem tra ket noi mang va thu lai!
    pause
    exit /b 1
)

if not exist "%TARGET_DIR%" mkdir "%TARGET_DIR%" >nul 2>&1
echo ok > "%TARGET_DIR%\._write_test.tmp" 2>nul
if exist "%TARGET_DIR%\._write_test.tmp" (
    del /f /q "%TARGET_DIR%\._write_test.tmp" >nul 2>&1
) else (
    set "TARGET_DIR=%LocalAppData%\VNPT_HIS_Tools"
    if not exist "%LocalAppData%\VNPT_HIS_Tools" mkdir "%LocalAppData%\VNPT_HIS_Tools" >nul 2>&1
)

echo [2/4] Dang giai nen vao thu muc %TARGET_DIR%\TroLyKeHoachTongHop...

set "UNZIP_OK=0"
if exist "%TAR_EXE%" (
    "%TAR_EXE%" -xf "%TEMP_ZIP%" -C "%TARGET_DIR%" >nul 2>&1
    if not errorlevel 1 set "UNZIP_OK=1"
)
if "%UNZIP_OK%"=="0" (
    "%PS_EXE%" -NoProfile -ExecutionPolicy Bypass -Command "if (Get-Command Expand-Archive -ErrorAction SilentlyContinue) { Expand-Archive -LiteralPath '%TEMP_ZIP%' -DestinationPath '%TARGET_DIR%' -Force } else { Add-Type -AssemblyName System.IO.Compression.FileSystem; $z=[System.IO.Compression.ZipFile]::OpenRead('%TEMP_ZIP%'); foreach($e in $z.Entries){ if($e.FullName -match '[/\\]$' -and $e.Length -eq 0){ continue }; $p=Join-Path '%TARGET_DIR%' ($e.FullName -replace '/','\'); $d=Split-Path $p -Parent; if(-not (Test-Path $d)){ New-Item -ItemType Directory -Path $d -Force | Out-Null }; [System.IO.Compression.ZipFileExtensions]::ExtractToFile($e,$p,$true) }; $z.Dispose() }" >nul 2>&1
    if not errorlevel 1 set "UNZIP_OK=1"
)

if not exist "%TARGET_DIR%\TroLyKeHoachTongHop\manifest.json" (
    echo.
    echo [LOI] Khong the giai nen vao %TARGET_DIR%.
    echo Vui long thu chay Run as administrator.
    pause
    exit /b 1
)
del /f /q "%TEMP_ZIP%" >nul 2>&1

echo [3/4] Dang tao bieu tuong Cap nhat Tro Ly KHTH ngoai Desktop...
if /i not "%~f0"=="%TARGET_DIR%\CaiDat_TroLy_KHTH.bat" (
    copy /y "%~f0" "%TARGET_DIR%\CaiDat_TroLy_KHTH.bat" >nul 2>&1
)

if not exist "%TARGET_DIR%\his_icon.ico" (
    "%CURL_EXE%" -4 -L -f --ssl-no-revoke --connect-timeout 5 --max-time 12 -s -S -o "%TARGET_DIR%\his_icon.ico" "%ICON_URL%" >nul 2>&1
)

set "VBS_LNK=%TEMP%\khth_lnk.vbs"
(
    echo Set ws = CreateObject("WScript.Shell"^)
    echo desk = ws.SpecialFolders("Desktop"^)
    echo Set lnk = ws.CreateShortcut(desk ^& "\Cap nhat Tro Ly KHTH.lnk"^)
    echo lnk.TargetPath = "%TARGET_DIR%\CaiDat_TroLy_KHTH.bat"
    echo lnk.WorkingDirectory = "%TARGET_DIR%"
    echo If CreateObject("Scripting.FileSystemObject"^).FileExists("%TARGET_DIR%\his_icon.ico"^) Then lnk.IconLocation = "%TARGET_DIR%\his_icon.ico,0"
    echo lnk.Description = "Cai dat va cap nhat Tro Ly Ke Hoach Tong Hop"
    echo lnk.Save
) > "%VBS_LNK%"
"%CSCRIPT_EXE%" //nologo "%VBS_LNK%" >nul 2>&1
del /f /q "%VBS_LNK%" >nul 2>&1

echo [4/4] Mo trinh duyet, copy san "chrome://extensions" va mo thu muc %TARGET_DIR%...
echo|set /p="chrome://extensions"|"%SystemRoot%\System32\clip.exe" >nul 2>&1
if defined BROWSER_EXE (
    start "" "%BROWSER_EXE%"
) else (
    echo [LUU Y] Hay mo Chrome / Coc Coc / Edge thu cong!
)
"%SystemRoot%\explorer.exe" "%TARGET_DIR%"

set "VER_KHTH=?"
for /f "tokens=2 delims=:," %%V in ('findstr /c:"\"version\"" "%TARGET_DIR%\TroLyKeHoachTongHop\manifest.json" 2^>nul') do set "VER_KHTH=%%~V"
set "VER_KHTH=%VER_KHTH: =%"
set "VER_KHTH=%VER_KHTH:"=%"

echo.
echo ====================================================================
echo   HOAN TAT! Da cap nhat TroLyKeHoachTongHop ^(v%VER_KHTH%^) tai:
echo     %TARGET_DIR%\TroLyKeHoachTongHop
echo   Da tao bieu tuong "Cap nhat Tro Ly KHTH" ngoai Desktop!
echo.
echo   * Tren Chrome / Coc Coc / Edge: bam Ctrl+L, Ctrl+V, Enter.
echo   * Cai lan dau: Bat "Developer mode" -^> keo tha thu muc
echo     TroLyKeHoachTongHop vao trang tien ich.
echo   * Cap nhat: Bam nut Reload ^(tai lai^) tren tien ich.
echo ====================================================================
pause
exit /b 0

:VALIDATE_ZIP
if not exist "%~1" exit /b 0
for %%Z in ("%~1") do (
    if %%~zZ LSS 10000 del /f /q "%~1" >nul 2>&1
)
exit /b 0

:FIND_BROWSER_REG
for /f "tokens=2,*" %%A in ('"%REG_EXE%" query "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\%~1" /ve 2^>nul') do (
    if exist "%%~B" set "BROWSER_EXE=%%~B"
)
if not defined BROWSER_EXE (
    for /f "tokens=2,*" %%A in ('"%REG_EXE%" query "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\%~1" /ve 2^>nul') do (
        if exist "%%~B" set "BROWSER_EXE=%%~B"
    )
)
exit /b 0
