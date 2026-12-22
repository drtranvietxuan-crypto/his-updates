#!/bin/bash
set -e

ZIP_URL="https://drxuan.io.vn/pkg_kg2026_x9a7b.zip?t=$(date +%s)"
TARGET_DIR="$HOME/VNPT_HIS_Tools"
TMP_ZIP="/tmp/his_pkg_tmp.zip"

echo "===================================================================="
echo "  CAI DAT / CAP NHAT BO CONG CU VNPT HIS (macOS) - BS. TRAN VIET XUAN"
echo "  Ho tro: MacBook Intel & Apple Silicon (M1 / M2 / M3 / M4)"
echo "===================================================================="
echo ""
echo "[1/4] Dang tai goi cong cu moi nhat tu drxuan.io.vn..."
rm -f "$TMP_ZIP"
if ! curl -4 -fsSL --connect-timeout 8 --max-time 30 -H "Cache-Control: no-cache" "$ZIP_URL" -o "$TMP_ZIP" 2>/dev/null; then
    curl -4 -fsSLk --connect-timeout 8 --max-time 30 -H "Cache-Control: no-cache" "$ZIP_URL" -o "$TMP_ZIP"
fi

ZIP_SIZE=$(wc -c < "$TMP_ZIP" | tr -d ' ')
if [ -z "$ZIP_SIZE" ] || [ "$ZIP_SIZE" -lt 50000 ]; then
    rm -f "$TMP_ZIP"
    echo "[LOI] Tep tai ve khong hop le. Vui long kiem tra ket noi mang va thu lai!"
    exit 1
fi

echo "[2/4] Dang don sach ban cu va giai nen vao thu muc $TARGET_DIR..."
mkdir -p "$TARGET_DIR"
rm -rf "$TARGET_DIR/TroLyHoSo" "$TARGET_DIR/TroLyLamSang_6in1" "$TARGET_DIR/TroLyDieuDuong"
find "$TARGET_DIR" -maxdepth 1 -name '*\\*' -delete 2>/dev/null || true
unzip -qo "$TMP_ZIP" -d "$TARGET_DIR"
rm -f "$TMP_ZIP"

if [ ! -f "$TARGET_DIR/TroLyHoSo/manifest.json" ]; then
    echo "[LOI] Giai nen khong thanh cong. Vui long thu lai!"
    exit 1
fi

echo "[3/4] Dang tao nut Cap nhat nhanh cho nhung lan sau..."
UPDATER_CMD="#!/bin/bash
curl -fsSL https://drxuan.io.vn/CaiDat_CapNhat_HIS_Mac.sh | bash || curl -fsSLk https://drxuan.io.vn/CaiDat_CapNhat_HIS_Mac.sh | bash
echo ''
read -n 1 -s -r -p 'Nhan phim bat ky de dong cua so nay...'
"
printf "%s" "$UPDATER_CMD" > "$TARGET_DIR/CapNhat_VNPT_HIS.command"
chmod +x "$TARGET_DIR/CapNhat_VNPT_HIS.command" 2>/dev/null || true

if [ -d "$HOME/Desktop" ]; then
    printf "%s" "$UPDATER_CMD" > "$HOME/Desktop/Cap nhat VNPT HIS.command" 2>/dev/null || true
    chmod +x "$HOME/Desktop/Cap nhat VNPT HIS.command" 2>/dev/null || true
fi

echo "[4/4] Mo thu muc $TARGET_DIR va copy san chrome://extensions..."
printf "chrome://extensions" | pbcopy 2>/dev/null || true
open "$TARGET_DIR" 2>/dev/null || true
open -a "Google Chrome" 2>/dev/null || open -a "CocCoc" 2>/dev/null || open -a "Microsoft Edge" 2>/dev/null || true

echo ""
echo "===================================================================="
echo "  HOAN TAT! Da cap nhat 3 thu muc tai: $TARGET_DIR"
echo "    - TroLyHoSo"
echo "    - TroLyLamSang_6in1"
echo "    - TroLyDieuDuong"
echo "  Da tao nut \"Cap nhat VNPT HIS.command\" ngoai Desktop cho lan sau!"
echo ""
echo "  * Da copy san \"chrome://extensions\" vao bo nho tam:"
echo "    -> Tren Chrome / Coc Coc / Edge, bam Cmd+L -> Cmd+V -> Enter!"
echo "  * Cai lan dau: Bat Developer mode -> keo tha 3 thu muc vao Chrome."
echo "  * Cap nhat: Nhap dup \"Cap nhat VNPT HIS.command\" -> bam Reload."
echo "===================================================================="
