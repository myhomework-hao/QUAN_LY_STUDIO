# VIBE STUDIO — Tài liệu vận hành hệ thống

> **Mục đích:** mô tả **code đang chạy thật** trong dự án để sinh viên đọc hiểu, demo và trả lời giảng viên.
> Không phải bản thiết kế mong muốn. Chỗ nào code chưa làm, tài liệu ghi rõ "chưa có".
>
> **Nguồn đối chiếu:** cây thư mục thật (72 file `.php`, 13 `.css`, 7 `.js`), `database/studio.sql` (23 bảng)>
> **Quy ước đọc nhanh:**
> - `file:dòng` là vị trí tham khảo; code sửa thì số dòng có thể lệch, tên hàm thì ổn định hơn.
> - `ND_Ma` = mã **tài khoản**; `NV_Ma` = mã **hồ sơ nhân viên**. Hai loại mã khác nhau, rất dễ lẫn.
> - Mọi khoản tiền là **số nguyên VND**, không dùng số thực để so sánh.

---

## 1. Tổng quan hệ thống

### 1.1. Bài toán

VIBE Studio cho thuê 4 nhóm tài nguyên:

| Nhóm | Bảng con | Ví dụ |
|---|---|---|
| Thiết bị (`thiet_bi`) | `thietbi` | máy ảnh, đèn, tripod |
| Phòng chụp (`phong_chup`) | `phongchup` | phòng nền, studio |
| Trang phục (`trang_phuc`) | `trangphuc`, `dichvu_kichco` | váy cưới, áo dài, Hanbok |
| Phụ kiện (`phu_kien`) | `phukien` | hoa cầm tay, đạo cụ |

Ngoài ra có **gói chụp** (`dich_vu` = gói cưới, `goi_chup` = gói Hanbok) — bản chất là combo trang phục + phòng + nhiều buổi.

Khách chọn dịch vụ → chọn thời gian/size/phòng → giỏ hàng → thanh toán → nhân viên duyệt → nhận đồ → hoàn thành → đánh giá.

### 1.2. Ba khu người dùng

| Khu | Thư mục | Vai trò | Việc chính |
|---|---|---|---|
| Khách hàng | `user/` | `khachhang` + khách vãng lai | Xem dịch vụ, giỏ hàng, đặt thuê, thanh toán, xem/hủy đơn, đánh giá, chat |
| Nhân viên | `vendor/` | `nhanvien` (2 kiểu: nhân viên thường / thợ chụp) | Quản lý dịch vụ, duyệt đơn, hoàn tiền, khóa lịch, chat |
| Quản trị | `admin/` | `admin` | Dashboard, đơn hàng, người dùng, nhân viên, dịch vụ, mã giảm giá, thống kê |

Ngoài ra: `index.php` (trang chủ), `api/` (endpoint JSON cho JS), `assets/` (CSS/JS/ảnh), `includes/` (thành phần dùng chung), `config/` (cấu hình), `services/` (lớp gọi AI).

### 1.3. Công nghệ

- **PHP thuần** (không framework), **MySQL/MariaDB** qua **PDO prepared statement**.
- **HTML/CSS/JS thuần**; FullCalendar 6.1.15 (CDN) cho lịch nhân viên; Font Awesome + Google Fonts (CDN) cho giao diện.
- **AI chatbot** gọi HTTP ra ngoài (Gemini / Groq / OpenRouter) bằng `cURL` thuần, không SDK, không Composer.
- Chạy trên **XAMPP**: Apache + PHP + MySQL. `BASE_URL` khai báo trong `config/app.php`.

### 1.4. Cách chạy

1. Bật Apache + MySQL trong XAMPP.
2. Import `database/studio.sql` vào MySQL (tạo CSDL `STUDIO`).
3. Kiểm tra `config/db.php` trỏ đúng user/password MySQL.
4. Mở `http://localhost/QUAN_LY_STUDIO/`.
5. Muốn dùng chatbot AI: tạo `config/ai.local.php` từ `config/ai.local.example.php` và điền ít nhất một khóa. File này đã nằm trong `.gitignore`, **không commit**.

> Lưu ý môi trường: trên máy này `php` không có trong PATH, phải gọi `C:\xampp\php\php.exe`.

---

## 2. Cây thư mục và vai trò

```text
QUAN_LY_STUDIO/
├─ index.php                Trang chủ
├─ config/
│  ├─ app.php               BASE_URL + múi giờ Asia/Ho_Chi_Minh
│  ├─ auth.php              session, hằng vai trò, kiểm tra quyền, mã nhân viên
│  ├─ db.php                kết nối PDO → biến $conn
│  ├─ ai.php                cấu hình AI (không chứa khóa thật)
│  ├─ ai.local.example.php  mẫu file khóa bí mật
│  └─ .htaccess             chặn truy cập web vào thư mục cấu hình
├─ includes/
│  ├─ header.php, footer.php       layout khách
│  ├─ taikhoanmenu.php             menu tài khoản theo vai trò
│  ├─ security.php                 CSRF, chống đăng nhập sai
│  ├─ cart_helper.php              giỏ hàng, tính tiền, kiểm tồn kho
│  ├─ coupon_helper.php            mã giảm giá
│  ├─ donhang.php                  hằng trạng thái, combo, hoàn tiền
│  ├─ don_vi.php                   chuẩn hóa đơn vị tính
│  ├─ dich_vu.php                  nhãn loại dịch vụ
│  ├─ search.php, search_popup.php tìm kiếm
│  ├─ chat_widget.php              bong bóng chat góc phải
│  ├─ chat_goi_y.php               nhận diện ý định, token sản phẩm/nhân viên
│  ├─ ai_chat.php                  cầu nối AI ↔ CSDL
│  ├─ ai_du_lieu.php               trích dữ liệu thật cho AI
│  ├─ ai_system_prompt.php         "luật" trả lời của AI
│  ├─ dieu-khoan-popup.php         popup điều khoản
│  └─ back_to_top.php              nút lên đầu trang
├─ user/                    khu khách hàng (17 file)
├─ vendor/                  khu nhân viên (8 file)
├─ admin/                   khu quản trị (10 file)
├─ api/                     4 endpoint JSON
├─ services/                6 file lớp AI (AIService + 3 provider)
├─ assets/                  css (13), js (7), images, uploads
├─ database/                studio.sql (chính), csdl.sql, chat.sql (tham khảo)
└─ docs/PROJECT_CHECKLIST.md
```

**Nguyên tắc:** mỗi khu có một file khung riêng — `admin/khung_admin.php`, `vendor/khung_nv.php`, còn khu khách dùng `includes/header.php` + `footer.php`. File khung làm 3 việc: kiểm quyền, nạp hàm dùng chung, vẽ layout.

---

## 3. Kiến trúc nền — một request đi qua đâu?

Ví dụ khách mở `user/services.php`:

```text
Trình duyệt GET /user/services.php
   │
   ├─ config/app.php       đặt múi giờ, định nghĩa BASE_URL
   ├─ config/auth.php      mở session (chỉ file này được session_start)
   ├─ config/db.php        tạo $conn (PDO)
   ├─ includes/dich_vu.php nhãn loại + hàm h()
   ├─ (truy vấn CSDL)      SELECT dichvu + đếm đơn đang chiếm chỗ + điểm đánh giá
   ├─ includes/header.php  in <head>, menu, nút tài khoản
   ├─ nội dung trang
   ├─ includes/footer.php  footer + chat widget + JS
   └─ trình duyệt nhận HTML
```

### 3.1. `config/app.php`

Chỉ 6 dòng: đặt `date_default_timezone_set('Asia/Ho_Chi_Minh')` và định nghĩa `BASE_URL = http://localhost/QUAN_LY_STUDIO/`. Mọi link trong dự án dùng `BASE_URL`, không viết cứng đường dẫn.

### 3.2. `config/auth.php`

- Mở session với cookie `httponly`, `samesite=Lax`, `secure` khi HTTPS.
- Hằng vai trò: `VAI_TRO_ADMIN = 1`, `VAI_TRO_NHAN_VIEN = 2`, `VAI_TRO_KHACH_HANG = 3`.
- `vai_tro_hien_tai()` đọc `$_SESSION['role']` → `'admin' | 'nhanvien' | 'khachhang' | 'guest'`.
- `yeu_cau_dang_nhap()` chuyển khách chưa đăng nhập về `user/login.php?tu=...`.
- `yeu_cau_vai_tro('admin')` trả 403 nếu sai vai trò.
- `ma_nhan_vien_hien_tai($conn)` đổi `ND_Ma` → `NV_Ma` (chỉ khi hồ sơ `nhanvien` đang hoạt động).
- `la_tho_chup_hien_tai($conn)` nhận diện chức vụ "Thợ chụp" (không phân biệt hoa/thường).

