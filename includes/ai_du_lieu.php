<?php
/**
 * includes/ai_du_lieu.php
 * Lớp tra cứu dữ liệu THẬT cho trợ lý AI.
 *
 * Nguyên tắc:
 *  - Chỉ đọc (SELECT), không INSERT/UPDATE/DELETE.
 *  - Chỉ dùng PDO prepared statement.
 *  - AI KHÔNG nhận quyền chạy SQL; AI chỉ nhận văn bản do các hàm này dựng sẵn.
 */

require_once __DIR__ . '/don_vi.php';
require_once __DIR__ . '/donhang.php';

/** Nhãn tiếng Việt cho loại dịch vụ trong CSDL. */
function ai_nhan_loai(string $loai): string
{
    $bang = [
        'thiet_bi' => 'Máy ảnh / thiết bị',
        'phong_chup' => 'Phòng chụp',
        'trang_phuc' => 'Trang phục',
        'phu_kien' => 'Phụ kiện',
        'dich_vu' => 'Gói chụp ảnh',
        'goi_chup' => 'Gói chụp ảnh',
    ];
    return $bang[$loai] ?? $loai;
}

/** Định dạng tiền VND. */
function ai_tien(int $so): string
{
    return number_format($so, 0, ',', '.') . 'đ';
}

/**
 * Toàn bộ dịch vụ đang bán kèm thông tin bảng con và size.
 * Có cache trong một request để không truy vấn lặp.
 */
function ai_danh_sach_dich_vu(PDO $conn): array
{
    static $cache = null;
    if ($cache !== null) {
        return $cache;
    }

    $stmt = $conn->query(
        "SELECT dv.DV_Ma, dv.DV_Ten, dv.DV_Loai, dv.DV_MoTa, dv.DV_MoTaChiTiet,
                dv.DV_GiaThue, dv.DV_DonViTinh, dv.DV_SoLuong, dv.DV_HinhAnh,
                tb.TB_Loai AS tb_loai, tb.TB_TinhTrang AS tb_tinh_trang,
                pc.PC_SucChua AS pc_suc_chua, pc.PC_TrangThai AS pc_trang_thai,
                pk.PK_Loai AS pk_loai, pk.PK_TinhTrang AS pk_tinh_trang,
                tp.TP_KichCo AS tp_kich_co, tp.TP_TinhTrang AS tp_tinh_trang
         FROM dichvu dv
         LEFT JOIN thietbi tb ON tb.DV_Ma = dv.DV_Ma
         LEFT JOIN phongchup pc ON pc.DV_Ma = dv.DV_Ma
         LEFT JOIN phukien pk ON pk.DV_Ma = dv.DV_Ma
         LEFT JOIN trangphuc tp ON tp.DV_Ma = dv.DV_Ma
         WHERE dv.DV_DangBan = 1
         ORDER BY dv.DV_Loai ASC, dv.DV_Ma ASC"
    );
    $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);

    // Size của trang phục: một truy vấn cho tất cả dịch vụ.
    $sizeTheoDv = [];
    $stmt = $conn->query(
        "SELECT DV_Ma, DVK_Ten, DVK_SoLuong
         FROM dichvu_kichco
         WHERE DVK_DangHoatDong = 1
         ORDER BY DV_Ma ASC, DVK_Ma ASC"
    );
    foreach ($stmt->fetchAll(PDO::FETCH_ASSOC) as $s) {
        $sizeTheoDv[(int) $s['DV_Ma']][] = [
            'ten' => (string) $s['DVK_Ten'],
            'so_luong' => (int) $s['DVK_SoLuong'],
        ];
    }

    $ket_qua = [];
    foreach ($rows as $r) {
        $id = (int) $r['DV_Ma'];
        $loai = (string) $r['DV_Loai'];
        $dongPhu = '';
        if ($loai === 'thiet_bi' && !empty($r['tb_loai'])) {
            $dongPhu = (string) $r['tb_loai'];
        } elseif ($loai === 'phong_chup' && $r['pc_suc_chua'] !== null) {
            $dongPhu = 'Sức chứa tối đa ' . (int) $r['pc_suc_chua'] . ' người';
        } elseif ($loai === 'phu_kien' && !empty($r['pk_loai'])) {
            $dongPhu = (string) $r['pk_loai'];
        }

        $ket_qua[] = [
            'id' => $id,
            'ma' => 'DV-' . str_pad((string) $id, 3, '0', STR_PAD_LEFT),
            'ten' => (string) $r['DV_Ten'],
            'loai' => $loai,
            'nhan_loai' => ai_nhan_loai($loai),
            'gia' => (int) $r['DV_GiaThue'],
            'don_vi' => (string) $r['DV_DonViTinh'],
            'nhan_don_vi' => nhan_don_vi((string) $r['DV_DonViTinh']),
            'so_luong' => (int) $r['DV_SoLuong'],
            'mo_ta' => trim((string) $r['DV_MoTa']),
            'mo_ta_chi_tiet' => trim((string) $r['DV_MoTaChiTiet']),
            'hinh_anh' => (string) ($r['DV_HinhAnh'] ?? ''),
            'dong_phu' => $dongPhu,
            'size' => $sizeTheoDv[$id] ?? [],
        ];
    }

    $cache = $ket_qua;
    return $cache;
}

