<?php
require_once __DIR__ . '/don_vi.php';

// Dịch vụ tính theo lượt: tạm dùng khung 1 giờ để vẫn kiểm tra được trùng lịch.
const THOI_LUONG_LUOT_GIAY = 3600;

function tinh_so_don_vi(string $don_vi, string $bat_dau, string $ket_thuc): int
{
    $don_vi = chuan_hoa_don_vi($don_vi);

    if ($don_vi === 'bo' || $don_vi === 'luot') {
        return 1;
    }

    $tu = strtotime($bat_dau);
    $den = strtotime($ket_thuc);

    if ($tu === false || $den === false || $den <= $tu) {
        return 1;
    }

    $diff_seconds = $den - $tu;

    // Nếu là giờ: tính chuẩn xác số giờ chênh lệch (làm tròn lên mỗi giờ)
    if ($don_vi === 'gio') {
        return max(1, (int) ceil($diff_seconds / 3600));
    }

    // Nếu là ngày: làm tròn lên theo mỗi 24 giờ (12 giờ = 1 ngày, 25 giờ = 2 ngày)
    return max(1, (int) ceil($diff_seconds / 86400));
}

function lay_gio_hang($conn) {
    if (empty($_SESSION['cart']) || !is_array($_SESSION['cart'])) {
        return [];
    }

    $cart_items = [];
    foreach ($_SESSION['cart'] as $cart_key => $item) {
        if (!is_array($item)) {
            continue;
        }

        $id = (int) ($item['id'] ?? 0);
        $qty = (int) ($item['qty'] ?? 1);
        $bat_dau = (string) ($item['bat_dau'] ?? '');
        $ket_thuc = (string) ($item['ket_thuc'] ?? '');
        $kich_co = (string) ($item['kich_co'] ?? '');
        $kich_co_nu = (string) ($item['kich_co_nu'] ?? '');
        $kich_co_nam = (string) ($item['kich_co_nam'] ?? '');
        $trang_phuc_id = (string) ($item['trang_phuc_id'] ?? '');
        $trang_phuc_anh = (string) ($item['trang_phuc_anh'] ?? '');
        $trang_phuc_ten = (string) ($item['trang_phuc_ten'] ?? '');
        $phong_chup_id = (int) ($item['phong_chup_id'] ?? 0);
        $phong_chup_ten = (string) ($item['phong_chup_ten'] ?? '');
        $bo_phan = is_array($item['bo_phan'] ?? null) ? array_values($item['bo_phan']) : [];

        if ($id <= 0) {
            continue;
        }

        $stmt = $conn->prepare(
            "SELECT DV_Ma AS id, DV_Ten AS ten, DV_Loai AS loai, DV_GiaThue AS gia,
                    DV_DonViTinh AS don_vi, DV_SoLuong AS so_luong, DV_MoTa AS mo_ta,
                    DV_MoTaChiTiet AS mo_ta_chi_tiet, DV_HinhAnh AS anh
             FROM dichvu
             WHERE DV_Ma = ? AND DV_DangBan = 1"
        );
        $stmt->execute([$id]);
        $product = $stmt->fetch(PDO::FETCH_ASSOC);

        if ($product) {
            // Gói dịch vụ (váy cưới, Hanbok) thuê theo ngày dù dữ liệu cũ vẫn lưu "giờ".
            // Chỉ đổi trong giỏ hàng, không sửa CSDL.
            if (in_array((string) $product['loai'], ['dich_vu', 'goi_chup'], true)) {
                $product['don_vi'] = 'ngày';
            }

            $product['cart_key'] = $cart_key;
            $product['qty'] = $qty;
            $product['bat_dau'] = $bat_dau;
            $product['ket_thuc'] = $ket_thuc;
            $product['kich_co'] = $kich_co;
            $product['kich_co_nu'] = $kich_co_nu;
            $product['kich_co_nam'] = $kich_co_nam;
            $product['trang_phuc_id'] = $trang_phuc_id;
            $product['trang_phuc_anh'] = $trang_phuc_anh;
            $product['trang_phuc_ten'] = $trang_phuc_ten;
            $product['phong_chup_id'] = $phong_chup_id;
            $product['phong_chup_ten'] = $phong_chup_ten;
            $product['bo_phan'] = $bo_phan;
            $product['so_don_vi'] = tinh_so_don_vi((string) $product['don_vi'], (string) $bat_dau, (string) $ket_thuc);
            $product['subtotal'] = (int) $product['gia'] * $product['so_don_vi'] * $qty;

            $cart_items[] = $product;
        }
    }

    return $cart_items;
}