> **Điểm dễ sai:** session chỉ lưu `ND_Ma`. Bảng `dondatlich`, `chat_*` dùng `NV_Ma`. Muốn lấy `NV_Ma` phải gọi `ma_nhan_vien_hien_tai()`, không được dùng thẳng `$_SESSION['user_id']`.

### 3.3. `config/db.php`

Tạo `$conn = new PDO(...)` với `ERRMODE_EXCEPTION`, `FETCH_ASSOC`, tắt emulate prepare. Mọi file nạp `db.php` rồi dùng `$conn`.

### 3.4. Layout

- **Khách:** `includes/header.php` in `<head>`, menu TRANG CHỦ / SẢN PHẨM / DỊCH VỤ / CHÍNH SÁCH, ô tài khoản (`taikhoanmenu.php`), icon giỏ hàng kèm tổng số món. `footer.php` in footer, nút back-to-top, chat widget và JS.
- **Nhân viên:** `vendor/khung_nv.php` có `nv_dau($tieu_de, $muc_chon)` / `nv_cuoi()`.
- **Admin:** `admin/khung_admin.php` có `admin_dau($tieu_de, $muc_chon)` / `admin_cuoi()`.

### 3.5. Session và CSRF

- Session do `config/auth.php` quản lý. Không file nào khác gọi `session_start()`.
- `includes/security.php`:
  - `csrf_token()` tạo token 64 ký tự hex, lưu `$_SESSION['csrf']`.
  - `csrf_input()` in input ẩn.
  - `csrf_hop_le($gia_tri = null)` so khớp bằng `hash_equals`; API JSON truyền token trong body.
- **Mọi form POST** đều có CSRF. Nút đăng xuất là form POST, không còn link GET.

### 3.6. CSDL và PDO

- Không nối chuỗi SQL. Mọi truy vấn có dữ liệu người dùng đều dùng `prepare()` + `execute([...])`.
- Các thao tác ghi nhiều bước nằm trong **một transaction**, lỗi thì `rollBack()`.
- Đổi trạng thái đơn dùng mẫu: `UPDATE ... WHERE DDL_Ma = ? AND DDL_TrangThai = <trạng thái cũ>` rồi kiểm `rowCount()`. Hai người bấm cùng lúc chỉ một người thắng.

---

## 4. Phân quyền

### 4.1. Ba vai trò

| Vai trò | `LND_Ma` | Vào bằng | Trang mặc định |
|---|---|---|---|
| Admin | 1 | `user/login.php` | `admin/dashboard.php` |
| Nhân viên | 2 | `user/login.php` | `vendor/my-services.php` |
| Khách hàng | 3 | `user/register.php` / `login.php` | `index.php` |

`trang_chu_theo_vai_tro()` trong `auth.php` quyết định chuyển hướng sau đăng nhập.

### 4.2. Hai kiểu nhân viên

| Kiểu | Nhận biết | Quyền |
|---|---|---|
| Nhân viên thường | `NV_ChucVu` khác "Thợ chụp" | Toàn bộ khu `vendor/` |
| Thợ chụp | `NV_ChucVu = 'Thợ chụp'` | Chỉ xem dịch vụ/đơn được phân công; không thao tác đơn, không sửa dịch vụ |

- Tài khoản nhân viên do **admin** tạo ở `admin/nhan-vien.php`; mã tự sinh tiền tố `NV` (nhân viên) hoặc `TC` (thợ chụp).
- Admin gán thợ chụp vào từng dịch vụ ở `admin/dich-vu.php` (bảng `phancong_tho_chup`).
- Menu nhân viên (`vendor/khung_nv.php:125-140`):
  - Nhân viên thường: **Dịch vụ, Lịch thuê, Khóa lịch, Đơn thuê, Chat**.
  - Thợ chụp: **Gói phụ trách, Lịch thuê, Đơn đảm nhận**.

### 4.3. Kiểm quyền sở hữu

Phân quyền theo vai trò chưa đủ. Khách chỉ được đọc/sửa/hủy **đơn của chính mình**:

```php
WHERE DDL_Ma = ? AND ND_Ma = ? AND DDL_TrangThai = ?
```

Áp dụng ở `user/order-detail.php`, `user/my-orders.php`, `api/chat_api.php` (hội thoại phải có `ND_Ma` của khách).

---

## 5. Luồng khách hàng

### 5.1. Trang chủ `index.php`

- Hero giới thiệu studio.
- Khối "sản phẩm nổi bật": `SELECT ... WHERE DV_DangBan = 1 ORDER BY RAND() LIMIT 4`.
- Các khối giới thiệu dịch vụ, lookbook, liên hệ.
- Nạp `includes/header.php` + `footer.php`; chat widget tự hiện cho khách và khách vãng lai.

### 5.2. Danh sách dịch vụ `user/services.php`

- Lấy toàn bộ `dichvu` (kể cả `DV_DangBan = 0`) để hiển thị nhãn **"Đang bảo trì"** thay vì ẩn — quyết định có chủ ý.
- Tính **tồn kho khả dụng tại thời điểm hiện tại**:

```sql
DV_SoLuong - (SUM(CTD_SoLuong) của đơn 'Chờ duyệt'/'Đã duyệt'
              giao với NOW())
```

- Lấy điểm đánh giá trung bình và số lượt đánh giá từ `danhgia`.
- Nếu hết hàng hoặc dịch vụ đang ẩn → khóa nút "Thuê ngay", hiện lý do.

### 5.3. Trang gói dịch vụ `user/dich-vu.php`

Trang trình bày theo nhóm: váy cưới & concept, gói chụp cưới, Hanbok. Các thẻ trỏ sang `user/service-detail.php?id=...`.

### 5.4. Chi tiết dịch vụ `user/service-detail.php` + `service-detail-view.php`

Đây là trang nặng nhất phía khách:

1. Đọc `dichvu` + bảng con theo loại (`phongchup`, `thietbi`, `trangphuc`, `phukien`).
2. Chọn **thời gian**:
   - `giờ`: chọn từ giờ → đến giờ.
   - `ngày`: chọn ngày nhận → ngày trả.
   - `lượt`: chỉ chọn một mốc thời điểm.
3. Chọn **size** nếu là trang phục:
   - Size lưu dạng chuỗi `"Nữ: M | Nam: L"` trong giỏ, khi kiểm kho tách từng size.
   - Dịch vụ `DV_Ma` 93–100 (Hanbok) bỏ qua kiểm size vì dùng bảng size riêng.
4. Chọn **phòng chụp** kèm theo (nếu có).
5. Với phòng chụp: chọn **bộ phận** (món) muốn dùng; danh sách lấy từ các dòng `DV_MoTaChiTiet`.
6. Hiển thị đánh giá của khách khác.
7. Nút "Đặt thuê" gửi AJAX sang `user/cart.php`; khách chưa đăng nhập nhận JSON để JS hiện câu nhắc đăng nhập (tránh fetch nhận trang login HTML).

Các API hỗ trợ:

| API | Việc |
|---|---|
| `api/kiem_tra_kho.php` | Trả `con_lai` theo thời gian + size + phòng |
| `api/lich-thue-api.php` | Trả sự kiện lịch cho FullCalendar (nhân viên) |

### 5.5. Giỏ hàng `user/cart.php`

- Giỏ lưu trong **`$_SESSION['cart']`**, không dùng bảng `giohang` (bảng này đang trống và không được code đọc).
- Mỗi dòng giỏ lưu: `id`, `qty`, `bat_dau`, `ket_thuc`, `kich_co`, `kich_co_nu`, `kich_co_nam`, `phong_chup_id`, `phong_chup_ten`, `bo_phan`, `trang_phuc_*`.
- `includes/cart_helper.php` làm 3 việc:
  1. `lay_gio_hang($conn)` đọc session, lấy lại giá/tên từ CSDL (không tin giá trong session), tính `so_don_vi`, `subtotal`.
  2. `tinh_so_don_vi()` tính số đơn vị thời gian.
  3. Kiểm tra tồn kho + khóa lịch trước khi cho sang bước thanh toán.
- Giới hạn 20 món/dịch vụ (`SO_LUONG_TOI_DA_MOI_DICH_VU`).
- Thêm/xóa/sửa số lượng đều qua POST có CSRF.
- Có thể nhập mã giảm giá tại đây (lưu `$_SESSION['coupon_code']`).

### 5.6. Thanh toán `user/checkout.php`

Chia 2 bước:

**Bước 1 — nhập thông tin:**