/** Dựng danh mục gọn để đưa vào System Prompt. */
function ai_van_ban_danh_muc(PDO $conn): string
{
    $ds = ai_danh_sach_dich_vu($conn);
    if (!$ds) {
        return '(Hiện chưa có dịch vụ nào đang bán.)';
    }

    $dong = [];
    foreach ($ds as $dv) {
        $moi = '- ' . $dv['ma'] . ' | ' . $dv['ten']
            . ' | ' . $dv['nhan_loai']
            . ' | ' . ai_tien($dv['gia']) . '/' . $dv['nhan_don_vi'];
        if ($dv['loai'] === 'trang_phuc') {
            if ($dv['size']) {
                $size = [];
                foreach ($dv['size'] as $s) {
                    $size[] = $s['ten'] . ' (' . $s['so_luong'] . ')';
                }
                $moi .= ' | size: ' . implode(', ', $size);
            } elseif ($dv['so_luong'] > 0) {
                $moi .= ' | kho: ' . $dv['so_luong'];
            }
        } else {
            $moi .= ' | kho: ' . $dv['so_luong'];
        }
        if ($dv['dong_phu'] !== '') {
            $moi .= ' | ' . $dv['dong_phu'];
        }
        $moTa = $dv['mo_ta'];
        if ($moTa !== '') {
            $moi .= ' | ' . mb_substr($moTa, 0, 160, 'UTF-8');
        }
        $dong[] = $moi;
    }

    return implode("\n", $dong);
}

/**
 * Danh mục RÚT GỌN cho System Prompt.
 * Bỏ mô tả dài để tiết kiệm token (Groq free chỉ 8000 token/phút);
 * chi tiết dịch vụ khớp câu hỏi đã có ở phần "DỊCH VỤ KHỚP CÂU HỎI".
 */
function ai_van_ban_danh_muc_gon(PDO $conn): string
{
    $ds = ai_danh_sach_dich_vu($conn);
    if (!$ds) {
        return '(Hiện chưa có dịch vụ nào đang bán.)';
    }

    $dong = [];
    foreach ($ds as $dv) {
        $moi = '- ' . $dv['ma'] . ' | ' . $dv['ten']
            . ' | ' . $dv['nhan_loai']
            . ' | ' . ai_tien($dv['gia']) . '/' . $dv['nhan_don_vi'];
        if (!empty($dv['size'])) {
            $size = [];
            foreach ($dv['size'] as $s) {
                $size[] = $s['ten'] . ' (' . $s['so_luong'] . ')';
            }
            $moi .= ' | size: ' . implode('/', $size);
        } else {
            $moi .= ' | kho: ' . $dv['so_luong'];
        }
        $dong[] = $moi;
    }

    return implode("\n", $dong);
}

