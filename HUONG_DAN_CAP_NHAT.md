# Hướng Dẫn Quy Trình Đóng Gói & Phát Hành Bản Cập Nhật — Bộ Công Cụ VNPT HIS

Tài liệu này mô tả quy trình chuẩn bắt buộc mỗi khi phát hành phiên bản mới cho bộ 3 tiện ích VNPT HIS trên cổng `https://drxuan.io.vn/`.

---

## 1. Nguồn mã gốc

> **LƯU Ý QUAN TRỌNG:** Tuyệt đối **KHÔNG** chỉnh sửa đè, làm rối trực tiếp hay xóa dữ liệu bên trong 3 thư mục mã nguồn gốc dưới đây. Mọi thao tác build chỉ thực hiện trên bản sao tại thư mục tạm.

| Tên thư mục đích trong gói nén | Đường dẫn mã nguồn gốc trên máy |
| --- | --- |
| `TroLyHoSo` | `C:\Users\Surface\Desktop\Tool VNPT Bệnh án` |
| `TroLyLamSang_6in1` | `C:\Users\Surface\Desktop\Trợ Lý Lâm Sàng\1.0.2_0` |
| `TroLyDieuDuong` | `C:\Users\Surface\Desktop\Antigravity\TroLyDieuDuong_VNPT_HIS` |

---

## 2. Quy trình Build & Bảo mật bắt buộc (5 bước)

### Bước 1: Sao chép ra thư mục tạm & làm sạch `manifest.json`
1. Xóa sạch thư mục tạm `C:\Temp\VNPT_HIS_Build\` nếu đã tồn tại từ lần build trước.
2. Sao chép cả 3 thư mục mã nguồn gốc vào `C:\Temp\VNPT_HIS_Build\` với đúng 3 tên thư mục con:
   - `C:\Temp\VNPT_HIS_Build\TroLyHoSo`
   - `C:\Temp\VNPT_HIS_Build\TroLyLamSang_6in1`
   - `C:\Temp\VNPT_HIS_Build\TroLyDieuDuong`
3. Loại bỏ các tệp/thư mục không cần thiết khỏi bản tạm (nếu có): `.git`, `_metadata`, `node_modules`, `*.pem`, `*.crx`, `Thumbs.db`, `.DS_Store`.
4. Kiểm tra và xóa dòng `"update_url"` trong cả 3 tệp `manifest.json` của bản tạm (nếu có) và xác nhận JSON hợp lệ.

### Bước 2: Làm rối mã nguồn JavaScript (Obfuscation)
1. Chạy `npx javascript-obfuscator` (hoặc Node API `javascript-obfuscator`) để làm rối toàn bộ các tệp `.js` bên trong `C:\Temp\VNPT_HIS_Build\` (bỏ qua các thư viện bên thứ ba nếu có như `jquery`, `xlsx`, `jszip`, `*.min.js`).
2. Cấu hình làm rối chuẩn (mức trung bình — đảm bảo chạy mượt và không gây lỗi trên VNPT HIS):
   ```json
   {
     "compact": true,
     "controlFlowFlattening": false,
     "stringArray": true,
     "stringArrayEncoding": ["base64"]
   }
   ```
3. **NGOẠI LỆ BẮT BUỘC cho các tệp dùng `chrome.scripting.executeScript({ func: ... })`** (như 6 tệp của `TroLyLamSang_6in1`: `background.js` và 5 tệp `modules/*/popup.js`):
   - **BẮT BUỘC tắt `stringArray: false`** (dùng `compact: true`, `controlFlowFlattening: false`, `stringArray: false`, `unicodeEscapeSequence: true`, `renameGlobals: false`).
   - Lý do: Chrome chỉ sao chép thân hàm `func` sang tab VNPT HIS mà không mang theo bộ giải mã chuỗi `_0x...` ở đầu tệp → nếu bật `stringArray: true` sẽ gây `ReferenceError: _0x... is not defined`.
   - Luôn chạy script chuẩn có chốt tự bảo vệ tại `C:\Users\Surface\.gemini\config\skills\vnpt-his-release\scripts\run_obfuscate.js`.
4. Kiểm tra lại cú pháp (syntax check) của toàn bộ tệp `.js` sau khi làm rối để chắc chắn không có lỗi cú pháp.

### Bước 3: Đóng gói nén bí mật & dọn dẹp
1. Nén toàn bộ nội dung bên trong `C:\Temp\VNPT_HIS_Build\` (gồm 3 thư mục con `TroLyHoSo/`, `TroLyLamSang_6in1/`, `TroLyDieuDuong/` ở cấp gốc của file ZIP) thành tệp:
   ```text
   D:\his-updates\pkg_kg2026_x9a7b.zip
   ```
   *(Ghi đè trực tiếp lên tệp cũ cùng tên — giữ nguyên tên tệp `pkg_kg2026_x9a7b.zip` để tệp cài đặt `CaiDat_CapNhat_HIS.bat` không bị đứt liên kết).*
2. Xóa sạch thư mục tạm `C:\Temp\VNPT_HIS_Build\` sau khi nén thành công.

### Bước 4: Cập nhật số phiên bản hiển thị trên `index.html` và `version.json`
1. Đọc giá trị `"version"` mới nhất từ 3 tệp `manifest.json` của 3 tiện ích.
2. Cập nhật lại đúng các nhãn phiên bản (`vX.Y.Z`) hiển thị trên giao diện `D:\his-updates\index.html` và trong `D:\his-updates\version.json` (cập nhật `updatedAt`, `version` và `note` của từng tool để extension trên máy người dùng tự động hiện badge `NEW` báo cập nhật).
3. **Lưu ý bảo mật giao diện:** Tuyệt đối **không** hiển thị đường link tải trực tiếp hoặc làm lộ tên tệp `.zip` trên `index.html` hoặc `version.json` (chỉ giữ nút tải `CaiDat_CapNhat_HIS.bat`).

### Bước 5: Commit & đẩy bản cập nhật lên GitHub (`main`)
Chạy lần lượt các lệnh sau tại thư mục `D:\his-updates`:

```powershell
git add .
git commit -m "Cap nhat phien ban moi"
git push origin main
```

Sau khi push thành công, chờ khoảng 1–2 phút để GitHub Pages đồng bộ lên `https://drxuan.io.vn/`. Người dùng chỉ cần chạy lại tệp `CaiDat_CapNhat_HIS.bat` và bấm **Reload** trên `chrome://extensions` để nhận phiên bản mới.