- Họ tên, SĐT, CCCD, địa chỉ người thuê.
- Thông tin ngân hàng **nhận hoàn tiền** (ngân hàng, số TK, chủ TK) — dùng lại 3 cột `DDL_NganHangHoan`, `DDL_SoTKHoan`, `DDL_ChuTKHoan`.
- Ghi chú.
- Chọn phương thức: **Tiền mặt** hoặc **Chuyển khoản QR giả lập**.

**Bước 2 — chốt phiên:**

- Kiểm tra lại toàn bộ giỏ: `kiem_tra_con_cho()`, `kiem_tra_phong_chup()`, mã giảm giá.
- Lưu **snapshot** vào `$_SESSION['pending_checkout']`: token ngẫu nhiên, danh sách món, totals, coupon, thông tin người thuê, phương thức, `la_dat_coc`, `so_tien_can_thu`.
- Chuyển sang `user/thanh-toan.php`.

**Quy tắc tiền:**

| Phương thức | Khách trả ngay | Ưu đãi |
|---|---|---|
| Tiền mặt | **25%** tổng đơn | Không |
| QR giả lập | **100%** tổng đơn | Giảm thêm **5%** trên số sau mã giảm giá |

### 5.7. Ba trang thanh toán

```text
checkout.php  →  thanh-toan.php  →  xac-nhan-thanh-toan.php  →  thanh-toan-thanh-cong.php
 (nhập info)      (hiện QR/số tiền)   (POST xác nhận, TẠO ĐƠN)      (thông báo)
```

- `user/thanh-toan.php`: đọc `pending_checkout`, hiện số tiền, mã QR giả lập từ `api.qrserver.com` (nội dung QR là link xác nhận) và nút sang bước xác nhận.
- `user/xac-nhan-thanh-toan.php`: **nơi duy nhất tạo đơn**. Toàn bộ nằm trong một transaction:
  1. Kiểm token phiên (`hash_equals`).
  2. Kiểm CSRF.
  3. Đối chiếu số tiền khách nhập với `so_tien_can_thu`.
  4. **Kiểm lại** tồn kho, phòng, size, bộ phận phòng, mã giảm giá — vì từ lúc checkout đến lúc bấm xác nhận có thể đã có người khác đặt.
  5. `INSERT dondatlich` (trạng thái `Chờ duyệt`).
  6. `INSERT chitietdon` từng món + `INSERT chitietdon_bophan` cho phòng chụp.
  7. `INSERT thanhtoan` một dòng:
     - Tiền mặt: `TT_Loai = 'Đặt cọc'`, số tiền = 25%, trạng thái `Thành công`.
     - QR: `TT_Loai = 'Thanh toán đủ'`, số tiền = 100% − 5%, trạng thái `Thành công`.
  8. Nếu có mã giảm giá: `tang_luot_dung_ma()` trong cùng transaction.
  9. `commit()`, xóa `pending_checkout`, `cart`, `coupon_code`, chuyển sang trang thành công.
- `user/thanh-toan-thanh-cong.php`: đọc `$_SESSION['dat_hang_ket_qua']`, hiện mã đơn, số tiền đã thu, nhắc chờ nhân viên duyệt.

### 5.8. Đơn của tôi `user/my-orders.php` + chi tiết `user/order-detail.php`

- Danh sách đơn của đúng khách, lọc theo trạng thái.
- Chi tiết đơn hiện: món, thời gian, tiền, thanh toán, trạng thái hoàn tiền, lý do hủy/từ chối.
- Khách được **hủy khi đơn còn `Chờ duyệt`**:
  ```sql
  UPDATE dondatlich SET DDL_TrangThai = 'Đã hủy', ...
  WHERE DDL_Ma = ? AND ND_Ma = ? AND DDL_TrangThai = 'Chờ duyệt'
  ```
  Nếu hủy được và đã có tiền thu → gọi `phat_sinh_cho_hoan_tien()` để tính mức hoàn theo chính sách 48h/24h.
- Khách **đánh giá** khi đơn `Hoàn thành`:
  - Phải là chủ đơn.
  - `DV_Ma` phải có trong đơn.
  - Mỗi cặp `(DDL_Ma, DV_Ma)` chỉ một lần (ràng buộc UNIQUE).
  - 1–5 sao, nội dung tùy chọn.

### 5.9. Hồ sơ `user/profile.php`

- Xem/sửa tên, giới tính, ngày sinh, SĐT.
- Đổi mật khẩu (dùng `password_hash` / `password_verify`).
- Xem thống kê cá nhân: số đơn, tổng chi tiêu, số đánh giá.
- Có hàm `gia_tri()`, `lay_nhieu()`, `lay_mot()` trùng tên với hai khung admin/vendor (xem mục 13).

### 5.10. Đăng ký / đăng nhập / đăng xuất

- `user/register.php`: chỉ tạo **khách hàng** (`LND_Ma = 3`), kiểm email trùng, băm mật khẩu bằng `password_hash`.
- `user/login.php`:
  - Chặn nếu email hoặc IP đã sai quá ngưỡng trong 15 phút (`dangnhap_thatbai`).
  - `password_verify`; sai thì ghi một dòng vào `dangnhap_thatbai`.
  - Đúng thì xóa lịch sử sai, ghi session `user_id`, `user_name`, `user_email`, `role`.
  - Chuyển hướng theo vai trò.
- `user/logout.php`: chỉ nhận POST + CSRF; xóa session, xóa cookie, `session_destroy`.

---

## 6. Cách tính tiền

Thứ tự tính trong code (theo `user/xac-nhan-thanh-toan.php` và `user/checkout.php`):

```text
subtotal = Σ (đơn giá × số đơn vị thời gian × số lượng)
        ↓
− giảm combo (5% hoặc 10%)
        ↓
− mã giảm giá
        ↓
− giảm thuê dài hạn
        ↓
= tổng đơn
        ↓
QR: −5% nữa  |  Tiền mặt: thu 25% (cọc), ghi nợ 75%
```

### 6.1. Số đơn vị thời gian — `tinh_so_don_vi()`

| Đơn vị | Cách tính | Ví dụ |
|---|---|---|
| `giờ` | `ceil(số giây / 3600)`, tối thiểu 1 | 8:00 → 11:00 = 3 giờ |
| `ngày` | `ceil(số giây / 86400)`, tối thiểu 1 | 12 giờ = 1 ngày; 25 giờ = 2 ngày |
| `lượt` | luôn = 1 | chụp 1 lượt |
| `bộ` | luôn = 1 | thuê 1 bộ |

- Gói `dich_vu` và `goi_chup` bị **ép sang đơn vị `ngày`** ngay trong giỏ (`cart_helper.php:73-77`), dù CSDL cũ lưu `giờ`.
- `lượt` được mở rộng thành khung **1 giờ** khi kiểm tra lịch (`THOI_LUONG_LUOT_GIAY = 3600`) để vẫn phát hiện trùng giờ.
- Hàm `chuan_hoa_don_vi()` trong `includes/don_vi.php` đổi cả `"giờ"` và `"gio"` về cùng một mã. Mọi nơi so sánh đơn vị phải đi qua hàm này.

### 6.2. Combo — `tinh_giam_combo()`

| Combo | Điều kiện | Giảm |
|---|---|---|
| Trang phục + phòng chụp | Giỏ có cả `trang_phuc` và `phong_chup` (trang phục đặt lẻ, không kèm phòng) | **5%** trên tiền hai nhóm |
| Thiết bị + phụ kiện | Giỏ có cả `thiet_bi` và `phu_kien` | **10%** trên tiền hai nhóm |

Áo dài đặt từ trang **dịch vụ** có kèm phòng (`phong_chup_id > 0`) không được tính combo trang phục + studio, vì bản chất đã là gói.

### 6.3. Giảm thuê dài hạn — `giam_thue_dai_han()`

| Nhóm | Công thức | Ghi chú |
|---|---|---|
| Gói `dich_vu`, `goi_chup`, áo dài kèm phòng | `min(10, (số đơn vị − 1) × 3)%` | ngày 2: 3%, ngày 3: 6%, ngày 4: 9%, từ ngày 5: 10% |
| `thiet_bi` | `min(10, số đơn vị)%` | 3 giờ = 3% |
| `phong_chup` | `min(10, 3 + số đơn vị)%` | 1 giờ = 4% |
| `phu_kien` | `min(10, số đơn vị)%` | |
| `trang_phuc` lẻ | `min(10, 3 + số đơn vị)%` | |

Chỉ áp khi `so_don_vi >= 2`.

### 6.4. Mã giảm giá — `includes/coupon_helper.php`

