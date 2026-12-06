<?php
/**
 * includes/ai_chat.php
 * Cầu nối giữa chat_api.php và AIService:
 *  - Dựng ngữ cảnh thật từ CSDL (danh mục, lịch trống, đơn hàng của đúng khách).
 *  - Đọc lịch sử hội thoại để AI hiểu ngữ cảnh nhiều lượt.
 *  - Giữ hàm ai_tra_loi(PDO, string) cũ cho nơi khác nếu có gọi.
 */

require_once __DIR__ . '/ai_du_lieu.php';
require_once __DIR__ . '/ai_system_prompt.php';
require_once __DIR__ . '/chat_goi_y.php';
require_once __DIR__ . '/../services/AIService.php';

/** Một instance AIService cho mỗi request. */
function ai_service(): AIService
{
    static $service = null;
    if ($service === null) {
        $service = new AIService();
    }
    return $service;
}

/** Có ít nhất một provider đã cấu hình khóa hay chưa. */
function ai_san_sang(): bool
{
    return ai_service()->co_provider();
}

/** Giữ tương thích: trả danh mục dạng văn bản. */
function ai_lay_context_san_pham(PDO $conn): string
{
    return ai_van_ban_danh_muc($conn);
}

/** Người gửi này có phải nhân viên không (để AI biết ai đang nói). */
function ai_nhan_tin_nhan_vien(string $nguoiGui): string
{
    return $nguoiGui === 'nhanvien' ? '[Nhân viên VIBE] ' : '';
}

/**
 * Dựng văn bản ngữ cảnh động theo đúng câu khách vừa hỏi.
 */
function ai_tao_ngu_canh(PDO $conn, string $message, array $tuyChon = []): array
{
    $nganSach = ai_trich_ngan_sach($message);
    $goiY = ai_tim_dich_vu($conn, $message, null, $nganSach, 6);

    // Khách nêu ngân sách nhưng chưa khớp tên: gợi ý thêm các món trong tầm giá.
    if ($nganSach !== null && count($goiY) < 3) {
        $them = ai_tim_dich_vu($conn, '', ai_nhan_dien_loai($message), $nganSach, 6);
        $daCo = [];
        foreach ($goiY as $dv) {
            $daCo[$dv['id']] = true;
        }
        foreach ($them as $dv) {
            if (!isset($daCo[$dv['id']])) {
                $goiY[] = $dv;
            }
            if (count($goiY) >= 6) {
                break;
            }
        }
    }

    // Kiểm tra lịch nếu khách nêu ngày/giờ.
    $traCuu = '';
    $khoang = ai_trich_khoang_thoi_gian($message);
    if ($khoang !== null) {
        if ($goiY) {
            $dong = [];
            foreach (array_slice($goiY, 0, 3) as $dv) {
                $kq = ai_kiem_tra_trong_lich($conn, $dv['id'], $khoang['bat_dau'], $khoang['ket_thuc']);
                if (empty($kq['ok'])) {
                    continue;
                }
                $trangThai = !empty($kq['bi_khoa'])
                    ? 'bị khóa lịch'
                    : (!empty($kq['kha_dung'])
                        ? 'còn chỗ (còn ' . (int) $kq['con_lai'] . '/' . (int) $kq['tong_kho'] . ')'
                        : 'hết chỗ');
                $dong[] = '- ' . $dv['ma'] . ' ' . $dv['ten']
                    . ' | ' . date('d/m/Y H:i', strtotime($khoang['bat_dau']))
                    . ' → ' . date('d/m/Y H:i', strtotime($khoang['ket_thuc']))
                    . ' | ' . $trangThai;
            }
            $traCuu = $dong ? implode("\n", $dong) : '(Không đủ dữ liệu để kết luận lịch trống.)';
        } else {
            $traCuu = '(Khách nêu thời gian nhưng chưa xác định dịch vụ. Hãy hỏi lại khách muốn thuê dịch vụ nào.)';
        }
    }

    // Đơn hàng: chỉ khi khách hỏi và chỉ lấy đơn của chính khách.
    $donHang = '';
    if (preg_match('/(đơn|don hang|đơn hàng|mã đơn|ma don|order|giao dịch)/iu', $message)) {
        $ndMa = (int) ($tuyChon['user_id'] ?? 0);
        if ($ndMa > 0) {
            $dsDon = ai_don_hang_gan_nhat($conn, $ndMa, 5);
            $chiTiet = null;
            if (preg_match('/(?:đơn|don|order|#)\s*#?\s*(\d{1,7})/iu', $message, $m)) {
                $chiTiet = ai_chi_tiet_don($conn, $ndMa, (int) $m[1]);
            }
            $donHang = ai_van_ban_don_hang($dsDon, $chiTiet);
        } else {
            $donHang = '(Không xác định được tài khoản khách.)';
        }
    }

    return [
        'danh_muc' => ai_van_ban_danh_muc_gon($conn),
        'goi_y' => ai_van_ban_dich_vu($goiY),
        'tra_cuu' => $traCuu,
        'don_hang' => $donHang,
        'san_pham_goi_y' => $goiY,
        'ngan_sach' => $nganSach,
        'khoang_thoi_gian' => $khoang,
    ];
}

