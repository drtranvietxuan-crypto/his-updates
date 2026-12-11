@echo off
chcp 65001 >nul
title Cai dat Bo Cong Cu VNPT HIS - Dr. Xuan

net session >nul 2>&1
if %errorLevel% neq 0 (
    echo [LOI] Vui long nhap chuot phai vao file nay va chon "Run as administrator"!
    pause
    exit /b
)

set UPDATE_URL=https://drxuan.io.vn/updates.xml
set ID_HOSO=ooacdefnhhboohechjkfoihcofnojijh
set ID_6IN1=ogiiombbhpplggiomffnacdafmmallpa
set ID_DIEUDUONG=heccbamonglefoeflndnmhbojmmomclk

echo Dang dang ky 3 cong cu VNPT HIS tu may chu drxuan.io.vn...

reg delete "HKLM\SOFTWARE\Policies\Google\Chrome\ExtensionInstallForcelist" /f >nul 2>&1

for %%I in (%ID_HOSO% %ID_6IN1% %ID_DIEUDUONG%) do (
    reg add "HKLM\SOFTWARE\Google\Chrome\Extensions\%%I" /v "update_url" /t REG_SZ /d "%UPDATE_URL%" /f >nul
    reg add "HKLM\SOFTWARE\WOW6432Node\Google\Chrome\Extensions\%%I" /v "update_url" /t REG_SZ /d "%UPDATE_URL%" /f >nul
)

reg add "HKLM\SOFTWARE\Policies\Google\Chrome\ExtensionInstallSources" /v "1" /t REG_SZ /d "https://drxuan.io.vn/*" /f >nul

echo.
echo ====================================================================
echo DANG KY THANH CONG CA 3 CONG CU VNPT HIS!
echo Vui long tat hoan toan Chrome, mo lai va bam "Enable extension".
echo ====================================================================
pause