- Bảng `ma_giam_gia`: `MG_Code` duy nhất, `MG_Loai` = `percent` hoặc `fixed`, `MG_GiaTri`, `MG_DonToiThieu`, `MG_GiamToiDa`, `MG_SoLuong` (**0 = không giới hạn**), `MG_DaDung`, thời gian hiệu lực, `MG_DangHoatDong`.
- `kiem_tra_ma_giam_gia($conn, $code, $subtotal)` kiểm:
  1. Mã tồn tại.
  2. Đang hoạt động.
  3. Trong khoảng ngày.
  4. Đơn đủ tối thiểu.
  5. Còn lượt (`MG_SoLuong = 0` hoặc `MG_DaDung < MG_SoLuong`).
- `tang_luot_dung_ma()` dùng UPDATE có điều kiện + `rowCount()` để hai người dùng cùng lúc không vượt lượt.
- `tra_luot_dung_ma()` có định nghĩa nhưng hiện **chưa được gọi**; việc trả lượt đang làm trực tiếp trong `phat_sinh_cho_hoan_tien()`.
- `DDL_MaGiamGia` lưu **chuỗi mã** (ví dụ `VIBE10`), không phải khóa ngoại.

### 6.5. Cọc 25% và QR giảm 5%

- **Tiền mặt:** khách đặt cọc 25% tổng đơn. `DDL_TienCoc` lưu số đã cọc; `thanhtoan` ghi một dòng `Đặt cọc`.
- **QR giả lập:** khách trả 100%, được giảm 5% trên số sau mã. `thanhtoan` ghi `Thanh toán đủ`.
- `DDL_TongTien` luôn lưu **tổng đơn đầy đủ** (trước khi trừ 5% QR), không phải số vừa thu.


### 6.6. Hoàn tiền — `includes/donhang.php`

`tinh_muc_hoan_tien($conn, $ma_don, $do_studio_huy)`:

| Tình huống | Mức hoàn |
|---|---|
| Khách hủy trước **≥ 48 giờ** so với giờ bắt đầu thuê sớm nhất | **100%** số đã thu |
| Khách hủy từ **24 đến dưới 48 giờ** | **50%** |
| Khách hủy **dưới 24 giờ** | **0%** |
| Studio từ chối/hủy (`do_studio_huy = true`) | **100%** |

- Số đã thu = tổng `thanhtoan` trạng thái `Thành công`, **trừ** dòng `Hoàn tiền`.
- `phat_sinh_cho_hoan_tien()`:
  - Khóa dòng đơn `FOR UPDATE`.
  - Nếu đã `Chờ hoàn tiền` / `Đã hoàn tiền` → không làm lại.
  - Tính mức hoàn, ghi `DDL_TrangThaiHoanTien = 'Chờ hoàn tiền'`, `DDL_SoTienHoan`.
  - **Trả 1 lượt mã giảm giá** nếu đơn có dùng mã.
- Nhân viên xác nhận ở `vendor/hoan-tien.php`: nhập số tiền (không vượt số đã thu), ghi `thanhtoan` loại `Hoàn tiền`, trạng thái `Thành công`.

### 6.7. Ví dụ tính đầy đủ

Giỏ: máy ảnh 300.000đ/giờ thuê 3 giờ + phụ kiện 100.000đ/ngày thuê 3 giờ, mã `VIBE10` giảm 10%, thanh toán QR.

```text
Máy ảnh:  300.000 × 3 giờ            = 900.000
Phụ kiện: 100.000 × 1 ngày (ceil)    = 100.000
subtotal                             = 1.000.000
Combo thiết bị + phụ kiện 10%        = −100.000
Sau combo                            =   900.000
Mã VIBE10 10%                        =  −90.000
Giảm dài hạn: máy ảnh 3% × 900.000   =  −27.000
Tổng đơn                             =   783.000
QR giảm 5%                           =  −39.150
Khách trả                            =   743.850
```

Nếu chọn tiền mặt: khách cọc `783.000 × 25% = 195.750`, phần còn lại 587.250.

---

## 7. Vòng đời đơn và tồn kho

### 7.1. Trạng thái đơn

```mermaid
stateDiagram-v2
    [*] --> ChoDuyet: Khách đặt / thanh toán
    ChoDuyet --> DaDuyet: Nhân viên duyệt
    ChoDuyet --> TuChoi: Nhân viên từ chối
    ChoDuyet --> DaHuy: Khách hủy
    DaDuyet --> HoanThanh: Nhân viên hoàn thành
    DaDuyet --> DaHuy: Nhân viên hủy
    TuChoi --> [*]
    DaHuy --> [*]
    HoanThanh --> [*]
```

- Hằng chuỗi nằm trong `includes/donhang.php`: `TRANG_THAI_CHO_DUYET`, `TRANG_THAI_DA_DUYET`, `TRANG_THAI_TU_CHOI`, `TRANG_THAI_DA_HUY`, `TRANG_THAI_HOAN_THANH`.
- Ba trạng thái cuối **không sửa lại**.
- Mọi lần đổi trạng thái đều có điều kiện trạng thái cũ trong `UPDATE` + kiểm `rowCount()`.

### 7.2. Ai được làm gì

| Thao tác | Ai | Điều kiện | Ghi thêm |
|---|---|---|---|
| Duyệt | Nhân viên | `Chờ duyệt` | `NV_Ma`, `DDL_ThoiDiemXuLy` |
| Từ chối | Nhân viên | `Chờ duyệt` | `NV_Ma`, lý do, `DDL_ThoiDiemXuLy`, phát sinh hoàn tiền 100% nếu đã thu |
| Hủy | Khách | `Chờ duyệt`, đúng chủ đơn | `DDL_ThoiDiemHuy`, `DDL_LyDoHuy`, hoàn theo 48h/24h |
| Hủy | Nhân viên | `Đã duyệt` | `DDL_ThoiDiemHuy`, lý do, hoàn 100% |
| Hoàn thành | Nhân viên | `Đã duyệt` và đã tới giờ bắt đầu thuê | `NV_MaHoanThanh`, `DDL_ThoiDiemHoanThanh`; thanh toán `Chờ` → `Thành công` |
| Hoàn tiền | Nhân viên | `Chờ hoàn tiền` | `DDL_TrangThaiHoanTien = 'Đã hoàn tiền'`, ghi `thanhtoan` |

### 7.3. Tồn kho và chống trùng lịch — `kiem_tra_con_cho()`

- Studio **không phải** "một dịch vụ một đơn": thiết bị/trang phục/phụ kiện có nhiều cái (`DV_SoLuong`), phòng chụp thường `DV_SoLuong = 1` nên tự loại nhau.
- Đơn đang chiếm chỗ: `Chờ duyệt` và `Đã duyệt`. `Đã hủy`, `Đã từ chối`, `Hoàn thành` không chặn đặt mới.
- Hai khoảng giao nhau khi: `bat_dau_moi < ket_thuc_cu AND ket_thuc_moi > bat_dau_cu`. Đơn nối tiếp (hết giờ này vào đúng giờ kia) **không** tính trùng.
- Trang phục có size: kiểm theo `dichvu_kichco.DVK_SoLuong` của đúng `(DV_Ma, size)`, không theo `DV_SoLuong`.
- Phòng chụp: `kiem_tra_phong_chup()` đếm cả phòng đặt trực tiếp và phòng đặt kèm trong gói (nhận diện qua `DDL_GhiChu LIKE '%Phòng chụp: <tên>%'`).
- Cả hai hàm đều khóa dòng dịch vụ `FOR UPDATE` trước khi đếm.
- Khi **duyệt**, nhân viên gọi lại `kiem_tra_con_cho(..., $ma_don_bo_qua = $ma_don)` để không đếm chính đơn đang duyệt hai lần.

### 7.4. Khóa lịch

- `vendor/khoa-lich.php` ghi bảng `lichthue` với `LT_TrangThai = 'khóa'`.
- `kiem_tra_con_cho()` đọc bảng này và chặn nếu khung giờ giao với khóa:
  ```sql
  SELECT COUNT(*) FROM lichthue
  WHERE DV_Ma = ? AND LT_TrangThai = 'khóa'
    AND LT_BatDau < ? AND LT_KetThuc > ?
  ```
- Đây là **cách duy nhất** để chặn một khung giờ mà không cần tạo đơn giả.

---

## 8. Khu nhân viên (`vendor/`)

### 8.1. Điều kiện vào

- Mọi trang `vendor/` đi qua `vendor/khung_nv.php`.
- Bắt buộc vai trò `nhanvien`; sau đó lấy hồ sơ hoạt động bằng `ma_nhan_vien_hien_tai()`.
- Không có hồ sơ hoặc hồ sơ bị khóa → 403 "Tài khoản nhân viên của bạn đang bị khóa."

### 8.2. Bản đồ màn hình

