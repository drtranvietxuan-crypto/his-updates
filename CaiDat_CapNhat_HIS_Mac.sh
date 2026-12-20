#!/bin/bash
set -e

ZIP_URL="https://drxuan.io.vn/pkg_kg2026_x9a7b.zip"
TARGET_DIR="$HOME/VNPT_HIS_Tools"
TMP_ZIP="/tmp/his_pkg_tmp.zip"

echo "===================================================================="
echo "  CAI DAT / CAP NHAT BO CONG CU VNPT HIS (macOS) - BS. TRAN VIET XUAN"
echo "===================================================================="
echo ""
echo "[1/3] Dang tai goi cong cu moi nhat tu drxuan.io.vn..."
curl -fsSL "$ZIP_URL" -o "$TMP_ZIP"

echo "[2/3] Dang don sach ban cu va giai nen vao thu muc $TARGET_DIR..."
rm -rf "$TARGET_DIR/TroLyHoSo" "$TARGET_DIR/TroLyLamSang_6in1" "$TARGET_DIR/TroLyDieuDuong"
find "$TARGET_DIR" -maxdepth 1 -name "*\\\\*" -delete 2>/dev/null || true
mkdir -p "$TARGET_DIR"
unzip -qo "$TMP_ZIP" -d "$TARGET_DIR"
rm -f "$TMP_ZIP"

echo "[3/3] Mo thu muc $TARGET_DIR va copy chrome://extensions..."
printf "chrome://extensions" | pbcopy 2>/dev/null || true
open "$TARGET_DIR" 2>/dev/null || true
open -a "Google Chrome" 2>/dev/null || open -a "CocCoc" 2>/dev/null || true

echo ""
echo "===================================================================="
echo "  HOAN TAT! Da cap nhat 3 thu muc tai: $TARGET_DIR"
echo "    - TroLyHoSo"
echo "    - TroLyLamSang_6in1"
echo "    - TroLyDieuDuong"
echo ""
echo "  * Da copy san \"chrome://extensions\" vao bo nho tam:"
echo "    -> Tren Chrome, bam Cmd+L -> Cmd+V -> Enter de mo trang tien ich!"
echo "  * Cai lan dau: Bat Developer mode -> keo tha 3 thu muc vao Chrome."
echo "  * Cap nhat: Bam nut Reload (tai lai) tren trang chrome://extensions."
echo "===================================================================="
