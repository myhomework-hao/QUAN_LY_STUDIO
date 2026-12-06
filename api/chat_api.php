<?php
declare(strict_types=1);

require_once '../config/app.php';
require_once '../config/db.php';
require_once '../config/auth.php';
require_once '../includes/security.php';
require_once '../includes/chat_goi_y.php';
require_once '../includes/ai_chat.php';

date_default_timezone_set('Asia/Ho_Chi_Minh');
header('Content-Type: application/json; charset=utf-8');

function chat_json(array $data, int $status = 200): never
{
    http_response_code($status);
    echo json_encode($data, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    exit;
}

function chat_require_customer(): int
{
    if (!da_dang_nhap()) {
        chat_json(['success' => false, 'message' => 'Bạn cần đăng nhập để sử dụng chat.'], 401);
    }

    if (vai_tro_hien_tai() !== 'khachhang') {
        chat_json(['success' => false, 'message' => 'Chức năng này dành cho khách hàng.'], 403);
    }

    $userId = ma_nguoi_dung_hien_tai();

    if ($userId <= 0) {
        chat_json(['success' => false, 'message' => 'Tài khoản không hợp lệ.'], 401);
    }

    return $userId;
}

function chat_read_input(): array
{
    if (stripos($_SERVER['CONTENT_TYPE'] ?? '', 'application/json') !== 0) {
        chat_json(['success' => false, 'message' => 'Yêu cầu không hợp lệ.'], 415);
    }

    $data = json_decode(file_get_contents('php://input') ?: '', true);

    if (!is_array($data)) {
        chat_json(['success' => false, 'message' => 'Dữ liệu gửi lên không hợp lệ.'], 400);
    }

    return $data;
}

function chat_int($value): ?int
{
    $so = filter_var($value, FILTER_VALIDATE_INT);
    return $so && $so > 0 ? $so : null;
}

function chat_get_owned_conversation(PDO $conn, int $conversationId, int $userId): array
{
    $stmt = $conn->prepare(
        'SELECT CHT_Ma, CHT_CheDo, CHT_TrangThai
         FROM chat_hoi_thoai
         WHERE CHT_Ma = ? AND ND_Ma = ?
         LIMIT 1'
    );
    $stmt->execute([$conversationId, $userId]);
    $conversation = $stmt->fetch(PDO::FETCH_ASSOC);

    if (!$conversation) {
        chat_json(['success' => false, 'message' => 'Không tìm thấy cuộc hội thoại.'], 404);
    }

    return $conversation;
}

function chat_hoi_thoai_gan_nhat(PDO $conn, int $userId): ?array
{
    $stmt = $conn->prepare(
        'SELECT CHT_Ma, CHT_TrangThai
         FROM chat_hoi_thoai
         WHERE ND_Ma = ?
         ORDER BY CHT_NgayCapNhat DESC, CHT_Ma DESC
         LIMIT 1'
    );
    $stmt->execute([$userId]);
    $hoiThoai = $stmt->fetch(PDO::FETCH_ASSOC);

    return $hoiThoai ?: null;
}

function chat_create_conversation(PDO $conn, int $userId, ?int $productId): int
{
    $title = 'Hỗ trợ khách hàng VIBE STUDIO';

    if ($productId !== null) {
        $stmt = $conn->prepare('SELECT DV_Ten FROM dichvu WHERE DV_Ma = ? AND DV_DangBan = 1 LIMIT 1');
        $stmt->execute([$productId]);
        $productName = $stmt->fetchColumn();

        if ($productName === false) {
            chat_json(['success' => false, 'message' => 'Sản phẩm không tồn tại hoặc đã ngừng bán.'], 404);
        }

        $title = mb_substr('Tư vấn: ' . $productName, 0, 150);
    }

    $now = date('Y-m-d H:i:s');
    $stmt = $conn->prepare(
        "INSERT INTO chat_hoi_thoai (ND_Ma, CHT_TieuDe, CHT_CheDo, CHT_TrangThai, CHT_NgayTao, CHT_NgayCapNhat)
         VALUES (?, ?, 'bot', 'dang_mo', ?, ?)"
    );
    $stmt->execute([$userId, $title, $now, $now]);

    return (int) $conn->lastInsertId();
}

function chat_save_message(PDO $conn, int $conversationId, string $sender, string $content, ?int $userId = null): array
{
    $now = date('Y-m-d H:i:s');
    $stmt = $conn->prepare(
        'INSERT INTO chat_tin_nhan (CHT_Ma, CTN_NguoiGui, ND_Ma, NV_Ma, CTN_NoiDung, CTN_ThoiDiem, CTN_DaDoc)
         VALUES (?, ?, ?, NULL, ?, ?, ?)'
    );
    $stmt->execute([$conversationId, $sender, $userId, $content, $now, 0]);

    // lastInsertId phai doc NGAY SAU INSERT; roi vao phat UPDATE thi MySQL tra 0.
    $maTinNhan = (int) $conn->lastInsertId();

    $conn->prepare('UPDATE chat_hoi_thoai SET CHT_NgayCapNhat = ? WHERE CHT_Ma = ?')->execute([$now, $conversationId]);

    return ['id' => $maTinNhan, 'sender' => $sender, 'content' => $content, 'created_at' => $now];
}

function chat_get_messages(PDO $conn, int $conversationId, int $afterId = 0): array
{
    $stmt = $conn->prepare(
        'SELECT CTN_Ma AS id, CTN_NguoiGui AS sender, CTN_NoiDung AS content, CTN_ThoiDiem AS created_at
         FROM chat_tin_nhan
         WHERE CHT_Ma = ? AND CTN_Ma > ?
         ORDER BY CTN_Ma ASC
         LIMIT 200'
    );
    $stmt->execute([$conversationId, $afterId]);
    $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);

    foreach ($rows as &$row) {
        $row['id'] = (int) $row['id'];
        $row = chat_bo_sung_san_pham($conn, $row);
    }

    return $rows;
}

