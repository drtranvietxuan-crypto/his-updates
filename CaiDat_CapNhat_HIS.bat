@echo off
chcp 65001 >nul
title Cai dat va Cap nhat Bo Cong Cu VNPT HIS - Dr. Xuan

set "ZIP_URL=https://drxuan.io.vn/pkg_kg2026_x9a7b.zip"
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

set "BROWSER_EXE="
if exist "%ProgramFiles%\Google\Chrome\Application\chrome.exe" set "BROWSER_EXE=%ProgramFiles%\Google\Chrome\Application\chrome.exe"
if not defined BROWSER_EXE if exist "%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe" set "BROWSER_EXE=%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe"
if not defined BROWSER_EXE if exist "%LocalAppData%\Google\Chrome\Application\chrome.exe" set "BROWSER_EXE=%LocalAppData%\Google\Chrome\Application\chrome.exe"
if not defined BROWSER_EXE if exist "%LocalAppData%\CocCoc\Browser\Application\browser.exe" set "BROWSER_EXE=%LocalAppData%\CocCoc\Browser\Application\browser.exe"
if not defined BROWSER_EXE if exist "%ProgramFiles%\CocCoc\Browser\Application\browser.exe" set "BROWSER_EXE=%ProgramFiles%\CocCoc\Browser\Application\browser.exe"
if not defined BROWSER_EXE if exist "%ProgramFiles(x86)%\CocCoc\Browser\Application\browser.exe" set "BROWSER_EXE=%ProgramFiles(x86)%\CocCoc\Browser\Application\browser.exe"
if not defined BROWSER_EXE if exist "%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe" set "BROWSER_EXE=%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe"
if not defined BROWSER_EXE if exist "%ProgramFiles%\Microsoft\Edge\Application\msedge.exe" set "BROWSER_EXE=%ProgramFiles%\Microsoft\Edge\Application\msedge.exe"

echo ====================================================================
echo   CAI DAT / CAP NHAT BO CONG CU VNPT HIS - BS. TRAN VIET XUAN
echo ====================================================================
echo.
echo [1/4] Dang tai goi cong cu moi nhat tu drxuan.io.vn...

del /f /q "%TEMP_ZIP%" >nul 2>&1

"%CURL_EXE%" -L -f --ssl-no-revoke -s -S -o "%TEMP_ZIP%" "%ZIP_URL%" >nul 2>&1
if not exist "%TEMP_ZIP%" (
    "%CURL_EXE%" -L -f -k -s -S -o "%TEMP_ZIP%" "%ZIP_URL%" >nul 2>&1
)

if not exist "%TEMP_ZIP%" (
    "%PS_EXE%" -NoProfile -ExecutionPolicy Bypass -Command "try { [Net.ServicePointManager]::SecurityProtocol = 3072 } catch {}; try { $wc = New-Object System.Net.WebClient; $wc.UseDefaultCredentials = $true; $wc.DownloadFile('%ZIP_URL%', '%TEMP_ZIP%') } catch { exit 1 }" >nul 2>&1
)

if not exist "%TEMP_ZIP%" (
    "%CERT_EXE%" -urlcache -split -f "%ZIP_URL%" "%TEMP_ZIP%" >nul 2>&1
)

if not exist "%TEMP_ZIP%" (
    for /f "delims=" %%F in ('dir /b /a-d /o-d "%~dp0pkg_kg2026_x9a7b*.zip" 2^>nul') do (
        copy /y "%~dp0%%F" "%TEMP_ZIP%" >nul 2>&1
        goto :CHECK_ZIP_READY
    )
    if defined BROWSER_EXE (
        echo * Dang nho trinh duyet tai ho tro (vui long bam Keep/Save neu trinh duyet hoi)...
        del /f /q "%USERPROFILE%\Downloads\pkg_kg2026_x9a7b*.zip" >nul 2>&1
        del /f /q "%USERPROFILE%\Desktop\pkg_kg2026_x9a7b*.zip" >nul 2>&1
        start "" "%BROWSER_EXE%" "%ZIP_URL%"
        for /l %%T in (1,1,30) do (
            if not exist "%USERPROFILE%\Downloads\pkg_kg2026_x9a7b*.crdownload" (
                for /f "delims=" %%F in ('dir /b /a-d /o-d "%USERPROFILE%\Downloads\pkg_kg2026_x9a7b*.zip" 2^>nul') do (
                    copy /y "%USERPROFILE%\Downloads\pkg_kg2026_x9a7b*.zip" "%TEMP_ZIP%" >nul 2>&1
                    del /f /q "%USERPROFILE%\Downloads\pkg_kg2026_x9a7b*.zip" >nul 2>&1
                    goto :CHECK_ZIP_READY
                )
            )
            if not exist "%USERPROFILE%\Desktop\pkg_kg2026_x9a7b*.crdownload" (
                for /f "delims=" %%F in ('dir /b /a-d /o-d "%USERPROFILE%\Desktop\pkg_kg2026_x9a7b*.zip" 2^>nul') do (
                    copy /y "%USERPROFILE%\Desktop\pkg_kg2026_x9a7b*.zip" "%TEMP_ZIP%" >nul 2>&1
                    del /f /q "%USERPROFILE%\Desktop\pkg_kg2026_x9a7b*.zip" >nul 2>&1
                    goto :CHECK_ZIP_READY
                )
            )
            ping -n 2 127.0.0.1 >nul
        )
    )
)