| Đường dẫn | Ai dùng | Việc chính |
|---|---|---|
| `my-services.php` | Cả hai (nội dung khác) | Xem dịch vụ, số liệu nhanh, báo cáo hư hỏng |
| `dich-vu-form.php?id=...` | Nhân viên thường | Sửa mô tả + số lượng dịch vụ |
| `vendor-orders.php` | Cả hai | Duyệt / từ chối / hủy / hoàn thành đơn |
| `hoan-tien.php?ma=...` | Nhân viên thường | Xác nhận hoàn tiền |
| `lich-thue.php` | Cả hai | Xem lịch tháng/tuần |
| `khoa-lich.php` | Nhân viên thường | Khóa khung giờ dịch vụ |
| `chat.php` | Nhân viên thường | Nhận/trả lời chat khách |
| `api/lich-thue-api.php` | Trang lịch gọi | Dữ liệu FullCalendar |
| `api/chat_nv_api.php` | Trang chat gọi | Danh sách, lịch sử, nhận, gửi, đóng |

### 8.3. Một ca làm việc điển hình

```text
Đăng nhập
   ├─(1) "Dịch vụ": xem đơn chờ, đơn sắp tới
   │        └─ máy ảnh hỏng → "Báo cáo hư hỏng"
   ├─(2) "Đơn thuê": lọc "Chờ duyệt"
   │        ├─ đủ hàng → "Duyệt"
   │        ├─ hết hàng/sai info → "Từ chối" + lý do
   │        └─ mở "Chi tiết"
   ├─(3) Khách nhận/trả đồ → đơn "Đã duyệt" tới giờ → "Hoàn thành"
   ├─(4) Đơn bị từ chối/hủy đã thu tiền → "Xử lý hoàn tiền"
   ├─(5) Thiết bị bảo trì → "Khóa lịch"
   └─(6) Khách nhắn chat → "Chat" → "Nhận hỗ trợ" → trả lời → "Đóng"
```

### 8.4. `my-services.php` — bảng điều khiển dịch vụ

**(a) Bốn thẻ số liệu**

| Thẻ | Nhân viên thường | Thợ chụp |
|---|---|---|
| Đơn chờ duyệt | Tất cả đơn `Chờ duyệt` | Đơn thuộc dịch vụ mình phụ trách |
| Đơn đã duyệt sắp tới | `Đã duyệt` có `CTD_KetThuc >= now` | Tương tự, chỉ đơn được phân công |
| Đơn bạn đã xử lý | `NV_Ma` hoặc `NV_MaHoanThanh` = mình | Tổng đơn thuộc dịch vụ mình phụ trách |
| Dịch vụ đang hiển thị | `DV_DangBan = 1` / tổng | Dịch vụ được phân công đang bán / tổng được phân công |

**(b) Form báo cáo hư hỏng**

- Chọn dịch vụ, nhập mô tả ≤ 2.000 ký tự.
- Phòng chụp phải chọn "bộ phận" bị hư; danh sách tách từ `DV_MoTaChiTiet`. Server kiểm bộ phận gửi lên nằm đúng trong danh sách.
- Ghi `baocao_huhong`, mỗi bộ phận một dòng.
- Nếu phòng có **hơn 2 bộ phận khác nhau chưa xử lý** → tự đặt `DV_DangBan = 0` để khách không đặt được.
- Toàn bộ trong transaction, khóa dòng phòng `FOR UPDATE`.

**(c) Danh sách dịch vụ**

- Lọc tên/loại/trạng thái; phân trang 10 dòng.
- Nhân viên thường thấy mọi dịch vụ; thợ chụp chỉ thấy dịch vụ được phân công.
- Chỉ nhân viên thường thấy nút "Sửa". Không có nút thêm dịch vụ (việc của admin).

### 8.5. `dich-vu-form.php` — sửa dịch vụ

- Chặn thợ chụp.
- Bắt buộc `id`; nhánh "thêm mới" trong code **không đi tới được** (thiếu id là chuyển hướng ngay).
- Server **ép lại** tên, loại, giá, đơn vị, thuộc tính, trạng thái từ DB; các ô này bị `disabled`.
- Nhân viên thực sự chỉ sửa: mô tả ngắn, mô tả chi tiết, số lượng cho thuê.

### 8.6. `vendor-orders.php` — trái tim khu nhân viên

**Ai thấy đơn nào**

- Nhân viên thường: tất cả đơn.
- Thợ chụp: chỉ đơn có ít nhất một dịch vụ được phân công (EXISTS `phancong_tho_chup`).
- Tìm theo mã/tên/email; lọc trạng thái; phân trang 10; đơn `Chờ duyệt` xếp trước.

**Bốn thao tác**

| Thao tác | Điều kiện | Code làm gì |
|---|---|---|
| **Duyệt** | `Chờ duyệt` | Transaction → kiểm lại kho từng món (đúng size, bỏ qua chính đơn) → `UPDATE ... WHERE DDL_TrangThai = 'Chờ duyệt'` → ghi `NV_Ma`, `DDL_ThoiDiemXuLy` → `rowCount()` |
| **Từ chối** | `Chờ duyệt` | Bắt buộc lý do ≤ 255 → `Đã từ chối` → `phat_sinh_cho_hoan_tien(..., true)` hoàn 100% nếu đã thu |
| **Hủy** | `Đã duyệt` | Bắt buộc lý do → `Đã hủy`, ghi `DDL_ThoiDiemHuy` → hoàn 100% |
| **Hoàn thành** | `Đã duyệt` + đã tới giờ bắt đầu | `Hoàn thành`, ghi `NV_MaHoanThanh`, `DDL_ThoiDiemHoanThanh`; `thanhtoan` `Chờ` → `Thành công` |

Điểm đáng chú ý:

- Duyệt lại kiểm kho ngay trong transaction → chặn trường hợp đơn khác chen vào giữa lúc đặt và lúc duyệt.
- Điều kiện trạng thái nằm trong `UPDATE`, không kiểm bằng PHP rồi mới UPDATE.
- Hoàn thành kiểm `MIN(CTD_BatDau) > now` để chặn hoàn thành trước giờ thuê.
- Đơn đã thu tiền mà bị từ chối/hủy → `Chờ hoàn tiền`; nút "Xử lý hoàn tiền" xuất hiện.
- Nút "Chi tiết" mở `user/order-detail.php?id=...`; trang này cho admin/nhân viên xem mọi đơn.
- Thợ chụp bị chặn mọi POST và không thấy nút thao tác.

### 8.7. `hoan-tien.php` — xác nhận hoàn tiền

- Chỉ xử lý đơn `Chờ hoàn tiền`; ngoài ra form bị khóa và báo lý do.
- Hiện: tổng đã thu (chỉ giao dịch `Thành công`, trừ `Hoàn tiền`), thời điểm hủy, giờ bắt đầu thuê, mức hoàn gợi ý.
- Nhân viên được sửa số tiền nhưng **không vượt quá số đã thu**.
- Kiểm ngân hàng, số TK 4–30 ký tự chữ/số, chủ TK ≤ 100 ký tự.
- Khi xác nhận, trong một transaction:
  1. `UPDATE dondatlich ... WHERE DDL_TrangThaiHoanTien = 'Chờ hoàn tiền'` + `rowCount()`.
  2. `INSERT thanhtoan` loại `Hoàn tiền`, trạng thái `Thành công`.
- Sinh QR VietQR từ `img.vietqr.io`; mất mạng vẫn có thông tin chuyển khoản dạng chữ.

### 8.8. `lich-thue.php` + `api/lich-thue-api.php`

- FullCalendar 6.1.15 (CDN), nút In lịch, lọc loại dịch vụ và trạng thái.
- API chỉ cho `nhanvien`; lấy chi tiết đơn giao với khoảng đang xem:
  `CTD_BatDau < end AND CTD_KetThuc > start`.
- Luôn loại `Đã từ chối`, `Đã hủy`.
- Màu: `Chờ duyệt` vàng đồng, `Đã duyệt` nâu, `Đang thuê` xanh, còn lại xám.
- Bấm sự kiện chỉ xem chi tiết, **không sửa từ lịch**.

### 8.9. `khoa-lich.php`

- Thêm dòng `lichthue` với `LT_TrangThai = 'khóa'`.
- Xóa bằng `DELETE ... WHERE LT_TrangThai = 'khóa'` (xóa cứng).
- Kiểm: dịch vụ tồn tại + đang bán; thời gian hợp lệ, kết thúc sau bắt đầu.
- Tác dụng thật: `kiem_tra_con_cho()` chặn khách đặt trùng khung giờ.
- Chưa kiểm chồng lấn, chưa chặn ngày quá khứ (xem mục 13).

### 8.10. `chat.php` + `api/chat_nv_api.php`

**Giao diện**