/** Bỏ dấu tiếng Việt để so khớp câu khách gõ không dấu. */
function ai_bo_dau(string $chuoi): string
{
    $bang = [
        'a' => ['á', 'à', 'ả', 'ã', 'ạ', 'ă', 'ắ', 'ằ', 'ẳ', 'ẵ', 'ặ', 'â', 'ấ', 'ầ', 'ẩ', 'ẫ', 'ậ'],
        'e' => ['é', 'è', 'ẻ', 'ẽ', 'ẹ', 'ê', 'ế', 'ề', 'ể', 'ễ', 'ệ'],
        'i' => ['í', 'ì', 'ỉ', 'ĩ', 'ị'],
        'o' => ['ó', 'ò', 'ỏ', 'õ', 'ọ', 'ô', 'ố', 'ồ', 'ổ', 'ỗ', 'ộ', 'ơ', 'ớ', 'ờ', 'ở', 'ỡ', 'ợ'],
        'u' => ['ú', 'ù', 'ủ', 'ũ', 'ụ', 'ư', 'ứ', 'ừ', 'ử', 'ữ', 'ự'],
        'y' => ['ý', 'ỳ', 'ỷ', 'ỹ', 'ỵ'],
        'd' => ['đ'],
    ];
    $chuoi = mb_strtolower($chuoi, 'UTF-8');
    foreach ($bang as $thay => $ds) {
        $chuoi = str_replace($ds, $thay, $chuoi);
    }
    return $chuoi;
}

/** Tách từ khóa tìm kiếm, bỏ từ dừng. */
function ai_tu_khoa(string $chuoi): array
{
    $chuoi = mb_strtolower($chuoi, 'UTF-8');
    $chuoi = preg_replace('/[^\p{L}\p{N}\s]/u', ' ', $chuoi) ?? $chuoi;
    $chuoi = preg_replace('/\s+/u', ' ', $chuoi) ?? $chuoi;

    $dung = [
        'toi', 'minh', 'ban', 'anh', 'chi', 'em', 'shop', 'studio', 'vibe', 'cho', 'thue', 'gia',
        'bao', 'nhieu', 'con', 'khong', 'muon', 'hoi', 'can', 'co', 'la', 'cua', 'va', 'voi',
        've', 'san', 'pham', 'dich', 'vu', 'ngay', 'gio', 'luot', 'tien', 'the', 'nao', 'gi',
        'giup', 'xin', 'chao', 'hello', 'hi', 'thanks', 'thank', 'a', 'nhi', 'nhe', 'vui', 'long',
        'duoc', 'nay', 'do', 'kia', 'loai', 'mot', 'cai', 'chiec', 'chup', 'anh', 're', 'tot',
        'moi', 'cu', 'dep', 'hong', 'ko', 'dc', 'vs', 'thui', 'thoi', 'co', 'the', 'nao', 'nha',
    ];

    $tu = [];
    foreach (explode(' ', $chuoi) as $w) {
        $w = trim($w);
        if ($w === '' || mb_strlen($w, 'UTF-8') < 2) {
            continue;
        }
        $khongDau = ai_bo_dau($w);
        if (in_array($khongDau, $dung, true) || in_array($w, $dung, true)) {
            continue;
        }
        if (!in_array($w, $tu, true)) {
            $tu[] = $w;
        }
    }
    return array_slice($tu, 0, 10);
}

/** Nhận diện loại dịch vụ từ câu khách. */
function ai_nhan_dien_loai(string $chuoi): ?string
{
    $t = ' ' . ai_bo_dau($chuoi) . ' ';
    $bang = [
        'thiet_bi' => [' may anh ', ' may ', ' camera ', ' lens ', ' thiet bi ', ' fujifilm ', ' canon ', ' sony ', ' lumix '],
        'phong_chup' => [' phong ', ' studio ', ' phong chup ', ' boi canh ', ' khu chup '],
        'trang_phuc' => [' vay ', ' dam ', ' ao ', ' quan ', ' trang phuc ', ' bo do ', ' outfit ', ' hanbok '],
        'phu_kien' => [' phu kien ', ' chan may ', ' chan den ', ' hat sang ', ' tripod ', ' dao cu '],
        'dich_vu' => [' goi chup ', ' goi cuoi ', ' chup cuoi ', ' concept ', ' look '],
    ];
    foreach ($bang as $loai => $ds) {
        foreach ($ds as $cum) {
            if (str_contains($t, $cum)) {
                return $loai;
            }
        }
    }
    return null;
}