function thoi_gian_thue(string $don_vi, string $bat_dau, string $ket_thuc): ?array
{
    $don_vi = chuan_hoa_don_vi($don_vi);
    $tu = strtotime($bat_dau);

    if ($tu === false) {
        return null;
    }

    // Dịch vụ tính theo LƯỢT: khách chỉ chọn một mốc thời điểm.
    // Mở rộng thành khung 1 giờ để vẫn kiểm tra được trùng lịch.
    if ($don_vi === 'luot') {
        return [
            'bat_dau'  => date('Y-m-d H:i:s', $tu),
            'ket_thuc' => date('Y-m-d H:i:s', $tu + THOI_LUONG_LUOT_GIAY),
        ];
    }

    $den = strtotime($ket_thuc);

    if ($den === false || $den <= $tu) {
        return null;
    }

    // Dịch vụ tính theo GIỜ: Cho phép chọn linh hoạt mọi khung giờ (ví dụ 8:00 -> 9:00, hoặc 8:00 -> 20:00)
    if ($don_vi === 'gio') {
        return [
            'bat_dau'  => date('Y-m-d H:i:s', $tu),
            'ket_thuc' => date('Y-m-d H:i:s', $den),
        ];
    }

    // Dịch vụ tính theo NGÀY / BỘ: giữ đúng giờ khách đã chọn trên form.
    return [
        'bat_dau' => date('Y-m-d H:i:s', $tu),
        'ket_thuc' => date('Y-m-d H:i:s', $den),
    ];
}

function kiem_tra_phong_chup(PDO $conn, int $ma_phong, string $ten_phong, string $bat_dau, string $ket_thuc, int $ma_don_bo_qua = 0): void
{
    if ($ma_phong <= 0 || $ten_phong === '') {
        return;
    }

    $khoa_dong = $conn->getAttribute(PDO::ATTR_DRIVER_NAME) === 'mysql' ? ' FOR UPDATE' : '';
    $stmt = $conn->prepare(
        "SELECT DV_SoLuong FROM dichvu
         WHERE DV_Ma = ? AND DV_Loai = 'phong_chup' AND DV_DangBan = 1"
        . $khoa_dong
    );
    $stmt->execute([$ma_phong]);
    $tong_phong = $stmt->fetchColumn();
    if ($tong_phong === false) {
        throw new DomainException('Phòng chụp đã chọn không còn khả dụng.');
    }

    $bo_qua = $ma_don_bo_qua > 0 ? ' AND d.DDL_Ma <> ?' : '';
    $stmt = $conn->prepare(
        "SELECT COALESCE(SUM(c.CTD_SoLuong), 0)
         FROM chitietdon c
         JOIN dondatlich d ON d.DDL_Ma = c.DDL_Ma
         WHERE c.DV_Ma = ?
           AND d.DDL_TrangThai IN ('Chờ duyệt', 'Đã duyệt')"
           . $bo_qua
           . " AND c.CTD_BatDau < ? AND c.CTD_KetThuc > ?"
    );
    $tham_so = [$ma_phong];
    if ($ma_don_bo_qua > 0) {
        $tham_so[] = $ma_don_bo_qua;
    }
    array_push($tham_so, $ket_thuc, $bat_dau);
    $stmt->execute($tham_so);
    $da_dat_le = (int) $stmt->fetchColumn();

    $stmt = $conn->prepare(
        "SELECT COUNT(*)
         FROM dondatlich d
         WHERE d.DDL_TrangThai IN ('Chờ duyệt', 'Đã duyệt')
           AND d.DDL_GhiChu LIKE ?"
           . $bo_qua
           . " AND EXISTS (
               SELECT 1 FROM chitietdon c
               WHERE c.DDL_Ma = d.DDL_Ma
                 AND c.CTD_BatDau < ? AND c.CTD_KetThuc > ?
           )"
    );
    $tham_so_goi = ['%Phòng chụp: ' . $ten_phong . '%'];
    if ($ma_don_bo_qua > 0) {
        $tham_so_goi[] = $ma_don_bo_qua;
    }
    array_push($tham_so_goi, $ket_thuc, $bat_dau);
    $stmt->execute($tham_so_goi);
    $da_dat_goi = (int) $stmt->fetchColumn();

    $tong_da_dat = $da_dat_le + $da_dat_goi;
    if ($tong_da_dat + 1 > (int) $tong_phong) {
        throw new DomainException(
            $ten_phong . ' đã được đặt trong khung giờ ' 
            . dinh_dang_ngay_gio($bat_dau) . ' - ' . dinh_dang_ngay_gio($ket_thuc) . '.'
        );
    }
}