function chat_mark_read(PDO $conn, int $conversationId): void
{
    $conn->prepare("UPDATE chat_tin_nhan SET CTN_DaDoc = 1 WHERE CHT_Ma = ? AND CTN_NguoiGui <> 'khach' AND CTN_DaDoc = 0")
        ->execute([$conversationId]);
}

function chat_info(PDO $conn, int $conversationId): array
{
    $stmt = $conn->prepare(
        'SELECT h.CHT_TrangThai AS status, h.CHT_CheDo AS mode, nd.ND_Ten AS staff_name
         FROM chat_hoi_thoai h
         LEFT JOIN nhanvien nv ON nv.NV_Ma = h.NV_Ma
         LEFT JOIN nguoidung nd ON nd.ND_Ma = nv.ND_Ma
         WHERE h.CHT_Ma = ?'
    );
    $stmt->execute([$conversationId]);
    return $stmt->fetch(PDO::FETCH_ASSOC) ?: ['status' => 'da_dong', 'mode' => 'bot', 'staff_name' => null];
}

function chat_make_reply(PDO $conn, string $message): ?array
{
    $text = mb_strtolower(trim($message), 'UTF-8');

    // Ưu tiên 1: yêu cầu gặp nhân viên (giữ hành vi cũ)
    if (chat_la_yeu_cau_nhan_vien($message)) {
        return [
            'reply' => 'Mình đã chuyển yêu cầu của bạn cho nhân viên VIBE STUDIO. '
                . 'Nhân viên sẽ phản hồi ngay tại khung chat này, bạn vui lòng chờ trong giây lát nhé.',
            'handoff' => true,
            'san_pham' => [],
        ];
    }

    // Ưu tiên 2: gợi ý sản phẩm từ CSDL
    $goiY = chat_tim_san_pham($conn, $message);
    if ($goiY !== null) {
        // Có ý định tìm sản phẩm nhưng không khớp → để AI trả lời (tránh báo "không tìm thấy" cứng)
        if (empty($goiY['san_pham'])) {
            return null;
        }
        $reply = $goiY['intro'];
        if ($goiY['token'] !== '') {
            $reply .= $goiY['token'];
        }
        return [
            'reply' => $reply,
            'handoff' => false,
            'san_pham' => $goiY['san_pham'],
        ];
    }

    // Ưu tiên 3: các kịch bản bot cũ

    if (str_contains($text, 'giá') || str_contains($text, 'bao nhiêu') || str_contains($text, 'chi phí')) {
        return [
            'reply' => 'Bạn có thể xem giá thuê và đơn vị tính ngay trên thẻ sản phẩm hoặc trang chi tiết sản phẩm. '
                . 'Nếu bạn cần tư vấn giá cho thời gian thuê cụ thể, hãy nhắn “Gặp nhân viên”.',
            'handoff' => false
        ];
    }

    if (str_contains($text, 'đặt thuê') || str_contains($text, 'đặt lịch') || str_contains($text, 'thuê như thế nào')) {
        return [
            'reply' => 'Bạn hãy chọn sản phẩm, nhấn “Thuê ngay”, chọn thời gian thuê, sau đó kiểm tra lại đơn trước khi xác nhận. '
                . 'Nếu cần trợ giúp, hãy nhắn “Gặp nhân viên”.',
            'handoff' => false
        ];
    }

    if (
        str_contains($text, 'xin chào') || str_contains($text, 'chào bạn') ||
        str_contains($text, 'hello') || preg_match('/^hi[!. ]*$/u', $text)
    ) {
        return [
            'reply' => 'Xin chào bạn! VIBE STUDIO có thể hỗ trợ thông tin sản phẩm, giá thuê và cách đặt lịch. Bạn muốn tìm hiểu điều gì?',
            'handoff' => false
        ];
    }

    // Không khớp rule nào → trả null để caller thử AI (gọi mạng ngoài transaction)
    return null;
}