/** Đọc ngân sách khách nêu, ví dụ 500 nghìn, 500k, 1 triệu, 2tr5. */
function ai_trich_ngan_sach(string $chuoi): ?int
{
    $t = mb_strtolower($chuoi, 'UTF-8');

    // 2tr5 / 2tr / 1 triệu / 1.5 triệu
    if (preg_match('/(\d+(?:[.,]\d+)?)\s*(?:tr|trieu|triệu)(\d)?/u', $t, $m)) {
        $so = (float) str_replace(',', '.', $m[1]);
        $le = isset($m[2]) && $m[2] !== '' ? (float) ('.' . $m[2]) : 0;
        return (int) round(($so + $le) * 1000000);
    }

    // 500 nghìn / 500k / 500 ngàn
    if (preg_match('/(\d+(?:[.,]\d+)?)\s*(?:k|nghin|nghìn|ngan|ngàn)\b/u', $t, $m)) {
        return (int) round((float) str_replace(',', '.', $m[1]) * 1000);
    }

    // 500.000 / 500000
    if (preg_match('/\b(\d{1,3}(?:[.,]\d{3})+|\d{6,9})\b/u', $t, $m)) {
        return (int) str_replace(['.', ','], '', $m[1]);
    }

    // "ngân sách 500" hiểu là 500.000
    if (preg_match('/(?:ngan sach|ngân sách|khoang|khoảng|tam|tầm)\s*(\d{1,3})\b/u', $t, $m)) {
        return (int) $m[1] * 1000;
    }

    return null;
}

/** Tìm dịch vụ theo từ khóa, loại và ngân sách (lọc trong danh mục đã đọc). */
function ai_tim_dich_vu(PDO $conn, string $chuoi = '', ?string $loai = null, ?int $nganSach = null, int $gioiHan = 8): array
{
    $ds = ai_danh_sach_dich_vu($conn);
    $tuKhoa = ai_tu_khoa($chuoi);
    if ($loai === null) {
        $loai = ai_nhan_dien_loai($chuoi);
    }

    $ket_qua = [];
    foreach ($ds as $dv) {
        if ($loai !== null && $dv['loai'] !== $loai) {
            continue;
        }
        if ($nganSach !== null && $dv['gia'] > $nganSach) {
            continue;
        }

        $diem = 0;
        if ($tuKhoa) {
            $ten = ai_bo_dau($dv['ten']);
            $moTa = ai_bo_dau($dv['mo_ta']);
            $nhan = ai_bo_dau($dv['nhan_loai'] . ' ' . $dv['dong_phu']);
            foreach ($tuKhoa as $w) {
                $wKd = ai_bo_dau($w);
                if ($wKd === '') {
                    continue;
                }
                if (str_contains($ten, $wKd)) {
                    $diem += 4;
                } elseif (str_contains($nhan, $wKd)) {
                    $diem += 2;
                } elseif (str_contains($moTa, $wKd)) {
                    $diem += 1;
                }
            }
            if ($diem === 0) {
                continue;
            }
        } else {
            // Không có từ khóa: vẫn trả theo loại/ngân sách.
            $diem = 1;
        }

        $ket_qua[] = ['diem' => $diem] + $dv;
    }

    usort($ket_qua, static function (array $a, array $b): int {
        if ($a['diem'] !== $b['diem']) {
            return $b['diem'] <=> $a['diem'];
        }
        return $a['gia'] <=> $b['gia'];
    });

    return array_slice($ket_qua, 0, max(1, $gioiHan));
}

/** Lấy một dịch vụ theo mã. */
function ai_chi_tiet_dich_vu(PDO $conn, int $id): ?array
{
    foreach (ai_danh_sach_dich_vu($conn) as $dv) {
        if ($dv['id'] === $id) {
            return $dv;
        }
    }
    return null;
}