- 4 tab: Chờ / Đang hỗ trợ / Chatbot / Đã đóng.
- Danh sách có số tin chưa đọc và tên nhân viên đang phụ trách.
- Bong bóng theo người gửi: khách / nhân viên / bot.
- Tự làm mới: danh sách 6 giây, nội dung 3 giây.

**API**

- Chỉ POST, JSON, đăng nhập nhân viên, CSRF trong body.
- `list`: tối đa 50 hội thoại theo trạng thái, kèm số chưa đọc.
- `history`: tin mới sau `after_id`, đánh dấu tin khách đã đọc.
- `nhan`: nhận hỗ trợ; nếu đang do người khác giữ thì phải "Tiếp quản" (có xác nhận `force`), ghi tin bot "Nhân viên ... đã tham gia".
- `gui`: chỉ gửi khi hội thoại `cho_nhan_vien` / `dang_ho_tro` do **chính mình** phụ trách.
- `dong`: `da_dong`, ghi `CHT_NgayDong`, gửi tin kết thúc.

**Luồng trạng thái**

```text
dang_mo (chat với AI)
   │ khách yêu cầu gặp nhân viên
   ▼
cho_nhan_vien ──nhân viên nhận──► dang_ho_tro ──đóng──► da_dong
       ▲                              │
       └────── nhân viên khác tiếp quản ┘
```

---

## 9. Khu quản trị (`admin/`)

Menu (`admin/khung_admin.php:133-141`): **Tổng quan, Đơn hàng, Người dùng, Nhân viên, Dịch vụ, Thống kê, Mã giảm giá**.

### 9.1. `dashboard.php` — tổng quan

- 4 thẻ: đơn chờ duyệt, doanh thu tháng này, khách mới 30 ngày, nhân viên đang làm.
- Biểu đồ cột doanh thu 6 tháng gần nhất.
- Bảng đơn gần đây, thống kê dịch vụ theo loại, lượt đặt 90 ngày.
- Doanh thu luôn tính trên đơn `Hoàn thành` qua `doanh_thu_khoang()`, không đếm `thanhtoan`.

### 9.2. `don-hang.php` — quản lý đơn (chỉ xem)

- Danh sách + lọc + phân trang + xem chi tiết đầy đủ.
- **Không ghi dữ liệu**: mọi thay đổi trạng thái vẫn thuộc `vendor/vendor-orders.php`.
- Chi tiết hiện cả thông tin hoàn tiền và lịch sử thanh toán.

### 9.3. `nguoi-dung.php` — người dùng

- Danh sách khách hàng, tìm kiếm, phân trang.
- Khóa/mở khóa bằng `ND_TrangThai` (0/1), **không DELETE** vì đơn hàng tham chiếu.
- Xem nhanh đơn gần đây của khách; link sang `user/order-detail.php`.

### 9.4. `nhan-vien.php` — nhân viên

- Tạo tài khoản nhân viên: tạo `nguoidung` (`LND_Ma = 2`) + `nhanvien`.
- Mã tự sinh: `NV` cho nhân viên, `TC` cho thợ chụp.
- Khóa/mở khóa hồ sơ bằng `NV_TrangThai`.
- Toàn bộ trong transaction.

### 9.5. `dich-vu.php` + `dich-vu-form.php` — dịch vụ

- Danh sách, lọc, phân trang.
- Thêm/sửa dịch vụ: ghi `dichvu` + bảng con đúng loại (+ `dichvu_kichco` nếu trang phục) trong một transaction.
- Gán thợ chụp vào dịch vụ (`phancong_tho_chup`).
- Xóa: nếu đã có đơn/đánh giá → chỉ `DV_DangBan = 0`; nếu chưa có → xóa cứng cả bảng con.
- Ảnh: form admin chỉ nhập **tên file có sẵn** trong `assets/uploads/`. Hàm upload trong `vendor/dich-vu-form.php` có kiểm MIME, `getimagesize`, giới hạn dung lượng, đổi tên ngẫu nhiên — nhưng ô chọn file đang bị `disabled` nên hiện chưa dùng.

### 9.6. `ma-giam-gia.php` — mã giảm giá

- Xem, thêm, sửa, bật/tắt. **Không có nút xóa** vì đơn lưu mã dạng chuỗi, xóa là mất lịch sử đối soát.
- Validate: mã 2–50 ký tự chữ hoa/số/`-_`; `percent` ≤ 100; `fixed` ≤ 10 tỷ; đơn tối thiểu ≥ 0; số lượt ≥ 0 (0 = không giới hạn); ngày kết thúc sau ngày bắt đầu.
- Bật/tắt dùng UPDATE có điều kiện trạng thái + `rowCount()`.

### 9.7. `thong-ke.php` — thống kê và xử lý báo cáo hư hỏng

- Doanh thu theo ngày/tháng, top dịch vụ, tỷ lệ hủy.
- Xử lý `baocao_huhong`: chuyển `Đang bảo trì` hoặc `Đã xử lý`.
- Code **không tự mở lại** dịch vụ đã bị khóa; admin phải bật lại `DV_DangBan = 1` thủ công trong Quản lý dịch vụ.
- Transaction + khóa dòng phòng.

### 9.8. `thong-ke-xuat.php` — xuất Excel

- Xuất HTML table dưới dạng `.xls`, mở được bằng Excel, có màu.
- Kiểm ngày hợp lệ trước khi xuất.

---

## 10. Chat AI

### 10.1. Kiến trúc

```text
assets/js/chat.js hoặc chat_widget.js
        │ POST JSON (action, message, csrf, conversation_id)
        ▼
api/chat_api.php
        │ 1. kiểm đăng nhập khách + CSRF + độ dài + chống trùng 4s
        │ 2. lưu tin khách, COMMIT (không giữ transaction khi gọi mạng)
        │ 3. nếu chưa có nhân viên → gọi AI
        ▼
includes/ai_chat.php
        │ dựng ngữ cảnh thật từ CSDL
        ▼
services/AIService.php
        │ thử lần lượt: Gemini → Groq → OpenRouter
        ▼
HTTP API nhà cung cấp
```

### 10.2. Thứ tự nhà cung cấp

- `config/ai.php`: `auto_order = ['gemini', 'groq', 'openrouter']`, `max_attempts = 2`.
- Chỉ provider có khóa mới được gọi. Khóa lấy từ biến môi trường hoặc `config/ai.local.php` (gitignored).
- Mỗi provider là một lớp trong `services/`: `GeminiProvider`, `GroqProvider`, `OpenRouterProvider`, cùng implement `AIProviderInterface`, dùng chung `AIProviderBase`.
- `AIService` gọi **tuần tự**, provider lỗi thì thử provider kế; không gọi song song.

### 10.3. AI được cung cấp dữ liệu gì?

`includes/ai_du_lieu.php` chỉ đọc, không ghi:

| Hàm | Dữ liệu |
|---|---|
| `ai_danh_sach_dich_vu()` | Dịch vụ đang bán: mã, tên, loại, giá, đơn vị, tồn |
| `ai_van_ban_danh_muc_gon()` | Danh mục rút gọn để tránh vượt giới hạn request (Groq 413) |
| `ai_tim_dich_vu()` | Tìm theo từ khóa, loại, ngân sách |
| `ai_kiem_tra_trong_lich()` | Kiểm tra còn chỗ theo thời gian + size + khóa lịch |
| `ai_don_hang_gan_nhat()` | Đơn của **đúng khách** đang chat |
| `ai_lich_su_hoi_thoai()` | 10 tin gần nhất, mỗi tin tối đa 1.000 ký tự |

`includes/ai_system_prompt.php` đặt luật:

- Trả lời tiếng Việt tự nhiên, ngắn gọn.
- Chỉ dùng dữ liệu được cung cấp; không bịa giá/tồn kho/lịch.
- Không tự xác nhận đơn/thanh toán/hoàn tiền.
- Không hứa giữ chỗ.
- Khi khách muốn gặp người hoặc việc vượt thẩm quyền → gắn token `[[nhanvien]]` ở cuối.
- Có thể gắn `[[sp:1,2,3]]` để đính kèm thẻ sản phẩm.

### 10.4. Token nội bộ

| Token | Ai tạo | PHP xử lý |
|---|---|---|
| `[[nhanvien]]` | AI | Tách, xóa khỏi câu trả lời, chuyển hội thoại sang `cho_nhan_vien` |
| `[[sp:1,2,3]]` | AI hoặc bộ gợi ý | Tách, xóa khỏi nội dung, đính kèm dữ liệu sản phẩm vào tin |
| `[[auto:cho-nv]]` | Hệ thống | Đánh dấu tin thông báo tự động, tránh gửi lặp |

### 10.5. Chống lỗi và chống lạm dụng

