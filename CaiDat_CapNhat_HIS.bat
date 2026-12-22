@echo off
chcp 65001 >nul
title Cai dat va Cap nhat Bo Cong Cu VNPT HIS - Dr. Xuan

set "BASE_ZIP_URL=https://drxuan.io.vn/pkg_kg2026_x9a7b.zip"
set "ZIP_URL=%BASE_ZIP_URL%?t=%RANDOM%%RANDOM%"
set "ICON_URL=https://drxuan.io.vn/assets/his_icon.ico"
set "TARGET_DIR=C:\VNPT_HIS_Tools"
set "TEMP_ZIP=%TEMP%\his_pkg_tmp.zip"

set "PS_EXE=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
if not exist "%PS_EXE%" set "PS_EXE=powershell.exe"

set "CURL_EXE=%SystemRoot%\System32\curl.exe"
if not exist "%CURL_EXE%" set "CURL_EXE=curl.exe"

set "CERT_EXE=%SystemRoot%\System32\certutil.exe"
if not exist "%CERT_EXE%" set "CERT_EXE=certutil.exe"

set "TAR_EXE=%SystemRoot%\System32\tar.exe"
set "CSCRIPT_EXE=%SystemRoot%\System32\cscript.exe"
set "REG_EXE=%SystemRoot%\System32\reg.exe"

:: Tim thu muc Downloads va Desktop thuc te (ho tro ca OneDrive va o D:)
set "REAL_DOWNLOADS=%USERPROFILE%\Downloads"
set "REAL_DESKTOP=%USERPROFILE%\Desktop"
for /f "tokens=2,*" %%A in ('"%REG_EXE%" query "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders" /v "{374DE290-123F-4565-9164-39C4925E467B}" 2^>nul') do call set "REAL_DOWNLOADS=%%B"
for /f "tokens=2,*" %%A in ('"%REG_EXE%" query "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders" /v "Desktop" 2^>nul') do call set "REAL_DESKTOP=%%B"

:: Tim trinh duyet Chromium (Chrome / Coc Coc / Edge) tren moi phien ban Windows 32/64-bit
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
echo   CAI DAT / CAP NHAT BO CONG CU VNPT HIS - BS. TRAN VIET XUAN
echo   Ho tro: Windows 7 / 8 / 10 / 11  ^|  Chrome / Coc Coc / Edge
echo ====================================================================
echo.
echo [1/4] Dang tai goi cong cu moi nhat tu drxuan.io.vn...

del /f /q "%TEMP_ZIP%" >nul 2>&1

:: Cach 1: curl (Windows 10/11) ep IPv4 (-4), timeout nhanh 6s, chong cache & vuot tuong lua SSL benh vien
"%CURL_EXE%" -4 -L -f --ssl-no-revoke --connect-timeout 6 --max-time 25 -H "Cache-Control: no-cache" -s -S -o "%TEMP_ZIP%" "%ZIP_URL%" >nul 2>&1
call :VALIDATE_ZIP "%TEMP_ZIP%"
if not exist "%TEMP_ZIP%" (
    "%CURL_EXE%" -4 -L -f -k --connect-timeout 6 --max-time 25 -H "Cache-Control: no-cache" -s -S -o "%TEMP_ZIP%" "%ZIP_URL%" >nul 2>&1
    call :VALIDATE_ZIP "%TEMP_ZIP%"
)

:: Cach 2: PowerShell WebClient (ho tro TLS 1.2 + Proxy mac dinh + bo qua loi SSL noi bo)
if not exist "%TEMP_ZIP%" (
    "%PS_EXE%" -NoProfile -ExecutionPolicy Bypass -Command "try { [Net.ServicePointManager]::SecurityProtocol = 3072 -bor 768 -bor 192 } catch {}; try { [Net.ServicePointManager]::ServerCertificateValidationCallback = { $true } } catch {}; try { $wc = New-Object System.Net.WebClient; $wc.UseDefaultCredentials = $true; $wc.CachePolicy = New-Object System.Net.Cache.RequestCachePolicy([System.Net.Cache.RequestCacheLevel]::NoCacheNoStore); $wc.DownloadFile('%ZIP_URL%', '%TEMP_ZIP%') } catch { exit 1 }" >nul 2>&1
    call :VALIDATE_ZIP "%TEMP_ZIP%"
)