/** Dựng văn bản mô tả vài dịch vụ để nhét vào ngữ cảnh AI. */
function ai_van_ban_dich_vu(array $ds): string
{
    if (!$ds) {
        return '(Không tìm thấy dịch vụ khớp.)';
    }
    $dong = [];
    foreach ($ds as $dv) {
        $moi = '- ' . $dv['ma'] . ' | ' . $dv['ten']
            . ' | ' . $dv['nhan_loai']
            . ' | ' . ai_tien($dv['gia']) . '/' . $dv['nhan_don_vi']
            . ' | kho: ' . $dv['so_luong'];
        if ($dv['size']) {
            $size = [];
            foreach ($dv['size'] as $s) {
                $size[] = $s['ten'] . ' (' . $s['so_luong'] . ')';
            }
            $moi .= ' | size: ' . implode(', ', $size);
        }
        if ($dv['dong_phu'] !== '') {
            $moi .= ' | ' . $dv['dong_phu'];
        }
        if ($dv['mo_ta'] !== '') {
            $moi .= ' | ' . $dv['mo_ta'];
        }
        if ($dv['mo_ta_chi_tiet'] !== '') {
            $moi .= ' | chi tiết: ' . mb_substr($dv['mo_ta_chi_tiet'], 0, 220, 'UTF-8');
        }
        $dong[] = $moi;
    }
    return implode("\n", $dong);
}

/**
 * Trích khoảng thời gian khách nêu (best-effort).
 * Hỗ trợ: 27/10, 27/10/2026, 2026-10-27, kèm "8h", "8:00".
 */
function ai_trich_khoang_thoi_gian(string $chuoi): ?array
{
    $t = mb_strtolower($chuoi, 'UTF-8');
    $ngay = [];

    // ISO yyyy-mm-dd
    if (preg_match_all('/\b(20\d{2})[-\/](\d{1,2})[-\/](\d{1,2})\b/u', $t, $m, PREG_SET_ORDER)) {
        foreach ($m as $x) {
            $ngay[] = sprintf('%04d-%02d-%02d', (int) $x[1], (int) $x[2], (int) $x[3]);
        }
    }

    // dd/mm/yyyy hoặc dd/mm (mặc định năm hiện tại)
    if (!$ngay && preg_match_all('/\b(\d{1,2})[\/\-](\d{1,2})(?:[\/\-](20\d{2}))?\b/u', $t, $m, PREG_SET_ORDER)) {
        foreach ($m as $x) {
            $nam = !empty($x[3]) ? (int) $x[3] : (int) date('Y');
            $ngay[] = sprintf('%04d-%02d-%02d', $nam, (int) $x[2], (int) $x[1]);
        }
    }

    // Ngày tương đối thông dụng khi khách không ghi ngày cụ thể.
    if (!$ngay) {
        if (str_contains($t, 'hôm nay') || str_contains($t, 'hom nay')) {
            $ngay[] = date('Y-m-d');
        } elseif (preg_match('/\b(ngày mai|ngay mai)\b/u', $t)) {
            $ngay[] = date('Y-m-d', strtotime('+1 day'));
        } elseif (preg_match('/\b(ngày mốt|ngay mot)\b/u', $t)) {
            $ngay[] = date('Y-m-d', strtotime('+2 day'));
        } elseif (preg_match('/\b(tuần sau|tuan sau)\b/u', $t)) {
            $ngay[] = date('Y-m-d', strtotime('+7 day'));
        }
    }

    if (!$ngay) {
        return null;
    }

    // Giờ: 8h, 8h30, 8:00, 8 giờ
    $gio = [];
    if (preg_match_all('/\b(\d{1,2})\s*(?:h|:|giờ|gio)\s*(\d{0,2})\b/u', $t, $m, PREG_SET_ORDER)) {
        foreach ($m as $x) {
            $h = (int) $x[1];
            $p = isset($x[2]) && $x[2] !== '' ? (int) $x[2] : 0;
            if ($h >= 0 && $h <= 23 && $p >= 0 && $p <= 59) {
                $gio[] = sprintf('%02d:%02d:00', $h, $p);
            }
        }
    }

    $ngayBatDau = $ngay[0];
    $ngayKetThuc = $ngay[1] ?? $ngay[0];

    $batDau = $ngayBatDau . ' ' . ($gio[0] ?? '08:00:00');
    if (count($ngay) >= 2) {
        $ketThuc = $ngayKetThuc . ' ' . ($gio[1] ?? '08:00:00');
    } else {
        $ketThuc = $ngayKetThuc . ' ' . ($gio[1] ?? '20:00:00');
    }

    $ts1 = strtotime($batDau);
    $ts2 = strtotime($ketThuc);
    if ($ts1 === false || $ts2 === false || $ts2 <= $ts1) {
        return null;
    }

    return [
        'bat_dau' => date('Y-m-d H:i:s', $ts1),
        'ket_thuc' => date('Y-m-d H:i:s', $ts2),
    ];
}