- **Chống gửi trùng:** cùng nội dung trong 4 giây → trả `duplicate`, không lưu thêm.
- **Rate limit:** tối đa 12 lượt bot/phút/khách (`ai_dem_luot_bot`), đếm trong CSDL.
- **AI không chen khi có nhân viên:** sau khi gọi AI, khóa dòng hội thoại `FOR UPDATE`, kiểm lại `CHT_CheDo`/`CHT_TrangThai`; nếu nhân viên vừa nhận thì bỏ câu trả lời AI.
- **Lỗi AI:** dùng kịch bản cũ `chat_make_reply()` làm dự phòng; nếu vẫn không có thì báo lỗi thân thiện.
- **Không lộ khóa:** `config/ai.php` chỉ trả mảng cấu hình; không in khóa ra HTML/JS.

### 10.6. Chuyển nhân viên

- Khách bấm nút "Gặp nhân viên" → `action = request_staff`.
- Hoặc AI/kịch bản nhận diện câu như "gặp nhân viên", "tư vấn trực tiếp" → `chat_chuyen_nhan_vien()`.
- Hội thoại đổi `CHT_CheDo = 'nhanvien'`, `CHT_TrangThai = 'cho_nhan_vien'`.
- Từ lúc này AI **không trả lời** nữa, kể cả khách nhắn tiếp.

---

## 11. Cơ sở dữ liệu

### 11.1. Nhóm bảng (23 bảng trong dump)

**Người dùng**

| Bảng | Khóa | Cột chính |
|---|---|---|
| `nguoidung` | `ND_Ma` | `ND_Ten`, `ND_Email` (duy nhất), `ND_MatKhau` (bcrypt), `ND_TrangThai`, `LND_Ma` |
| `loai_nguoi_dung` | `LND_Ma` | `LND_Ten` = admin / nhanvien / khachhang |
| `nhanvien` | `NV_Ma` | `ND_Ma` (duy nhất), `NV_MaNhanVien` (duy nhất), `NV_ChucVu`, `NV_TrangThai` |
| `dangnhap_thatbai` | `DNTB_Ma` | `DNTB_Email`, `DNTB_IP`, `DNTB_ThoiGian` |

**Dịch vụ**

| Bảng | Ghi chú |
|---|---|
| `dichvu` | Bảng chính: `DV_Ma`, `DV_Ten`, `DV_Loai`, `DV_GiaThue`, `DV_DonViTinh`, `DV_SoLuong`, `DV_DangBan`, `DV_HinhAnh`, `DV_MoTa`, `DV_MoTaChiTiet` |
| `thietbi` | `TB_Loai`, `TB_TinhTrang` |
| `phongchup` | `PC_SucChua`, `PC_TrangThai` |
| `trangphuc` | `TP_KichCo`, `TP_TinhTrang` |
| `phukien` | `PK_Loai`, `PK_TinhTrang` |
| `dichvu_kichco` | `DVK_Ten`, `DVK_SoLuong`, `DVK_DangHoatDong`; duy nhất `(DV_Ma, DVK_Ten)` |
| `hinhanh` | Ảnh phụ, hiện trống |
| `giohang` | Hiện trống, code không dùng |
| `lichthue` | Khóa lịch: `LT_BatDau`, `LT_KetThuc`, `LT_TrangThai = 'khóa'` |

**Đơn hàng**

| Bảng | Ghi chú |
|---|---|
| `dondatlich` | Đơn: tổng tiền, mã giảm giá, cọc, trạng thái, nhân viên xử lý, thông tin người thuê, 8 cột hoàn tiền |
| `chitietdon` | Món: số lượng, size, bắt đầu, kết thúc, đơn giá, thành tiền (bản chụp) |
| `chitietdon_bophan` | Các "món" trong phòng chụp |
| `thanhtoan` | `TT_Loai` = Đặt cọc / Thanh toán đủ / Hoàn tiền; `TT_TrangThai` = Chờ / Thành công |
| `danhgia` | Sao + nội dung; duy nhất `(DDL_Ma, DV_Ma)` |
| `ma_giam_gia` | `MG_Code` duy nhất; `MG_SoLuong = 0` là không giới hạn |

**Khác**

- `cau_hinh`: khóa–giá trị (`gio_mo_cua`, `gio_dong_cua`, `buoc_thoi_gian_phut`, `cho_phep_chon_ngoai_gio`).
- `chat_hoi_thoai` / `chat_tin_nhan`: hội thoại + tin nhắn.
- `baocao_huhong`: báo cáo hư hỏng theo bộ phận.
- `phancong_tho_chup`: phân công thợ chụp — **có trong CSDL thật, chưa có trong dump**.

### 11.2. Quan hệ và hành vi xóa

- `chitietdon`, `thanhtoan` bị **CASCADE** khi xóa `dondatlich` → không bao giờ xóa đơn thật vì mất lịch sử thanh toán.
- `chitietdon.DV_Ma`, `danhgia.DV_Ma`, `dondatlich.ND_Ma` là **RESTRICT** → không xóa được dịch vụ/người dùng đã có đơn. Ẩn bằng `DV_DangBan = 0`, khóa bằng `ND_TrangThai = 0`.
- Vì vậy toàn hệ thống dùng **xóa mềm**, không `DELETE` dữ liệu nghiệp vụ.

### 11.3. Hai loại mã người

| Mã | Ý nghĩa | Dùng ở |
|---|---|---|
| `ND_Ma` | Tài khoản đăng nhập | `nguoidung`, `dondatlich`, `danhgia`, `chat_hoi_thoai` |
| `NV_Ma` | Hồ sơ nhân viên | `nhanvien`, `dondatlich.NV_Ma`, `phancong_tho_chup`, `chat_hoi_thoai.NV_Ma` |

Đổi qua lại bằng `ma_nhan_vien_hien_tai($conn)`. Không trộn hai loại.

---

## 12. Bảo mật đang có

| Mối nguy | Cách chống | Nơi làm |
|---|---|---|
| Chèn SQL | PDO prepared statement, không nối chuỗi | Toàn dự án |
| XSS | `htmlspecialchars(..., ENT_QUOTES, 'UTF-8')` hoặc `h()` **khi in ra**; JS dùng `textContent`/`createElement` | Toàn dự án, đặc biệt chat |
| CSRF | Token trong session, mọi form POST, API JSON nhận token trong body | `includes/security.php` |
| Session hijack | Cookie `httponly`, `samesite=Lax`, `use_strict_mode`, `secure` khi HTTPS | `config/auth.php` |
| Dò mật khẩu | Khóa 15 phút khi ≥ 5 lần sai/email hoặc ≥ 20 lần/IP | `includes/security.php` + `user/login.php` |
| Leo thang quyền | `yeu_cau_vai_tro()` + kiểm quyền sở hữu bản ghi | Khung từng khu + trang chi tiết |
| Tranh chấp cập nhật | Điều kiện trạng thái trong `UPDATE` + `rowCount()` | Đơn, hoàn tiền, mã giảm giá |
| Ghi dở dang | Transaction + try/catch + rollback | Đặt đơn, duyệt, hoàn tiền, báo hư, tạo nhân viên |
| Upload độc hại | Hàm upload có whitelist MIME, `getimagesize`, giới hạn dung lượng, tên ngẫu nhiên (ô chọn file hiện bị khóa); admin chỉ nhận tên file có sẵn | `vendor/dich-vu-form.php` |
| Lộ khóa AI | Khóa ở `config/ai.local.php` (gitignored) hoặc biến môi trường | `config/ai.php` |
| Lộ CSDL | `.htaccess` chặn `database/` và `config/` | `database/.htaccess`, `config/.htaccess` |

**Nguyên tắc escape:** escape **lúc in**, không escape lúc lưu. Nếu lưu chuỗi đã escape vào DB thì khi in ra sẽ bị escape hai lần ("Tom & Jerry" thành "Tom &amp; Jerry").
---

## 14. Kịch bản demo thuyết trình (10–15 phút)

### Chuẩn bị

- 1 tài khoản khách, 1 nhân viên thường, 1 thợ chụp, 1 admin.
- Vài dịch vụ đang bán, 1 phòng chụp, 1 dịch vụ có size.
- 1 đơn `Chờ duyệt`, 1 đơn `Đã duyệt` đã tới giờ, 1 đơn `Chờ hoàn tiền` (nếu có).

### Dàn ý

