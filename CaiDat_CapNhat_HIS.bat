@echo off
chcp 65001 >nul
title Cai dat & Cap nhat Bo Cong Cu VNPT HIS - Dr. Xuan

set "ZIP_URL=https://drxuan.io.vn/VNPT_HIS_Tools.zip"
set "TARGET_DIR=C:\VNPT_HIS_Tools"
set "TEMP_ZIP=%TEMP%\VNPT_HIS_Tools.zip"

echo ====================================================================
echo   CAI DAT / CAP NHAT BO CONG CU VNPT HIS - BS. TRAN VIET XUAN
echo ====================================================================
echo.
echo [1/3] Dang tai goi cong cu moi nhat tu drxuan.io.vn...

powershell -NoProfile -ExecutionPolicy Bypass -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -Uri '%ZIP_URL%' -OutFile '%TEMP_ZIP%' -UseBasicParsing"
if %errorLevel% neq 0 (
    echo.
    echo [LOI] Khong the tai tep tu %ZIP_URL%.
    echo Vui long kiem tra ket noi mang va thu lai!
    pause
    exit /b 1
)

echo [2/3] Dang giai nen de vao thu muc %TARGET_DIR%...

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

echo [3/3] Mo thu muc %TARGET_DIR%...
explorer "%TARGET_DIR%"

echo.
echo ====================================================================
echo   HOAN TAT! Da cap nhat 3 thu muc tai: %TARGET_DIR%
echo     - TroLyHoSo
echo     - TroLyLamSang_6in1
echo     - TroLyDieuDuong
echo.
echo   * Cai lan dau: Mo chrome://extensions -> Bat Developer mode
echo     -> Bam "Load unpacked" va chon lan luot 3 thu muc tren.
echo   * Cap nhat: Mo chrome://extensions -> Bam nut Reload (tai lai).
echo ====================================================================
pause