/** Bỏ tin nhắn khách vừa lưu khỏi lịch sử để không gửi trùng hai lần. */
function ai_bo_tin_hien_tai(array $lichSu, string $message): array
{
    $message = trim($message);
    for ($i = count($lichSu) - 1; $i >= 0; $i--) {
        if (($lichSu[$i]['role'] ?? '') === 'user' && trim((string) $lichSu[$i]['content']) === $message) {
            array_splice($lichSu, $i, 1);
            break;
        }
    }
    return $lichSu;
}

/**
 * Gọi AI và trả kết quả đầy đủ (để chat_api biết có lỗi hay không).
 *
 * @param array $tuyChon conversation_id, user_id
 */
function ai_tra_loi_chi_tiet(PDO $conn, string $message, array $tuyChon = []): array
{
    $service = ai_service();
    if (!$service->co_provider()) {
        return [
            'ok' => false,
            'text' => null,
            'loai_loi' => 'chua_cau_hinh',
            'thong_bao' => 'Trợ lý AI chưa được cấu hình.',
            'ngu_canh' => null,
        ];
    }

    $cauHinh = $service->cau_hinh();
    $nguCanh = ai_tao_ngu_canh($conn, $message, $tuyChon);

    $heThong = ai_system_prompt(
        $nguCanh['danh_muc'],
        $nguCanh['goi_y'],
        $nguCanh['tra_cuu'],
        $nguCanh['don_hang']
    );

    $lichSu = [];
    $chtMa = (int) ($tuyChon['conversation_id'] ?? 0);
    $ndMa = (int) ($tuyChon['user_id'] ?? 0);
    if ($chtMa > 0 && $ndMa > 0) {
        $lichSu = ai_lich_su_hoi_thoai(
            $conn,
            $chtMa,
            $ndMa,
            (int) ($cauHinh['history_limit'] ?? 10),
            (int) ($cauHinh['history_message_chars'] ?? 1000)
        );
        $lichSu = ai_bo_tin_hien_tai($lichSu, $message);
    }

    $messages = [['role' => 'system', 'content' => $heThong]];
    foreach ($lichSu as $tin) {
        $noiDung = ai_nhan_tin_nhan_vien((string) ($tin['sender'] ?? '')) . $tin['content'];
        $messages[] = ['role' => $tin['role'] === 'assistant' ? 'assistant' : 'user', 'content' => $noiDung];
    }
    $messages[] = ['role' => 'user', 'content' => mb_substr($message, 0, (int) ($cauHinh['message_max_chars'] ?? 2000), 'UTF-8')];

    $kq = $service->tra_loi($messages, [
        'temperature' => (float) ($cauHinh['temperature'] ?? 0.55),
        'max_tokens' => (int) ($cauHinh['max_tokens'] ?? 700),
    ]);

    return [
        'ok' => !empty($kq['ok']),
        'text' => $kq['ok'] ? (string) $kq['text'] : null,
        'provider' => $kq['provider'] ?? null,
        'loai_loi' => $kq['loai_loi'] ?? null,
        'thong_bao' => $kq['thong_bao'] ?? null,
        'ngu_canh' => $nguCanh,
    ];
}

/**
 * Giữ chữ ký cũ ai_tra_loi(PDO $conn, string $message).
 * Tham số thứ 3 tùy chọn để chat_api truyền thêm hội thoại/khách.
 */
function ai_tra_loi(PDO $conn, string $message, array $tuyChon = []): ?string
{
    $kq = ai_tra_loi_chi_tiet($conn, $message, $tuyChon);
    return $kq['ok'] ? $kq['text'] : null;
}

/** Câu thông báo thân thiện khi AI lỗi (không lộ chi tiết kỹ thuật). */
function ai_thong_diep_loi(array $kq = []): string
{
    if (($kq['loai_loi'] ?? '') === 'chua_cau_hinh') {
        return 'Trợ lý AI hiện chưa được cấu hình. Bạn có thể nhắn "Gặp nhân viên" để được hỗ trợ trực tiếp nhé.';
    }
    return 'Trợ lý AI đang tạm thời gián đoạn nên chưa trả lời được ngay. '
        . 'Mình đã ghi nhận tin nhắn của bạn. Bạn có thể thử lại sau ít phút hoặc nhắn "Gặp nhân viên" để được hỗ trợ trực tiếp.';
}