function kiem_tra_con_cho(PDO $conn, int $ma_dich_vu, string $ten, string $bat_dau, string $ket_thuc, int $so_luong, string $kich_co = '', int $ma_don_bo_qua = 0): void
{
    $khoa_dong = $conn->getAttribute(PDO::ATTR_DRIVER_NAME) === 'mysql' ? ' FOR UPDATE' : '';
    // Khi kiểm tra lại tồn kho lúc DUYỆT, bản thân đơn đang duyệt đã nằm ở chitietdon
    // ('Chờ duyệt'); phải loại nó khỏi số đã đặt, nếu không sẽ bị đếm hai lần.
    $bo_qua = $ma_don_bo_qua > 0 ? ' AND d.DDL_Ma <> ?' : '';

    // Khóa dòng dịch vụ trước để hai đơn đặt cùng lúc xếp hàng chờ theo thứ tự.
    $stmt = $conn->prepare("SELECT DV_SoLuong FROM dichvu WHERE DV_Ma = ? AND DV_DangBan = 1" . $khoa_dong);
    $stmt->execute([$ma_dich_vu]);
    $tong_so_luong = $stmt->fetchColumn();

    if ($tong_so_luong === false) {
        throw new DomainException($ten . ' hiện không còn nhận thuê.');
    }

    // Size ghép "Nữ: M | Nam: L": kiểm tra từng size S/M/L, không tìm chuỗi ghép trong dichvu_kichco.
    $ds_size = [];
    if ($kich_co !== '') {
        $phan_size = explode('|', $kich_co);
        foreach ($phan_size as $phan) {
            $phan = trim($phan);
            if ($phan === '') continue;
            if (preg_match('/^(?:Nữ|Nam)\s*:\s*(.+)$/iu', $phan, $khop)) {
                $phan = trim($khop[1]);
            }
            $ds_size[] = $phan;
        }
        $ds_size = array_values(array_unique($ds_size));
    }

    if ($ds_size) {
        foreach ($ds_size as $size_check) {
            $stmt = $conn->prepare(
                "SELECT DVK_SoLuong FROM dichvu_kichco WHERE DV_Ma = ? AND DVK_Ten = ? AND DVK_DangHoatDong = 1" . $khoa_dong
            );
            $stmt->execute([$ma_dich_vu, $size_check]);
            $tong_theo_size = $stmt->fetchColumn();

            if ($tong_theo_size === false) {
                throw new DomainException($ten . ' không còn nhận thuê size ' . $size_check . '.');
            }

            $stmt = $conn->prepare(
                "SELECT COALESCE(SUM(c.CTD_SoLuong), 0)
                 FROM chitietdon c
                 JOIN dondatlich d ON d.DDL_Ma = c.DDL_Ma
                 WHERE c.DV_Ma = ? AND c.CTD_KichCo LIKE ?
                   AND d.DDL_TrangThai IN ('Chờ duyệt', 'Đã duyệt')" . $bo_qua . "
                   AND c.CTD_BatDau < ? AND c.CTD_KetThuc > ?"
            );
            $tham_so = [$ma_dich_vu, '%' . $size_check . '%'];
            if ($ma_don_bo_qua > 0) { $tham_so[] = $ma_don_bo_qua; }
            array_push($tham_so, $ket_thuc, $bat_dau);
            $stmt->execute($tham_so);
            $da_dat = (int) $stmt->fetchColumn();

            if ($da_dat + $so_luong > (int) $tong_theo_size) {
                $con_lai = max(0, (int) $tong_theo_size - $da_dat);
                throw new DomainException($ten . ' size ' . $size_check . ' không đủ số lượng trong khung thời gian đã chọn (còn ' . $con_lai . ').');
            }
        }
    } else {
        $stmt = $conn->prepare(
            "SELECT COALESCE(SUM(c.CTD_SoLuong), 0)
             FROM chitietdon c
             JOIN dondatlich d ON d.DDL_Ma = c.DDL_Ma
             WHERE c.DV_Ma = ?
               AND d.DDL_TrangThai IN ('Chờ duyệt', 'Đã duyệt')" . $bo_qua . "
               AND c.CTD_BatDau < ? AND c.CTD_KetThuc > ?"
        );
        $tham_so = [$ma_dich_vu];
        if ($ma_don_bo_qua > 0) { $tham_so[] = $ma_don_bo_qua; }
        array_push($tham_so, $ket_thuc, $bat_dau);
        $stmt->execute($tham_so);
        $da_dat = (int) $stmt->fetchColumn();

        if ($da_dat + $so_luong > (int) $tong_so_luong) {
            $con_lai = max(0, (int) $tong_so_luong - $da_dat);
            throw new DomainException($ten . ' không đủ số lượng trong khung thời gian đã chọn (còn ' . $con_lai . ').');
        }
    }

    $stmt = $conn->prepare(
        "SELECT COUNT(*) FROM lichthue
         WHERE DV_Ma = ? AND LT_TrangThai = 'khóa' AND LT_BatDau < ? AND LT_KetThuc > ?"
    );
    $stmt->execute([$ma_dich_vu, $ket_thuc, $bat_dau]);

    if ((int) $stmt->fetchColumn() > 0) {
        throw new DomainException($ten . ' tạm ngưng nhận khách trong khung giờ đã chọn.');
    }
}