/**
 * Kiểm tra còn chỗ trong khoảng thời gian, dùng đúng logic đặt lịch hiện tại:
 *  - Đơn "Chờ duyệt" và "Đã duyệt" đang chiếm chỗ.
 *  - Hai khoảng giao nhau: bat_dau_moi < ket_thuc_cu AND ket_thuc_moi > bat_dau_cu.
 *  - Trang phục có size thì tồn theo dichvu_kichco.
 * Chỉ đọc, không khóa dòng.
 */
function ai_kiem_tra_trong_lich(PDO $conn, int $id, string $batDau, string $ketThuc, string $kichCo = ''): array
{
    $dv = ai_chi_tiet_dich_vu($conn, $id);
    if ($dv === null) {
        return ['ok' => false, 'thong_bao' => 'Dịch vụ không tồn tại hoặc đã ngừng bán.'];
    }

    $ts1 = strtotime($batDau);
    $ts2 = strtotime($ketThuc);
    if ($ts1 === false || $ts2 === false) {
        return ['ok' => false, 'thong_bao' => 'Khoảng thời gian không hợp lệ.'];
    }

    // Dịch vụ theo lượt: khách chỉ chọn một mốc, mở rộng 1 giờ giống cart_helper.
    if (chuan_hoa_don_vi($dv['don_vi']) === 'luot' && $ts2 <= $ts1) {
        $ts2 = $ts1 + 3600;
    }
    if ($ts2 <= $ts1) {
        return ['ok' => false, 'thong_bao' => 'Khoảng thời gian không hợp lệ.'];
    }
    $batDau = date('Y-m-d H:i:s', $ts1);
    $ketThuc = date('Y-m-d H:i:s', $ts2);

    $tongKho = (int) $dv['so_luong'];
    $sizeDung = '';
    if ($kichCo !== '' && $dv['size']) {
        foreach ($dv['size'] as $s) {
            if (mb_strtolower($s['ten'], 'UTF-8') === mb_strtolower($kichCo, 'UTF-8')) {
                $tongKho = (int) $s['so_luong'];
                $sizeDung = $s['ten'];
                break;
            }
        }
        if ($sizeDung === '') {
            return [
                'ok' => true,
                'con_lai' => 0,
                'tong_kho' => 0,
                'kha_dung' => false,
                'thong_bao' => 'Size ' . $kichCo . ' không có trong hệ thống.',
            ];
        }
    }

    $sql = "SELECT COALESCE(SUM(c.CTD_SoLuong), 0)
            FROM chitietdon c
            JOIN dondatlich d ON d.DDL_Ma = c.DDL_Ma
            WHERE c.DV_Ma = ?
              AND d.DDL_TrangThai IN (?, ?)
              AND c.CTD_BatDau < ? AND c.CTD_KetThuc > ?";
    $thamSo = [$id, TRANG_THAI_CHO_DUYET, TRANG_THAI_DA_DUYET, $ketThuc, $batDau];
    if ($sizeDung !== '') {
        $sql .= ' AND c.CTD_KichCo LIKE ?';
        $thamSo[] = '%' . $sizeDung . '%';
    }

    $stmt = $conn->prepare($sql);
    $stmt->execute($thamSo);
    $daDat = (int) $stmt->fetchColumn();
    $conLai = max(0, $tongKho - $daDat);

    // Lịch khóa thủ công (nếu có) cũng chặn đặt.
    $stmt = $conn->prepare(
        "SELECT COUNT(*) FROM lichthue
         WHERE DV_Ma = ? AND LT_TrangThai = 'khóa'
           AND LT_BatDau < ? AND LT_KetThuc > ?"
    );
    $stmt->execute([$id, $ketThuc, $batDau]);
    $biKhoa = (int) $stmt->fetchColumn() > 0;

    return [
        'ok' => true,
        'con_lai' => $conLai,
        'tong_kho' => $tongKho,
        'kha_dung' => !$biKhoa && $conLai > 0,
        'bi_khoa' => $biKhoa,
        'size' => $sizeDung,
        'bat_dau' => $batDau,
        'ket_thuc' => $ketThuc,
    ];
}

