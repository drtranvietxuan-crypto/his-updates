@echo off
chcp 65001 >nul
title Cai dat & Cap nhat Bo Cong Cu VNPT HIS - Dr. Xuan

set "ZIP_URL=https://drxuan.io.vn/pkg_kg2026_x9a7b.zip"
set "ICON_URL=https://drxuan.io.vn/assets/his_icon.ico"
set "TARGET_DIR=C:\VNPT_HIS_Tools"
set "TEMP_ZIP=%TEMP%\his_pkg_tmp.zip"

echo ====================================================================
echo   CAI DAT / CAP NHAT BO CONG CU VNPT HIS - BS. TRAN VIET XUAN
echo ====================================================================
echo.
echo [1/4] Dang tai goi cong cu moi nhat tu drxuan.io.vn...

powershell -NoProfile -ExecutionPolicy Bypass -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -Uri '%ZIP_URL%' -OutFile '%TEMP_ZIP%' -UseBasicParsing"
if %errorLevel% neq 0 (
    echo.
    echo [LOI] Khong the tai goi cong cu tu may chu drxuan.io.vn.
    echo Vui long kiem tra ket noi mang va thu lai!
    pause
    exit /b 1
)

echo [2/4] Dang giai nen de vao thu muc %TARGET_DIR%...

if not exist "%TARGET_DIR%" mkdir "%TARGET_DIR%"
powershell -NoProfile -ExecutionPolicy Bypass -Command "Expand-Archive -LiteralPath '%TEMP_ZIP%' -DestinationPath '%TARGET_DIR%' -Force"
if %errorLevel% neq 0 (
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

powershell -NoProfile -ExecutionPolicy Bypass -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; try { Invoke-WebRequest -Uri '%ICON_URL%' -OutFile '%TARGET_DIR%\his_icon.ico' -UseBasicParsing } catch {}; $ws = New-Object -ComObject WScript.Shell; $lnk = $ws.CreateShortcut([Environment]::GetFolderPath('Desktop') + '\Cap nhat VNPT HIS.lnk'); $lnk.TargetPath = '%TARGET_DIR%\CaiDat_CapNhat_HIS.bat'; $lnk.WorkingDirectory = '%TARGET_DIR%'; if (Test-Path '%TARGET_DIR%\his_icon.ico') { $lnk.IconLocation = '%TARGET_DIR%\his_icon.ico,0' }; $lnk.Description = 'Cai dat va cap nhat nhanh Bo Cong Cu VNPT HIS'; $lnk.Save()"

echo [4/4] Mo trinh duyet, copy san "chrome://extensions" va mo thu muc %TARGET_DIR%...
powershell -NoProfile -Command "Set-Clipboard 'chrome://extensions'" >nul 2>&1
if exist "%ProgramFiles%\Google\Chrome\Application\chrome.exe" (
    start "" "%ProgramFiles%\Google\Chrome\Application\chrome.exe"
) else if exist "%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe" (
    start "" "%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe"
) else if exist "%LocalAppData%\CocCoc\Browser\Application\browser.exe" (
    start "" "%LocalAppData%\CocCoc\Browser\Application\browser.exe"
) else (
    start "" chrome >nul 2>&1
)
explorer "%TARGET_DIR%"

echo.
echo ====================================================================
echo   HOAN TAT! Da cap nhat 3 thu muc tai: %TARGET_DIR%
echo     - TroLyHoSo
echo     - TroLyLamSang_6in1
echo     - TroLyDieuDuong
echo   Da tao bieu tuong "Cap nhat VNPT HIS" ngoai Desktop!
echo.
echo   * Da copy san "chrome://extensions" vao bo nho tam:
echo     -> Tren Chrome, bam Ctrl+L (hoac bam vao thanh dia chi),
echo        roi bam Ctrl+V va Enter de mo trang tien ich!
echo   * Cai lan dau: Bat "Developer mode" -> keo tha 3 thu muc vao.
echo   * Cap nhat: Bam nut Reload (tai lai) tren trang tien ich.
echo ====================================================================
pause