function tinh_tong_gio_hang($cart_items) {
    $subtotal = 0;

    foreach ($cart_items as $item) {
        $subtotal += $item['subtotal'] ?? ($item['gia'] * $item['qty']);
    }

    return [
        'subtotal'       => $subtotal,
        'code'           => null,
        'discount'       => 0,
        'need_ship'      => false,
        'shipping'       => 0,
        'total'          => $subtotal,
        'free_ship_from' => 0
    ];
}

// Giảm giá thuê dài hạn.
// - Gói dịch vụ và áo dài đặt từ trang DỊCH VỤ: thuê theo ngày, giảm 3% mỗi ngày,
//   tối đa 10% (ngày 2 3%, ngày 3 6%, ngày 4 9%, từ ngày 5 trở lên 10%).
// - Sản phẩm thuê lẻ (máy ảnh, phòng chụp, phụ kiện, trang phục): giữ mức giảm cũ.
function giam_thue_dai_han(array $cart_items): float
{
    $tong_giam = 0.0;
    foreach ($cart_items as $item) {
        $loai = (string) ($item['loai'] ?? '');
        $so_don_vi = (int) ($item['so_don_vi'] ?? 0);
        if ($so_don_vi < 2) {
            continue;
        }

        // Áo dài đặt từ trang DỊCH VỤ có kèm phòng chụp (phong_chup_id > 0);
        // áo dài thuê lẻ ở trang SẢN PHẨM thì phong_chup_id = 0.
        $la_goi_dich_vu = in_array($loai, ['dich_vu', 'goi_chup'], true)
            || ($loai === 'trang_phuc' && (int) ($item['phong_chup_id'] ?? 0) > 0);

        if ($la_goi_dich_vu) {
            $phan_tram = min(10, ($so_don_vi - 1) * 3);
        } else {
            $phan_tram = 0;
            if ($loai === 'thiet_bi') {
                $phan_tram = min(10, $so_don_vi);
            } elseif ($loai === 'phong_chup') {
                $phan_tram = min(10, 3 + $so_don_vi);
            } elseif ($loai === 'phu_kien') {
                $phan_tram = min(10, $so_don_vi);
            } elseif ($loai === 'trang_phuc') {
                $phan_tram = min(10, 3 + $so_don_vi);
            }
        }

        if ($phan_tram > 0) {
            $tong_giam += (float) ($item['subtotal'] ?? 0) * $phan_tram / 100;
        }
    }
    return (float) round($tong_giam);
}