/**
 * Chuyển hội thoại sang chế độ chờ nhân viên.
 * Chỉ chuyển khi hội thoại chưa đóng và chưa có nhân viên hỗ trợ.
 * Trả về true nếu hội thoại đang ở trạng thái chờ/hỗ trợ sau khi gọi.
 */
function chat_chuyen_nhan_vien(PDO $conn, int $conversationId, int $userId, ?array &$tinMoi = null): bool
{
    $now = date('Y-m-d H:i:s');
    $stmt = $conn->prepare(
        "UPDATE chat_hoi_thoai
         SET CHT_CheDo = 'nhanvien', CHT_TrangThai = 'cho_nhan_vien', CHT_NgayCapNhat = ?
         WHERE CHT_Ma = ? AND ND_Ma = ? AND CHT_TrangThai = 'dang_mo'"
    );
    $stmt->execute([$now, $conversationId, $userId]);

    if ($stmt->rowCount() === 1) {
        $tinMoi = chat_save_message(
            $conn,
            $conversationId,
            'bot',
            'Mình đã chuyển yêu cầu của bạn cho nhân viên VIBE STUDIO. '
            . 'Nhân viên sẽ phản hồi ngay tại khung chat này, bạn vui lòng chờ trong giây lát nhé.'
        );
    }

    $stmt = $conn->prepare('SELECT CHT_TrangThai FROM chat_hoi_thoai WHERE CHT_Ma = ? AND ND_Ma = ?');
    $stmt->execute([$conversationId, $userId]);
    $trangThai = (string) $stmt->fetchColumn();

    return in_array($trangThai, ['cho_nhan_vien', 'dang_ho_tro'], true);
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    header('Allow: POST');
    chat_json(['success' => false, 'message' => 'API này chỉ nhận yêu cầu POST.'], 405);
}

$userId = chat_require_customer();
$data = chat_read_input();

if (!csrf_hop_le($data['csrf'] ?? null)) {
    chat_json(['success' => false, 'message' => 'Phiên làm việc đã hết hạn, vui lòng tải lại trang và thử lại.'], 403);
}

// Sau khi đọc xong session, nhả khóa để poll thường xuyên không chặn trang khác.
session_write_close();

$action = trim((string) ($data['action'] ?? 'send'));