:: Cach 3: certutil (co san tu Windows 7 tro len, xoa cache cu truoc khi tai)
if not exist "%TEMP_ZIP%" (
    "%CERT_EXE%" -urlcache -f -delete "%BASE_ZIP_URL%" >nul 2>&1
    "%CERT_EXE%" -urlcache -split -f "%ZIP_URL%" "%TEMP_ZIP%" >nul 2>&1
    call :VALIDATE_ZIP "%TEMP_ZIP%"
)

:: Cach 4: Nho chinh trinh duyet Chrome/Coc Coc/Edge tai ho (vuot 100% loi Win 7 thieu TLS 1.2)
if not exist "%TEMP_ZIP%" (
    call :GRAB_ZIP_FROM_DIR "%~dp0." 0
)

if not exist "%TEMP_ZIP%" (
    if defined BROWSER_EXE (
        echo * Dang nho trinh duyet tai ho tro ^(vui long bam Keep/Save neu trinh duyet hoi^)...
        del /f /q "%REAL_DOWNLOADS%\pkg_kg2026_x9a7b*.zip" >nul 2>&1
        del /f /q "%USERPROFILE%\Downloads\pkg_kg2026_x9a7b*.zip" >nul 2>&1
        del /f /q "%REAL_DESKTOP%\pkg_kg2026_x9a7b*.zip" >nul 2>&1
        del /f /q "%USERPROFILE%\Desktop\pkg_kg2026_x9a7b*.zip" >nul 2>&1
        start "" "%BROWSER_EXE%" "%ZIP_URL%"
        for /l %%T in (1,1,30) do (
            if not exist "%TEMP_ZIP%" call :GRAB_ZIP_FROM_DIR "%REAL_DOWNLOADS%" 1
            if not exist "%TEMP_ZIP%" call :GRAB_ZIP_FROM_DIR "%USERPROFILE%\Downloads" 1
            if not exist "%TEMP_ZIP%" call :GRAB_ZIP_FROM_DIR "%REAL_DESKTOP%" 1
            if not exist "%TEMP_ZIP%" call :GRAB_ZIP_FROM_DIR "%USERPROFILE%\Desktop" 1
            if not exist "%TEMP_ZIP%" call :GRAB_ZIP_FROM_DIR "%USERPROFILE%\OneDrive\Desktop" 1
            if exist "%TEMP_ZIP%" goto :CHECK_ZIP_READY
            ping -n 2 127.0.0.1 >nul
        )
    )
)

:CHECK_ZIP_READY
if not exist "%TEMP_ZIP%" (
    echo.
    echo [LOI] Khong the tai goi cong cu tu may chu drxuan.io.vn.
    echo * Vui long kiem tra lai ket noi mang, hoac bam Keep/Save neu trinh duyet hoi luu tep!
    pause
    exit /b 1
)

:: Kiem tra quyen ghi C:\VNPT_HIS_Tools; neu bi khoa o C, tu dong chuyen sang %LocalAppData%\VNPT_HIS_Tools
if not exist "%TARGET_DIR%" mkdir "%TARGET_DIR%" >nul 2>&1
echo ok > "%TARGET_DIR%\._write_test.tmp" 2>nul
if exist "%TARGET_DIR%\._write_test.tmp" (
    del /f /q "%TARGET_DIR%\._write_test.tmp" >nul 2>&1
) else (
    set "TARGET_DIR=%LocalAppData%\VNPT_HIS_Tools"
    if not exist "%LocalAppData%\VNPT_HIS_Tools" mkdir "%LocalAppData%\VNPT_HIS_Tools" >nul 2>&1
)

echo [2/4] Dang giai nen de vao thu muc %TARGET_DIR%...

set "UNZIP_OK=0"

:: Cach giai nen 1: tar.exe (nhanh nhat, co san tren Windows 10/11)
if exist "%TAR_EXE%" (
    "%TAR_EXE%" -xf "%TEMP_ZIP%" -C "%TARGET_DIR%" >nul 2>&1
    if not errorlevel 1 set "UNZIP_OK=1"
)

:: Cach giai nen 2: PowerShell Expand-Archive / .NET ZipFile (Windows 7 SP1+ / 8 / 10 / 11)
if "%UNZIP_OK%"=="0" (
    "%PS_EXE%" -NoProfile -ExecutionPolicy Bypass -Command "if (Get-Command Expand-Archive -ErrorAction SilentlyContinue) { Expand-Archive -LiteralPath '%TEMP_ZIP%' -DestinationPath '%TARGET_DIR%' -Force } else { Add-Type -AssemblyName System.IO.Compression.FileSystem; $z=[System.IO.Compression.ZipFile]::OpenRead('%TEMP_ZIP%'); foreach($e in $z.Entries){ if($e.FullName -match '[/\\]$' -and $e.Length -eq 0){ continue }; $p=Join-Path '%TARGET_DIR%' ($e.FullName -replace '/','\'); $d=Split-Path $p -Parent; if(-not (Test-Path $d)){ New-Item -ItemType Directory -Path $d -Force | Out-Null }; [System.IO.Compression.ZipFileExtensions]::ExtractToFile($e,$p,$true) }; $z.Dispose() }" >nul 2>&1
    if not errorlevel 1 set "UNZIP_OK=1"
)