| Phút | Nội dung | Thao tác |
|---|---|---|
| 0–1 | Giới thiệu bài toán, 3 khu | Mở trang chủ, chỉ menu |
| 1–3 | Khách xem dịch vụ, chọn thời gian/size/phòng | `services.php` → `service-detail.php` |
| 3–5 | Giỏ hàng, mã giảm giá, combo | `cart.php`, nhập `VIBE10` |
| 5–7 | Thanh toán QR (giảm 5%) | `checkout.php` → `thanh-toan.php` → xác nhận |
| 7–8 | Đơn xuất hiện ở khu nhân viên | Đăng nhập nhân viên → `vendor-orders.php` |
| 8–9 | Duyệt đơn, kiểm tra lại kho | Bấm Duyệt; thử duyệt đơn vượt kho |
| 9–10 | Hoàn thành đơn, thanh toán chuyển trạng thái | Bấm Hoàn thành |
| 10–11 | Hủy đơn + hoàn tiền | Khách hủy hoặc nhân viên từ chối → `hoan-tien.php` |
| 11–12 | Khóa lịch | `khoa-lich.php` → khách thử đặt trùng |
| 12–14 | Chat AI | Hỏi giá, hỏi lịch trống, xin gặp nhân viên → nhân viên nhận |
| 14–15 | Admin | Dashboard, đơn hàng, mã giảm giá, thống kê |

### Câu nói gợi ý khi demo

- "Giá trong giỏ luôn lấy lại từ CSDL, không tin giá lưu trong session."
- "Đơn chỉ được tạo ở bước xác nhận thanh toán, và mọi kiểm tra được chạy lại ngay trong transaction."
- "Hai nhân viên bấm duyệt cùng lúc thì chỉ một người thắng, vì điều kiện trạng thái nằm trong câu UPDATE."
- "AI chỉ được đọc dữ liệu thật; câu trả lời không được bịa giá hay tự xác nhận đơn."

---

## 15. Checklist trước khi báo cáo

1. `C:\xampp\php\php.exe -l` cho toàn bộ file PHP đã sửa.
2. Kiểm không có hàm trùng khai báo giữa các file được nạp chung.
3. Đối chiếu tên bảng/cột đã dùng với `database/studio.sql`.
4. Chạy thử các đường chính:
   - Đăng ký → đăng nhập → đặt đơn QR → xem đơn.
   - Đặt đơn tiền mặt → kiểm cọc 25%.
   - Nhân viên duyệt → hoàn thành.
   - Hủy đơn trước 48h / 24–48h / dưới 24h → kiểm mức hoàn.
   - Khóa lịch → đặt trùng bị chặn.
   - Chat AI → chuyển nhân viên → nhân viên trả lời.
5. Kiểm trên điện thoại: menu hamburger, giỏ hàng, chat widget.
6. Không in khóa AI, email thật, mật khẩu trong báo cáo.
7. Kiểm tra `config/ai.local.php` không bị commit.

---

## 16. Câu hỏi bảo vệ gợi ý

1. **Vì sao giỏ hàng lưu ở session mà không lưu bảng `giohang`?**
   → Giỏ chỉ cần sống trong phiên, thao tác nhanh, không cần đồng bộ nhiều thiết bị. Bảng `giohang` có sẵn nhưng code hiện không dùng; nếu làm lại có thể chuyển sang CSDL.

2. **Vì sao khi duyệt đơn phải kiểm tra lại tồn kho?**
   → Từ lúc khách đặt đến lúc duyệt có thể có đơn khác chen vào. Kiểm lại trong transaction tránh cho thuê quá số lượng.

3. **Vì sao điều kiện trạng thái phải nằm trong câu `UPDATE`?**
   → Để hai người bấm cùng lúc không cùng thắng. `rowCount()` cho biết có thật sự đổi được hay không.

4. **Vì sao tiền mặt thu 25% còn QR thu 100%?**
   → Tiền mặt đặt cọc giữ chỗ; QR thanh toán trước toàn bộ nên studio giảm thêm 5% để khuyến khích.

5. **Vì sao hủy trước 48h hoàn 100%, 24–48h hoàn 50%, dưới 24h không hoàn?**
   → Càng gần ngày thuê, studio càng khó cho thuê lại; mức hoàn phản ánh thiệt hại thực tế. Studio tự hủy/từ chối thì luôn 100% vì lỗi thuộc về studio.

6. **Vì sao AI không được tự xác nhận đơn?**
   → AI có thể trả lời sai hoặc bị dụ. Mọi thao tác ghi (đơn, thanh toán, hoàn tiền) phải qua form có CSRF và kiểm quyền của con người.

7. **Vì sao escape lúc in ra mà không escape lúc lưu?**
   → Escape lúc lưu sẽ bị escape hai lần khi in, làm sai dữ liệu. Dữ liệu gốc phải sạch trong DB; lớp hiển thị chịu trách nhiệm an toàn.

8. **Vì sao dùng `ND_Ma` và `NV_Ma` tách rời?**
   → `ND_Ma` là tài khoản (có thể là khách/admin), `NV_Ma` là hồ sơ nhân viên. Tách ra để một người có thể có tài khoản nhưng chưa/không còn là nhân viên, và để bảng nghiệp vụ tham chiếu đúng loại.

---

## 17. Từ điển file nhanh

| File | Vai trò |
|---|---|
| `config/app.php` | `BASE_URL`, múi giờ |
| `config/auth.php` | Session, vai trò, `ma_nhan_vien_hien_tai`, `la_tho_chup_hien_tai` |
| `config/db.php` | PDO `$conn` |
| `config/ai.php` | Cấu hình AI, không chứa khóa |
| `includes/security.php` | CSRF, chống đăng nhập sai |
| `includes/cart_helper.php` | Giỏ, tính đơn vị, kiểm tồn kho, khóa lịch, giảm dài hạn |
| `includes/coupon_helper.php` | Kiểm/tăng/giảm lượt mã giảm giá |
| `includes/donhang.php` | Hằng trạng thái, combo, hoàn tiền, phát sinh chờ hoàn |
| `includes/don_vi.php` | Chuẩn hóa `giờ/ngày/lượt/bộ` |
| `includes/header.php`, `footer.php` | Layout khách |
| `includes/taikhoanmenu.php` | Menu tài khoản theo vai trò |
| `includes/chat_widget.php` | Bong bóng chat góc phải |
| `includes/chat_goi_y.php` | Nhận diện ý định, token sản phẩm/nhân viên |
| `includes/ai_chat.php` | Cầu nối AI ↔ CSDL |
| `includes/ai_du_lieu.php` | Trích dữ liệu thật cho AI |
| `includes/ai_system_prompt.php` | Luật trả lời của AI |
| `user/services.php` | Danh sách dịch vụ + tồn kho hiện tại |
| `user/service-detail.php` | Chọn thời gian/size/phòng/bộ phận |
| `user/cart.php` | Giỏ hàng |
| `user/checkout.php` | Nhập thông tin, chốt phiên thanh toán |
| `user/thanh-toan.php` | Hiện QR/số tiền |
| `user/xac-nhan-thanh-toan.php` | Tạo đơn trong transaction |
| `user/my-orders.php`, `order-detail.php` | Danh sách/chi tiết đơn, hủy, đánh giá |
| `user/profile.php` | Hồ sơ, đổi mật khẩu |
| `user/login.php`, `register.php`, `logout.php` | Xác thực |
| `vendor/khung_nv.php` | Layout + quyền + hàm dùng chung khu nhân viên |
| `vendor/my-services.php` | Dashboard dịch vụ + báo cáo hư hỏng |
| `vendor/dich-vu-form.php` | Sửa mô tả/số lượng dịch vụ |
| `vendor/vendor-orders.php` | Duyệt/từ chối/hủy/hoàn thành đơn |
| `vendor/hoan-tien.php` | Xác nhận hoàn tiền |
| `vendor/lich-thue.php` | Lịch thuê |
| `vendor/khoa-lich.php` | Khóa khung giờ |
| `vendor/chat.php` | Chat nhân viên |
| `admin/khung_admin.php` | Layout + quyền + hàm dùng chung admin |
| `admin/dashboard.php` | Tổng quan |
| `admin/don-hang.php` | Xem/lọc đơn |
| `admin/nguoi-dung.php` | Quản lý khách |
| `admin/nhan-vien.php` | Quản lý nhân viên |
| `admin/dich-vu.php`, `dich-vu-form.php` | Quản lý dịch vụ |
| `admin/ma-giam-gia.php` | Quản lý mã giảm giá |
| `admin/thong-ke.php`, `thong-ke-xuat.php` | Thống kê, xử lý báo hư, xuất Excel |
| `api/chat_api.php` | Chat khách + AI |
| `api/chat_nv_api.php` | Chat nhân viên |
| `api/kiem_tra_kho.php` | Kiểm tồn kho cho JS |
| `api/lich-thue-api.php` | Dữ liệu FullCalendar |
| `services/AIService.php` | Điều phối provider |
| `services/*Provider.php` | Gọi từng nhà cung cấp AI |
| `database/studio.sql` | Dump CSDL chính |