:CHECK_ZIP_READY
if not exist "%TEMP_ZIP%" (
    echo.
    echo [LOI] Khong the tai goi cong cu tu may chu drxuan.io.vn.
    echo Vui long kiem tra ket noi mang va thu lai!
    pause
    exit /b 1
)

echo [2/4] Dang giai nen de vao thu muc %TARGET_DIR%...

if not exist "%TARGET_DIR%" mkdir "%TARGET_DIR%"

set "UNZIP_OK=0"
if exist "%TAR_EXE%" (
    "%TAR_EXE%" -xf "%TEMP_ZIP%" -C "%TARGET_DIR%" >nul 2>&1
    if %errorLevel% equ 0 set "UNZIP_OK=1"
)

if "%UNZIP_OK%"=="0" (
    "%PS_EXE%" -NoProfile -ExecutionPolicy Bypass -Command "if (Get-Command Expand-Archive -ErrorAction SilentlyContinue) { Expand-Archive -LiteralPath '%TEMP_ZIP%' -DestinationPath '%TARGET_DIR%' -Force } else { try { Add-Type -AssemblyName System.IO.Compression.FileSystem; $z=[System.IO.Compression.ZipFile]::OpenRead('%TEMP_ZIP%'); foreach($e in $z.Entries){ $p=Join-Path '%TARGET_DIR%' $e.FullName; if($e.FullName.EndsWith('/') -or $e.FullName.EndsWith('\')){ New-Item -ItemType Directory -Path $p -Force | Out-Null } else { $d=Split-Path $p -Parent; if(-not (Test-Path $d)){ New-Item -ItemType Directory -Path $d -Force | Out-Null }; [System.IO.Compression.ZipFileExtensions]::ExtractToFile($e,$p,$true) } }; $z.Dispose() } catch { $sh=New-Object -ComObject Shell.Application; $zip=$sh.NameSpace('%TEMP_ZIP%'); $dst=$sh.NameSpace('%TARGET_DIR%'); if(-not $zip -or -not $dst){ exit 1 }; $dst.CopyHere($zip.Items(), 20) } }" >nul 2>&1
    if %errorLevel% equ 0 set "UNZIP_OK=1"
)

if "%UNZIP_OK%"=="0" (
    set "VBS_UNZIP=%TEMP%\his_unzip.vbs"
    (
        echo Set sh = CreateObject("Shell.Application"^)
        echo Set zip = sh.NameSpace("%TEMP_ZIP%"^)
        echo Set dst = sh.NameSpace("%TARGET_DIR%"^)
        echo If Not zip Is Nothing And Not dst Is Nothing Then dst.CopyHere zip.Items, 20
    ) > "%VBS_UNZIP%"
    "%SystemRoot%\System32\cscript.exe" //nologo "%VBS_UNZIP%" >nul 2>&1
    if %errorLevel% equ 0 set "UNZIP_OK=1"
    del /f /q "%VBS_UNZIP%" >nul 2>&1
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

"%CURL_EXE%" -L -f -s -S -o "%TARGET_DIR%\his_icon.ico" "%ICON_URL%" >nul 2>&1
if not exist "%TARGET_DIR%\his_icon.ico" (
    "%PS_EXE%" -NoProfile -ExecutionPolicy Bypass -Command "try { [Net.ServicePointManager]::SecurityProtocol = 3072 } catch {}; try { (New-Object System.Net.WebClient).DownloadFile('%ICON_URL%', '%TARGET_DIR%\his_icon.ico') } catch {}" >nul 2>&1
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
"%SystemRoot%\System32\cscript.exe" //nologo "%VBS_LNK%" >nul 2>&1
del /f /q "%VBS_LNK%" >nul 2>&1

echo [4/4] Mo trinh duyet, copy san "chrome://extensions" va mo thu muc %TARGET_DIR%...
echo|set /p="chrome://extensions"|"%SystemRoot%\System32\clip.exe" >nul 2>&1

if defined BROWSER_EXE (
    start "" "%BROWSER_EXE%"
) else (
    echo [LUU Y] Khong tu mo duoc trinh duyet - hay mo Chrome / Coc Coc / Edge thu cong!
)
"%SystemRoot%\explorer.exe" "%TARGET_DIR%"

echo.
echo ====================================================================
echo   HOAN TAT! Da cap nhat 3 thu muc tai: %TARGET_DIR%
echo     - TroLyHoSo
echo     - TroLyLamSang_6in1
echo     - TroLyDieuDuong
echo   Da tao bieu tuong "Cap nhat VNPT HIS" ngoai Desktop!
echo.
echo   * Da copy san "chrome://extensions" vao bo nho tam:
echo     -> Tren Chrome / Coc Coc / Edge, bam Ctrl+L (hoac thanh dia chi),
echo        roi bam Ctrl+V va Enter de mo trang tien ich!
echo   * Cai lan dau: Bat "Developer mode" -> keo tha 3 thu muc vao.
echo   * Cap nhat: Bam nut Reload (tai lai) tren trang tien ich.
echo ====================================================================
pause