:: Cach giai nen 3: VBScript Shell.Application (chay tren MOI Windows 7/8/10/11 ke ca khong co PowerShell)
if "%UNZIP_OK%"=="0" (
    set "VBS_UNZIP=%TEMP%\his_unzip.vbs"
    (
        echo Set fso = CreateObject("Scripting.FileSystemObject"^)
        echo Set sh = CreateObject("Shell.Application"^)
        echo Set zip = sh.NameSpace("%TEMP_ZIP%"^)
        echo Set dst = sh.NameSpace("%TARGET_DIR%"^)
        echo If Not zip Is Nothing And Not dst Is Nothing Then
        echo     dst.CopyHere zip.Items, 1044
        echo     For i = 1 To 30
        echo         If fso.FileExists("%TARGET_DIR%\TroLyDieuDuong\manifest.json"^) And fso.FileExists("%TARGET_DIR%\TroLyHoSo\manifest.json"^) Then Exit For
        echo         WScript.Sleep 500
        echo     Next
        echo End If
    ) > "%VBS_UNZIP%"
    "%CSCRIPT_EXE%" //nologo "%VBS_UNZIP%" >nul 2>&1
    del /f /q "%VBS_UNZIP%" >nul 2>&1
    if exist "%TARGET_DIR%\TroLyHoSo\manifest.json" set "UNZIP_OK=1"
)

if not exist "%TARGET_DIR%\TroLyHoSo\manifest.json" set "UNZIP_OK=0"

if "%UNZIP_OK%"=="0" (
    echo.
    echo [LOI] Khong the giai nen vao %TARGET_DIR%.
    echo Vui long dong cac file dang mo trong %TARGET_DIR% hoac chay Run as administrator.
    pause
    exit /b 1
)

del /f /q "%TEMP_ZIP%" >nul 2>&1

echo [3/4] Dang tao bieu tuong Cap nhat VNPT HIS ngoai Desktop...

if /i not "%~f0"=="%TARGET_DIR%\CaiDat_CapNhat_HIS.bat" (
    copy /y "%~f0" "%TARGET_DIR%\CaiDat_CapNhat_HIS.bat" >nul 2>&1
)

if not exist "%TARGET_DIR%\his_icon.ico" (
    "%CURL_EXE%" -4 -L -f --ssl-no-revoke --connect-timeout 5 --max-time 12 -s -S -o "%TARGET_DIR%\his_icon.ico" "%ICON_URL%" >nul 2>&1
)
if not exist "%TARGET_DIR%\his_icon.ico" (
    "%CURL_EXE%" -4 -L -f -k --connect-timeout 5 --max-time 12 -s -S -o "%TARGET_DIR%\his_icon.ico" "%ICON_URL%" >nul 2>&1
)
if not exist "%TARGET_DIR%\his_icon.ico" (
    "%PS_EXE%" -NoProfile -ExecutionPolicy Bypass -Command "try { [Net.ServicePointManager]::SecurityProtocol = 3072 } catch {}; try { [Net.ServicePointManager]::ServerCertificateValidationCallback = { $true } } catch {}; try { (New-Object System.Net.WebClient).DownloadFile('%ICON_URL%', '%TARGET_DIR%\his_icon.ico') } catch {}" >nul 2>&1
)

set "VBS_LNK=%TEMP%\his_lnk.vbs"
(
    echo Set ws = CreateObject("WScript.Shell"^)
    echo desk = ws.SpecialFolders("Desktop"^)
    echo Set lnk = ws.CreateShortcut(desk ^& "\Cap nhat VNPT HIS.lnk"^)
    echo lnk.TargetPath = "%TARGET_DIR%\CaiDat_CapNhat_HIS.bat"
    echo lnk.WorkingDirectory = "%TARGET_DIR%"
    echo If CreateObject("Scripting.FileSystemObject"^).FileExists("%TARGET_DIR%\his_icon.ico"^) Then lnk.IconLocation = "%TARGET_DIR%\his_icon.ico,0"
    echo lnk.Description = "Cai dat va cap nhat nhanh Bo Cong Cu VNPT HIS"
    echo lnk.Save
) > "%VBS_LNK%"
"%CSCRIPT_EXE%" //nologo "%VBS_LNK%" >nul 2>&1
del /f /q "%VBS_LNK%" >nul 2>&1