/** Đơn gần nhất của đúng khách đang chat (không lộ đơn người khác). */
function ai_don_hang_gan_nhat(PDO $conn, int $ndMa, int $gioiHan = 5): array
{
    if ($ndMa <= 0) {
        return [];
    }
    $gioiHan = max(1, min(10, $gioiHan));
    $stmt = $conn->prepare(
        "SELECT DDL_Ma, DDL_TrangThai, DDL_TongTien, DDL_NgayTao, DDL_TrangThaiHoanTien
         FROM dondatlich
         WHERE ND_Ma = ?
         ORDER BY DDL_Ma DESC
         LIMIT " . $gioiHan
    );
    $stmt->execute([$ndMa]);
    return $stmt->fetchAll(PDO::FETCH_ASSOC);
}

/** Chi tiết một đơn, chỉ khi đơn thuộc về khách đang chat. */
function ai_chi_tiet_don(PDO $conn, int $ndMa, int $ddlMa): ?array
{
    $stmt = $conn->prepare(
        "SELECT DDL_Ma, DDL_TrangThai, DDL_TongTien, DDL_NgayTao, DDL_GhiChu,
                DDL_TrangThaiHoanTien, DDL_SoTienHoan
         FROM dondatlich
         WHERE DDL_Ma = ? AND ND_Ma = ?"
    );
    $stmt->execute([$ddlMa, $ndMa]);
    $don = $stmt->fetch(PDO::FETCH_ASSOC);
    if (!$don) {
        return null;
    }

    $stmt = $conn->prepare(
        "SELECT c.DV_Ma, dv.DV_Ten, c.CTD_SoLuong, c.CTD_KichCo,
                c.CTD_BatDau, c.CTD_KetThuc, c.CTD_DonGia, c.CTD_ThanhTien
         FROM chitietdon c
         JOIN dichvu dv ON dv.DV_Ma = c.DV_Ma
         WHERE c.DDL_Ma = ?
         ORDER BY c.CTD_Ma ASC"
    );
    $stmt->execute([$ddlMa]);
    $don['chi_tiet'] = $stmt->fetchAll(PDO::FETCH_ASSOC);
    return $don;
}

/** Dựng văn bản đơn hàng để AI chỉ trả lời dựa trên dữ liệu thật. */
function ai_van_ban_don_hang(array $ds, ?array $chiTiet = null): string
{
    if (!$ds && !$chiTiet) {
        return '(Khách chưa có đơn hàng nào hoặc không có mã đơn khớp.)';
    }
    $dong = [];
    foreach ($ds as $don) {
        $dong[] = '- Đơn #' . (int) $don['DDL_Ma']
            . ' | ' . (string) $don['DDL_TrangThai']
            . ' | ' . ai_tien((int) $don['DDL_TongTien'])
            . ' | tạo ngày ' . date('d/m/Y H:i', strtotime((string) $don['DDL_NgayTao']))
            . ' | hoàn tiền: ' . (string) ($don['DDL_TrangThaiHoanTien'] ?? 'Không');
    }
    if ($chiTiet !== null) {
        $dong[] = '';
        $dong[] = 'Chi tiết đơn #' . (int) $chiTiet['DDL_Ma'] . ':';
        foreach (($chiTiet['chi_tiet'] ?? []) as $ct) {
            $dong[] = '- ' . $ct['DV_Ten']
                . ' x' . (int) $ct['CTD_SoLuong']
                . ($ct['CTD_KichCo'] !== null && $ct['CTD_KichCo'] !== '' ? ' size ' . $ct['CTD_KichCo'] : '')
                . ' | ' . date('d/m/Y H:i', strtotime((string) $ct['CTD_BatDau']))
                . ' → ' . date('d/m/Y H:i', strtotime((string) $ct['CTD_KetThuc']))
                . ' | ' . ai_tien((int) $ct['CTD_ThanhTien']);
        }
    }
    return implode("\n", $dong);
}