try {
    if ($action === 'open') {
        $hoiThoai = chat_hoi_thoai_gan_nhat($conn, $userId);

        if ($hoiThoai === null) {
            chat_json(['success' => true, 'conversation_id' => null, 'messages' => []]);
        }

        $conversationId = (int) $hoiThoai['CHT_Ma'];
        chat_kiem_tra_cho_nv($conn, $conversationId, $userId);
        $messages = chat_get_messages($conn, $conversationId);
        chat_mark_read($conn, $conversationId);

        chat_json(['success' => true, 'conversation_id' => $conversationId, 'messages' => $messages] + chat_info($conn, $conversationId));
    }

    if ($action === 'history' || $action === 'poll') {
        $conversationId = chat_int($data['conversation_id'] ?? null);

        if ($conversationId === null) {
            chat_json(['success' => true, 'messages' => []]);
        }

        chat_get_owned_conversation($conn, $conversationId, $userId);

        $afterId = $action === 'poll' ? (int) ($data['after_id'] ?? 0) : 0;
        chat_kiem_tra_cho_nv($conn, $conversationId, $userId);
        $messages = chat_get_messages($conn, $conversationId, max(0, $afterId));

        if ($messages) {
            chat_mark_read($conn, $conversationId);
        }

        chat_json(['success' => true, 'messages' => $messages] + chat_info($conn, $conversationId));
    }

    if ($action === 'close') {
        $conversationId = chat_int($data['conversation_id'] ?? null);

        if ($conversationId === null) {
            chat_json(['success' => true]);
        }

        chat_get_owned_conversation($conn, $conversationId, $userId);

        $now = date('Y-m-d H:i:s');
        $conn->prepare("UPDATE chat_hoi_thoai SET CHT_TrangThai = 'da_dong', CHT_NgayDong = ?, CHT_NgayCapNhat = ? WHERE CHT_Ma = ? AND CHT_TrangThai <> 'da_dong'")
            ->execute([$now, $now, $conversationId]);

        chat_json(['success' => true, 'status' => 'da_dong']);
    }

    if ($action === 'request_staff') {
        $conversationId = chat_int($data['conversation_id'] ?? null);

        if ($conversationId === null) {
            $hoiThoai = chat_hoi_thoai_gan_nhat($conn, $userId);
            if ($hoiThoai !== null && $hoiThoai['CHT_TrangThai'] !== 'da_dong') {
                $conversationId = (int) $hoiThoai['CHT_Ma'];
            } else {
                $conversationId = chat_create_conversation($conn, $userId, chat_int($data['product_id'] ?? null));
            }
        }

        $conversation = chat_get_owned_conversation($conn, $conversationId, $userId);

        if ($conversation['CHT_TrangThai'] === 'da_dong') {
            chat_json(['success' => false, 'message' => 'Cuộc hội thoại đã đóng. Vui lòng bắt đầu cuộc trò chuyện mới.'], 409);
        }

        $sauMa = max(0, (int) ($data['after_id'] ?? 0));

        $conn->beginTransaction();
        $daChuyen = chat_chuyen_nhan_vien($conn, $conversationId, $userId);
        $conn->commit();

        $messages = chat_get_messages($conn, $conversationId, $sauMa);

        chat_json([
            'success' => true,
            'conversation_id' => $conversationId,
            'messages' => $messages,
            'handoff' => $daChuyen,
            'ai_error' => false,
        ] + chat_info($conn, $conversationId));
    }

    if ($action !== 'send') {
        chat_json(['success' => false, 'message' => 'Hành động không hợp lệ.'], 400);
    }

    $message = trim((string) ($data['message'] ?? ''));

    if ($message === '') {
        chat_json(['success' => false, 'message' => 'Bạn chưa nhập nội dung tin nhắn.'], 422);
    }

    if (mb_strlen($message, 'UTF-8') > 2000) {
        chat_json(['success' => false, 'message' => 'Tin nhắn không được vượt quá 2000 ký tự.'], 422);
    }

    $conversationId = chat_int($data['conversation_id'] ?? null);
    $productId = chat_int($data['product_id'] ?? null);

    $conn->beginTransaction();

    if ($conversationId === null) {
        $hoiThoai = chat_hoi_thoai_gan_nhat($conn, $userId);

        if ($hoiThoai !== null && $hoiThoai['CHT_TrangThai'] !== 'da_dong') {
            $conversationId = (int) $hoiThoai['CHT_Ma'];
        } else {
            $conversationId = chat_create_conversation($conn, $userId, $productId);
        }
    }

    $conversation = chat_get_owned_conversation($conn, $conversationId, $userId);

    if ($conversation['CHT_TrangThai'] === 'da_dong') {
        $conn->rollBack();
        chat_json(['success' => false, 'message' => 'Cuộc hội thoại đã đóng. Vui lòng bắt đầu cuộc trò chuyện mới.'], 409);
    }

    // Chống gửi trùng: cùng nội dung trong 4 giây thì coi như một tin.
    $stmt = $conn->prepare(
        "SELECT CTN_NoiDung, CTN_ThoiDiem
         FROM chat_tin_nhan
         WHERE CHT_Ma = ? AND CTN_NguoiGui = 'khach'
         ORDER BY CTN_Ma DESC
         LIMIT 1"
    );
    $stmt->execute([$conversationId]);
    $tinTruoc = $stmt->fetch(PDO::FETCH_ASSOC);
    if ($tinTruoc && trim((string) $tinTruoc['CTN_NoiDung']) === $message) {
        $cach = time() - (int) strtotime((string) $tinTruoc['CTN_ThoiDiem']);
        if ($cach >= 0 && $cach <= 4) {
            $conn->rollBack();
            chat_json([
                'success' => true,
                'conversation_id' => $conversationId,
                'messages' => [],
                'handoff' => false,
                'duplicate' => true,
                'ai_error' => false,
            ] + chat_info($conn, $conversationId));
        }
    }

    $moi = [chat_save_message($conn, $conversationId, 'khach', $message, $userId)];

    $dangChoNhanVien = in_array($conversation['CHT_TrangThai'], ['cho_nhan_vien', 'dang_ho_tro'], true)
        || $conversation['CHT_CheDo'] === 'nhanvien';

    // Commit tin nhắn khách trước, tránh giữ transaction trong lúc gọi AI (mạng).
    $conn->commit();

    $chuyenNhanVien = $dangChoNhanVien;
    $aiError = false;
    $biGioiHanAi = false;

    if (!$dangChoNhanVien) {
        if (chat_la_yeu_cau_nhan_vien($message)) {
            // Khách chủ động xin gặp nhân viên: chuyển ngay, AI không trả lời.
            $tinChuyen = null;
            $conn->beginTransaction();
            $chuyenNhanVien = chat_chuyen_nhan_vien($conn, $conversationId, $userId, $tinChuyen);
            $conn->commit();
            if ($tinChuyen !== null) {
                $moi[] = $tinChuyen;
            }
        } else {
            $cauHinhAi = ai_service()->cau_hinh();
            $gioiHanAi = max(1, (int) ($cauHinhAi['rate_limit_per_minute'] ?? 12));
            $biGioiHanAi = ai_dem_luot_bot($conn, $userId, 60) >= $gioiHanAi;

            $kqAi = null;
            $aiSanSang = ai_san_sang();
            if ($aiSanSang && !$biGioiHanAi) {
                // Gọi mạng NGOÀI transaction, chỉ truyền hội thoại của đúng khách.
                $kqAi = ai_tra_loi_chi_tiet($conn, $message, [
                    'conversation_id' => $conversationId,
                    'user_id' => $userId,
                ]);
            }

            $aiReply = '';
            if ($kqAi !== null && !empty($kqAi['ok'])) {
                $aiReply = trim((string) $kqAi['text']);
                $chuyenNhanVien = chat_co_token_nhan_vien($aiReply);
                $aiReply = trim(chat_xoa_token_nhan_vien($aiReply));

                if ($aiReply === '') {
                    if ($chuyenNhanVien) {
                        // AI chỉ trả token chuyển nhân viên: dùng câu bàn giao thân thiện thay vì báo lỗi.
                        $aiReply = 'Mình đã chuyển yêu cầu của bạn cho nhân viên VIBE STUDIO. '
                            . 'Nhân viên sẽ phản hồi ngay tại khung chat này, bạn vui lòng chờ trong giây lát nhé.';
                    } else {
                        $aiReply = ai_thong_diep_loi();
                        $aiError = true;
                    }
                } elseif (strpos($aiReply, '[[sp:') === false) {
                    // AI chưa gắn token sản phẩm: ghép từ kết quả tìm kiếm từ khóa (dự phòng).
                    $goiY = chat_tim_san_pham($conn, $message);
                    if ($goiY !== null && !empty($goiY['san_pham'])) {
                        $ids = [];
                        foreach ($goiY['san_pham'] as $sp) {
                            $ids[] = (int) $sp['id'];
                        }
                        $ids = array_values(array_unique($ids));
                        if ($ids) {
                            $aiReply .= "\n[[sp:" . implode(',', $ids) . ']]';
                        }
                    }
                }
            } else {
                // AI lỗi/chưa cấu hình: dùng kịch bản cũ làm phương án dự phòng.
                $traLoi = $biGioiHanAi ? null : chat_make_reply($conn, $message);

                if ($traLoi !== null) {
                    $aiReply = (string) $traLoi['reply'];
                    $chuyenNhanVien = (bool) $traLoi['handoff'];
                } else {
                    $aiError = true;
                    $aiReply = $biGioiHanAi
                        ? 'Bạn gửi tin nhắn hơi nhanh nên trợ lý AI tạm nghỉ một chút. '
                            . 'Bạn chờ khoảng một phút rồi nhắn lại, hoặc nhắn "Gặp nhân viên" để được hỗ trợ trực tiếp nhé.'
                        : (!$aiSanSang
                            ? ai_thong_diep_loi(['loai_loi' => 'chua_cau_hinh'])
                            : ai_thong_diep_loi($kqAi ?? []));
                }
            }

            $conn->beginTransaction();

            // Nhân viên có thể vừa tiếp nhận trong lúc gọi AI: khóa dòng và kiểm tra lại
            // để AI không chen vào cuộc trò chuyện đã có người hỗ trợ.
            $stmt = $conn->prepare(
                'SELECT CHT_TrangThai, CHT_CheDo FROM chat_hoi_thoai WHERE CHT_Ma = ? AND ND_Ma = ? FOR UPDATE'
            );
            $stmt->execute([$conversationId, $userId]);
            $trangThaiMoi = $stmt->fetch(PDO::FETCH_ASSOC);
            $daCoNhanVien = !$trangThaiMoi
                || $trangThaiMoi['CHT_CheDo'] === 'nhanvien'
                || in_array($trangThaiMoi['CHT_TrangThai'], ['cho_nhan_vien', 'dang_ho_tro', 'da_dong'], true);

            if ($daCoNhanVien) {
                $conn->rollBack();
            } else {
                $moi[] = chat_save_message($conn, $conversationId, 'bot', $aiReply);

                if ($chuyenNhanVien) {
                    // Chỉ chuyển khi vẫn đang ở chế độ bot; không ghi đè nếu nhân viên vừa nhận.
                    $conn->prepare(
                        "UPDATE chat_hoi_thoai
                         SET CHT_CheDo = 'nhanvien', CHT_TrangThai = 'cho_nhan_vien', CHT_NgayCapNhat = ?
                         WHERE CHT_Ma = ? AND ND_Ma = ? AND CHT_TrangThai = 'dang_mo'"
                    )->execute([date('Y-m-d H:i:s'), $conversationId, $userId]);
                }
                $conn->commit();
            }
        }
    }

    $tinXinLoi = chat_kiem_tra_cho_nv($conn, $conversationId, $userId);
    if ($tinXinLoi !== null) {
        $moi[] = $tinXinLoi;
    }

    $moi = array_map(static fn (array $m): array => chat_bo_sung_san_pham($conn, $m), $moi);

    chat_json([
        'success' => true,
        'conversation_id' => $conversationId,
        'messages' => $moi,
        'handoff' => $chuyenNhanVien,
        'ai_error' => $aiError,
        'ai_limited' => $biGioiHanAi,
    ] + chat_info($conn, $conversationId));
} catch (Throwable $e) {
    if ($conn->inTransaction()) {
        $conn->rollBack();
    }

    error_log('Chat API error: ' . $e->getMessage());

    chat_json(['success' => false, 'message' => 'Không thể xử lý tin nhắn lúc này. Vui lòng thử lại sau.'], 500);
}