echo [4/4] Mo trinh duyet, copy san "chrome://extensions" va mo thu muc %TARGET_DIR%...
echo|set /p="chrome://extensions"|"%SystemRoot%\System32\clip.exe" >nul 2>&1

if defined BROWSER_EXE (
    start "" "%BROWSER_EXE%"
) else (
    echo [LUU Y] Khong tu mo duoc trinh duyet - hay mo Chrome / Coc Coc / Edge thu cong!
)
"%SystemRoot%\explorer.exe" "%TARGET_DIR%"

set "VER_HOSO=?"
set "VER_LAMSANG=?"
set "VER_DIEUDUONG=?"
for /f "tokens=2 delims=:," %%V in ('findstr /c:"\"version\"" "%TARGET_DIR%\TroLyHoSo\manifest.json" 2^>nul') do set "VER_HOSO=%%~V"
for /f "tokens=2 delims=:," %%V in ('findstr /c:"\"version\"" "%TARGET_DIR%\TroLyLamSang_6in1\manifest.json" 2^>nul') do set "VER_LAMSANG=%%~V"
for /f "tokens=2 delims=:," %%V in ('findstr /c:"\"version\"" "%TARGET_DIR%\TroLyDieuDuong\manifest.json" 2^>nul') do set "VER_DIEUDUONG=%%~V"
set "VER_HOSO=%VER_HOSO: =%"
set "VER_HOSO=%VER_HOSO:"=%"
set "VER_LAMSANG=%VER_LAMSANG: =%"
set "VER_LAMSANG=%VER_LAMSANG:"=%"
set "VER_DIEUDUONG=%VER_DIEUDUONG: =%"
set "VER_DIEUDUONG=%VER_DIEUDUONG:"=%"

echo.
echo ====================================================================
echo   HOAN TAT! Da cap nhat 3 thu muc tai: %TARGET_DIR%
echo     - TroLyHoSo          ^(v%VER_HOSO%^)
echo     - TroLyLamSang_6in1  ^(v%VER_LAMSANG%^)
echo     - TroLyDieuDuong     ^(v%VER_DIEUDUONG%^)
echo   Da tao bieu tuong "Cap nhat VNPT HIS" ngoai Desktop!
echo.
echo   * Da copy san "chrome://extensions" vao bo nho tam:
echo     -^> Tren Chrome / Coc Coc / Edge, bam Ctrl+L ^(hoac thanh dia chi^),
echo        roi bam Ctrl+V va Enter de mo trang tien ich!
echo   * Cai lan dau: Bat "Developer mode" -^> keo tha 3 thu muc vao.
echo   * Cap nhat: Bam nut Reload ^(tai lai^) tren trang tien ich.
echo     ^(Neu van bao NEW: Xoa ban cu trong chrome://extensions roi keo tha
echo      lai tu %TARGET_DIR% de dam bao dung thu muc moi!^)
echo ====================================================================
pause
exit /b 0

:: ---------------- HAM HO TRO ----------------
:VALIDATE_ZIP
if not exist "%~1" exit /b 0
for %%Z in ("%~1") do (
    if %%~zZ LSS 50000 del /f /q "%~1" >nul 2>&1
)
exit /b 0

:GRAB_ZIP_FROM_DIR
set "SEARCH_DIR=%~1"
set "DEL_AFTER=%~2"
if not exist "%SEARCH_DIR%" exit /b 0
if exist "%SEARCH_DIR%\pkg_kg2026_x9a7b*.crdownload" exit /b 0
if exist "%SEARCH_DIR%\pkg_kg2026_x9a7b*.tmp" exit /b 0
for /f "delims=" %%F in ('dir /b /a-d /o-d "%SEARCH_DIR%\pkg_kg2026_x9a7b*.zip" 2^>nul') do (
    copy /y "%SEARCH_DIR%\%%F" "%TEMP_ZIP%" >nul 2>&1
    call :VALIDATE_ZIP "%TEMP_ZIP%"
    if exist "%TEMP_ZIP%" (
        if "%DEL_AFTER%"=="1" del /f /q "%SEARCH_DIR%\%%F" >nul 2>&1
        exit /b 0
    )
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