/** Đếm số tin nhắn khách gửi trong X giây gần nhất (chống spam). */
function ai_dem_tin_khach(PDO $conn, int $chtMa, int $giay = 60): int
{
    $moc = date('Y-m-d H:i:s', time() - max(1, $giay));
    $stmt = $conn->prepare(
        "SELECT COUNT(*) FROM chat_tin_nhan
         WHERE CHT_Ma = ? AND CTN_NguoiGui = 'khach' AND CTN_ThoiDiem >= ?"
    );
    $stmt->execute([$chtMa, $moc]);
    return (int) $stmt->fetchColumn();
}

/** Đếm số câu trả lời của bot trong X giây gần nhất của một khách (giới hạn gọi AI). */
function ai_dem_luot_bot(PDO $conn, int $ndMa, int $giay = 60): int
{
    $moc = date('Y-m-d H:i:s', time() - max(1, $giay));
    $stmt = $conn->prepare(
        "SELECT COUNT(*)
         FROM chat_tin_nhan t
         JOIN chat_hoi_thoai h ON h.CHT_Ma = t.CHT_Ma
         WHERE h.ND_Ma = ? AND t.CTN_NguoiGui = 'bot' AND t.CTN_ThoiDiem >= ?"
    );
    $stmt->execute([$ndMa, $moc]);
    return (int) $stmt->fetchColumn();
}

/**
 * Lịch sử hội thoại của đúng khách, giới hạn số tin.
 * Trả về mảng ['role' => 'user'|'assistant', 'sender' => ..., 'content' => ...].
 */
function ai_lich_su_hoi_thoai(PDO $conn, int $chtMa, int $ndMa, int $gioiHan = 14, int $maxChars = 1600): array
{
    if ($chtMa <= 0 || $ndMa <= 0) {
        return [];
    }

    // Chỉ đọc lịch sử của hội thoại thuộc đúng khách.
    $stmt = $conn->prepare('SELECT COUNT(*) FROM chat_hoi_thoai WHERE CHT_Ma = ? AND ND_Ma = ?');
    $stmt->execute([$chtMa, $ndMa]);
    if ((int) $stmt->fetchColumn() === 0) {
        return [];
    }

    $gioiHan = max(1, min(30, $gioiHan));
    $stmt = $conn->prepare(
        "SELECT CTN_NguoiGui, CTN_NoiDung
         FROM chat_tin_nhan
         WHERE CHT_Ma = ?
         ORDER BY CTN_Ma DESC
         LIMIT " . $gioiHan
    );
    $stmt->execute([$chtMa]);
    $rows = array_reverse($stmt->fetchAll(PDO::FETCH_ASSOC));

    $ket_qua = [];
    foreach ($rows as $r) {
        $chu = (string) $r['CTN_NoiDung'];
        // Bỏ token nội bộ trước khi gửi cho AI.
        $chu = preg_replace('/\n?\[\[(?:sp|auto|nhanvien)[^\]]*\]\]\s*/u', '', $chu) ?? $chu;
        $chu = trim($chu);
        if ($chu === '') {
            continue;
        }
        $nguoiGui = (string) $r['CTN_NguoiGui'];
        $ket_qua[] = [
            'role' => $nguoiGui === 'khach' ? 'user' : 'assistant',
            'sender' => $nguoiGui,
            'content' => mb_substr($chu, 0, $maxChars, 'UTF-8'),
        ];
    }
    return $ket_qua;
}
