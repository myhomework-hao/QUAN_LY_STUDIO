<?php
require_once '../config/app.php';
require_once '../config/auth.php';
require_once '../config/db.php';
require_once '../includes/cart_helper.php';
require_once '../includes/coupon_helper.php';
require_once '../includes/donhang.php';
require_once '../includes/security.php';

yeu_cau_vai_tro('khachhang');

$ma_nguoi_dung = ma_nguoi_dung_hien_tai();

// Lấy thông tin khách hàng
$stmt = $conn->prepare("SELECT ND_Ten, ND_Email, ND_SDT FROM nguoidung WHERE ND_Ma = ?");
$stmt->execute([$ma_nguoi_dung]);
$khach = $stmt->fetch(PDO::FETCH_ASSOC) ?: ['ND_Ten' => '', 'ND_Email' => '', 'ND_SDT' => ''];

$cart_items = lay_gio_hang($conn);
$totals     = tinh_tong_gio_hang($cart_items);

// Combo giảm trên tiền các món thuộc combo; mã giảm giá tính trên số còn lại sau combo.
$combo      = tinh_giam_combo($cart_items);
$giam_combo = (float) $combo['tong_giam'];
$sau_combo  = max(0, (float) $totals['subtotal'] - $giam_combo);
$giam_may_anh = giam_thue_dai_han($cart_items);

// ===== COUPON =====
$coupon_code = $_SESSION['coupon_code'] ?? '';
$coupon_info = null;
$discount    = 0.0;

if ($coupon_code !== '') {
    $kq = kiem_tra_ma_giam_gia($conn, $coupon_code, $sau_combo);
    if ($kq['ok']) {
        $coupon_info = $kq['coupon'];
        $discount    = (float) $kq['discount'];
    } else {
        unset($_SESSION['coupon_code']);
        $coupon_code = '';
    }
}
$totals['combo']         = $giam_combo;
$totals['giam_may_anh']  = $giam_may_anh;
$totals['discount']      = $discount;
$totals['total']         = max(0, $sau_combo - $discount - $giam_may_anh);
// ==================

$empty = empty($cart_items);

$cac_phuong_thuc = [
    'tien_mat' => 'Tiền mặt',
    'qr'       => 'Chuyển khoản QR giả lập',
];

// Ngân hàng nhận hoàn tiền khi đơn bị hủy (danh sách dùng chung với trang hoàn tiền của nhân viên).
$ds_ngan_hang = danh_sach_ngan_hang();

$dat_hang_thanh_cong = false;
$ma_don              = 0;
$phuong_thuc_da_chon = '';
$loi_form            = '';
$ten_nguoi_thue  = trim($_POST['ten']     ?? ($khach['ND_Ten'] ?? ''));
$sdt_nguoi_thue  = trim($_POST['sdt']     ?? ($khach['ND_SDT'] ?? ''));
$cccd_nguoi_thue = trim($_POST['cccd']    ?? '');
$dia_chi         = trim($_POST['dia_chi'] ?? '');
// Thông tin nhận hoàn tiền (bắt buộc với mọi đơn để nhân viên có căn cứ chuyển hoàn).
$ngan_hang_nhan  = trim($_POST['ngan_hang'] ?? '');
$so_tk_nhan      = trim($_POST['so_tk']     ?? '');
$chu_tk_nhan     = trim($_POST['chu_tk']    ?? ($ten_nguoi_thue !== '' ? $ten_nguoi_thue : ''));

// A2: sau khi xác nhận thanh toán/cọc thành công sẽ quay về với thông báo.
if (isset($_GET['ok'], $_SESSION['dat_hang_ket_qua']) && is_array($_SESSION['dat_hang_ket_qua'])) {
    $kq = $_SESSION['dat_hang_ket_qua'];
    if (isset($kq['ma_don'], $kq['phuong_thuc'])) {
        $dat_hang_thanh_cong = true;
        $ma_don = (int) $kq['ma_don'];
        $phuong_thuc_da_chon = (string) $kq['phuong_thuc'];
        $ten_nguoi_thue = (string) ($kq['ten_nguoi_thue'] ?? $ten_nguoi_thue);
    }
    unset($_SESSION['dat_hang_ket_qua']);
}

if ($_SERVER['REQUEST_METHOD'] === 'POST' && !$empty) {

    if (!csrf_hop_le()) {
        $loi_form = 'Phiên làm việc đã hết hạn, vui lòng tải lại trang và thử lại.';
    }

    // ===== RE-VALIDATE COUPON NGAY TRƯỚC KHI XỬ LÝ =====
    if ($loi_form === '' && $coupon_code !== '') {
        $kq_recheck = kiem_tra_ma_giam_gia($conn, $coupon_code, $sau_combo);
        if (!$kq_recheck['ok']) {
            $loi_form = 'Mã giảm giá không còn hiệu lực: ' . $kq_recheck['message']
                      . ' Vui lòng bỏ mã hoặc thử mã khác.';
        } else {
            $discount           = (float) $kq_recheck['discount'];
            $totals['discount'] = $discount;
            $totals['total']    = max(0, $sau_combo - $discount - $giam_may_anh);
        }
    }
    // ===================================================

    $ma_phuong_thuc = $_POST['payment'] ?? 'tien_mat';
    $ghi_chu        = trim($_POST['note'] ?? '');

    $cac_dong = [];

    // Chỉ validate form nếu coupon đã pass
    if ($loi_form === '') {
        if ($ten_nguoi_thue === '' || mb_strlen($ten_nguoi_thue) > 100) {
            $loi_form = 'Vui lòng nhập họ tên người thuê (tối đa 100 ký tự).';
        } elseif (!preg_match('/^0[0-9]{9,10}$/', $sdt_nguoi_thue)) {
            $loi_form = 'Số điện thoại không hợp lệ (bắt đầu bằng 0, gồm 10 hoặc 11 chữ số).';
        } elseif (!preg_match('/^(\d{9}|\d{12})$/', $cccd_nguoi_thue)) {
            $loi_form = 'Vui lòng nhập số CCCD/CMND hợp lệ (9 hoặc 12 chữ số).';
        } elseif ($dia_chi === '' || mb_strlen($dia_chi) > 255) {
            $loi_form = 'Vui lòng nhập địa chỉ (tối đa 255 ký tự).';
        } elseif (!isset($cac_phuong_thuc[$ma_phuong_thuc])) {
            $loi_form = 'Phương thức thanh toán không hợp lệ.';
        } elseif (!isset($ds_ngan_hang[$ngan_hang_nhan])) {
            $loi_form = 'Vui lòng chọn ngân hàng nhận hoàn tiền.';
        } elseif ($so_tk_nhan === '' || !preg_match('/^[0-9A-Za-z]{4,30}$/', $so_tk_nhan)) {
            $loi_form = 'Số tài khoản nhận hoàn tiền không hợp lệ (4-30 ký tự, chữ hoặc số).';
        } elseif ($chu_tk_nhan === '' || mb_strlen($chu_tk_nhan) > 100) {
            $loi_form = 'Vui lòng nhập tên chủ tài khoản nhận hoàn tiền (tối đa 100 ký tự).';
        } elseif (mb_strlen($ghi_chu) > 1000) {
            $loi_form = 'Ghi chú không được dài quá 1000 ký tự.';
        } else {
            foreach ($cart_items as $item) {
                $tg = thoi_gian_thue((string) $item['don_vi'], (string) $item['bat_dau'], (string) $item['ket_thuc']);
                if ($tg === null) {
                    $loi_form = 'Vui lòng chọn lại thời gian thuê hợp lệ cho "' . $item['ten'] . '".';
                    break;
                }
                if (strtotime($tg['bat_dau']) <= time()) {
                    $loi_form = 'Thời gian thuê của "' . $item['ten'] . '" đã qua, vui lòng chọn lại.';
                    break;
                }
                if (strtotime($tg['ket_thuc']) <= time()) {
                    $loi_form = 'Thời gian thuê của "' . $item['ten'] . '" đã qua, vui lòng chọn lại.';
                    break;
                }
                $cac_dong[] = ['item' => $item, 'tg' => $tg];
            }
        }
    }

    if ($loi_form === '') {
        try {
            // Kiểm tra nhanh còn chỗ trước khi chuyển sang bước cọc/thanh toán (A2: chưa tạo đơn).
            $phong_da_chon = [];
            foreach ($cac_dong as $dong) {
                $ma_phong_dong = (int) ($dong['item']['phong_chup_id'] ?? 0);
                if ($ma_phong_dong <= 0 && (string) ($dong['item']['loai'] ?? '') === 'phong_chup') {
                    $ma_phong_dong = (int) $dong['item']['id'];
                }
                $ten_phong_dong = (string) ($dong['item']['phong_chup_ten'] ?? '');
                foreach ($phong_da_chon as $phong_cu) {
                    if ((int) $phong_cu['id'] === $ma_phong_dong && $ma_phong_dong > 0
                        && strtotime($dong['tg']['bat_dau']) < strtotime($phong_cu['ket_thuc'])
                        && strtotime($dong['tg']['ket_thuc']) > strtotime($phong_cu['bat_dau'])) {
                        throw new DomainException('Phòng chụp ' . ($ten_phong_dong !== '' ? $ten_phong_dong : 'đã chọn') . ' bị trùng khung giờ trong giỏ hàng.');
                    }
                }
                if ($ma_phong_dong > 0) {
                    $phong_da_chon[] = [
                        'id' => $ma_phong_dong,
                        'bat_dau' => $dong['tg']['bat_dau'],
                        'ket_thuc' => $dong['tg']['ket_thuc'],
                    ];
                }
                $kich_co_check = (string) ($dong['item']['kich_co'] ?? '');
                $ma_dich_vu_check = (int) $dong['item']['id'];
                if ($ma_dich_vu_check >= 93 && $ma_dich_vu_check <= 100) {
                    $kich_co_check = '';
                } else {
                    $stmt_size_check = $conn->prepare(
                        "SELECT COUNT(*) FROM dichvu_kichco WHERE DV_Ma = ? AND DVK_DangHoatDong = 1"
                    );
                    $stmt_size_check->execute([$ma_dich_vu_check]);
                    if ((int) $stmt_size_check->fetchColumn() === 0) {
                        $kich_co_check = '';
                    }
                }
                kiem_tra_con_cho(
                    $conn, (int) $dong['item']['id'], $dong['item']['ten'],
                    $dong['tg']['bat_dau'], $dong['tg']['ket_thuc'], (int) $dong['item']['qty'],
                    $kich_co_check
                );
                kiem_tra_phong_chup(
                    $conn,
                    (int) ($dong['item']['phong_chup_id'] ?? 0),
                    (string) ($dong['item']['phong_chup_ten'] ?? ''),
                    $dong['tg']['bat_dau'],
                    $dong['tg']['ket_thuc']
                );
            }

            $tong_can_thu = (float) $totals['total'];
            // Tiền mặt: cọc 25%. Chuyển khoản QR giả lập: thu đủ 100% và giảm thêm 5% vì thanh toán toàn bộ online.
            $giam_online = 0.0;
            if ($ma_phuong_thuc === 'tien_mat') {
                $so_tien_can_thu = (float) round($tong_can_thu * 0.25);
            } else {
                $giam_online     = giam_thanh_toan_online($tong_can_thu);
                $so_tien_can_thu = $tong_can_thu - $giam_online;
            }

            $snapshot = [];
            foreach ($cac_dong as $dong) {
                $snapshot[] = [
                    'id'       => (int) $dong['item']['id'],
                    'ten'      => (string) $dong['item']['ten'],
                    'loai'     => (string) ($dong['item']['loai'] ?? ''),
                    'bo_phan'  => is_array($_SESSION['cart'][$dong['item']['cart_key']]['bo_phan'] ?? null)
                        ? array_values($_SESSION['cart'][$dong['item']['cart_key']]['bo_phan'])
                        : [],
                    'qty'      => (int) $dong['item']['qty'],
                    'kich_co'  => (string) ($dong['item']['kich_co'] ?? ''),
                    'trang_phuc_id' => (string) ($dong['item']['trang_phuc_id'] ?? ''),
                    'trang_phuc_anh' => (string) ($dong['item']['trang_phuc_anh'] ?? ''),
                    'trang_phuc_ten' => (string) ($dong['item']['trang_phuc_ten'] ?? ''),
                    'phong_chup_id' => (int) ($dong['item']['phong_chup_id'] ?? 0),
                    'phong_chup_ten' => (string) ($dong['item']['phong_chup_ten'] ?? ''),
                    'bat_dau'  => $dong['tg']['bat_dau'],
                    'ket_thuc' => $dong['tg']['ket_thuc'],
                    'gia'      => (float) $dong['item']['gia'],
                    'subtotal' => (float) $dong['item']['subtotal'],
                    'don_vi'   => (string) $dong['item']['don_vi'],
                    'so_don_vi'=> (int) ($dong['item']['so_don_vi'] ?? 1),
                ];
            }

            $_SESSION['pending_checkout'] = [
                'token'            => bin2hex(random_bytes(16)),
                'created_at'       => time(),
                'cart_items'       => $snapshot,
                'totals'           => $totals,
                'coupon_code'      => $coupon_code !== '' ? $coupon_code : '',
                'discount'         => $discount,
                'giam_combo'       => $giam_combo,
                'giam_may_anh'     => $giam_may_anh,
                'danh_sach_combo'  => $combo['danh_sach'],
                'payment'          => $ma_phuong_thuc,
                'payment_label'    => $cac_phuong_thuc[$ma_phuong_thuc],
                'note'             => $ghi_chu !== '' ? $ghi_chu : null,
                'ten_nguoi_thue'   => $ten_nguoi_thue,
                'sdt_nguoi_thue'   => $sdt_nguoi_thue,
                'cccd_nguoi_thue'  => $cccd_nguoi_thue,
                'dia_chi'          => $dia_chi,
                'ngan_hang'        => $ngan_hang_nhan,
                'so_tk'            => $so_tk_nhan,
                'chu_tk'           => $chu_tk_nhan,
                'giam_online'      => $giam_online,
                'tong_sau_ma'      => $tong_can_thu,
                'so_tien_can_thu'  => $so_tien_can_thu,
                'la_dat_coc'       => ($ma_phuong_thuc === 'tien_mat'),
            ];

            header('Location: thanh-toan.php');
            exit;

        } catch (DomainException $e) {
            $loi_form = $e->getMessage();
        } catch (Exception $e) {
            $loi_form = 'Không thể chuyển sang bước thanh toán, vui lòng thử lại.';
        }
    }
}

$tieu_de_trang = 'Thanh toán - VIBE Studio';
$css_rieng = [BASE_URL . 'assets/css/cart.css?v=' . (is_file(__DIR__ . '/../assets/css/cart.css') ? filemtime(__DIR__ . '/../assets/css/cart.css') : time())];
require_once '../includes/header.php';
?>

<style>
/* Ô nhập đúng điều kiện thì viền xanh, sai thì viền đỏ kèm dòng báo lỗi ngay dưới ô. */
.checkout-form .field input.truong-khong-hop-le,
.checkout-form .field select.truong-khong-hop-le,
.checkout-form .field textarea.truong-khong-hop-le {
    border-color: #d9534f;
    background: #fff7f7;
}
.checkout-form .field input.truong-hop-le,
.checkout-form .field select.truong-hop-le,
.checkout-form .field textarea.truong-hop-le {
    border-color: #2e7d32;
    background: #f5fbf5;
}
.loi-truong {
    display: block;
    margin-top: 6px;
    font-size: 12px;
    font-weight: 500;
    color: #c00;
    line-height: 1.35;
}
.loi-truong:empty {
    display: none;
}
</style>

<section class="page-head" id="pageHead">
    <p class="page-label">CHECKOUT</p>
    <?php if ($dat_hang_thanh_cong) : ?>
        <h1>HOÀN <i>TẤT.</i></h1>
        <ol class="steps">
            <li class="done">1. GIỎ HÀNG</li>
            <li class="done">2. THANH TOÁN</li>
            <li class="current">3. HOÀN TẤT</li>
        </ol>
    <?php else : ?>
        <h1>THANH <i>TOÁN.</i></h1>
        <ol class="steps">
            <li class="done">1. GIỎ HÀNG</li>
            <li class="current">2. THANH TOÁN</li>
            <li>3. HOÀN TẤT</li>
        </ol>
    <?php endif; ?>
</section>

<section class="shop-area" id="shopArea">
    <?php if ($dat_hang_thanh_cong) : ?>
        <div class="card success" style="text-align: center; padding: 40px 20px;">
            <h1>ĐẶT THUÊ<br><i>THÀNH CÔNG.</i></h1>
            <p>Cảm ơn <?= htmlspecialchars($ten_nguoi_thue) ?>! Thanh toán/cọc đã được xác nhận (giả lập). Đơn thuê của bạn đang chờ VIBE Studio xét duyệt. Bạn có thể theo dõi trạng thái trong mục đơn hàng của tôi.</p>
            <div class="order-code" style="margin: 15px 0; font-weight: bold; font-size: 1.2rem;">MÃ ĐƠN: <?= htmlspecialchars(ma_don_hien_thi($ma_don)) ?></div>
            <p>Phương thức thanh toán: <?= htmlspecialchars($phuong_thuc_da_chon) ?></p>

            <div style="margin-top: 25px; display: flex; gap: 15px; justify-content: center; flex-wrap: wrap;">
                <a href="index.php" class="btn-dark" style="text-decoration: none; padding: 10px 20px;">VỀ TRANG CHỦ</a>
                <a href="order-detail.php?id=<?= $ma_don ?>" class="btn-dark" style="text-decoration: none; padding: 10px 20px; background-color: #333; color: #fff;">XEM ĐƠN THUÊ</a>
            </div>
        </div>
    <?php else : ?>
        <div class="checkout-layout">
            <form class="checkout-form stack" method="POST" id="checkoutForm" novalidate>

                <?= csrf_input() ?>

                <?php if ($empty) : ?>
                    <div class="notice">
                        <span>Giỏ hàng của bạn đang trống nên chưa thể đặt thuê.</span>
                        <a href="services.php" class="btn-dark">XEM SẢN PHẨM</a>
                    </div>
                <?php endif; ?>

                <?php if (!empty($loi_form)) : ?>
                    <div class="card" style="border: 1px solid #ff4d4f; background: #fff2f2; color: #cf1322; padding: 16px; margin-bottom: 20px; border-radius: 8px;" role="alert">
                        <strong><i class="fa-solid fa-triangle-exclamation"></i> Không thể hoàn tất đặt thuê:</strong>
                        <p style="margin: 5px 0 0 0;"><?= htmlspecialchars($loi_form) ?></p>
                        <p style="margin: 10px 0 0 0; font-size: 13px;">Vui lòng <a href="cart.php" style="color: #cf1322; text-decoration: underline; font-weight: bold;">quay lại giỏ hàng</a> để điều chỉnh lại số lượng hoặc thời gian cho phù hợp.</p>
                    </div>
                <?php endif; ?>

                <fieldset id="formFields" class="stack" <?= $empty ? 'disabled' : '' ?>>

                    <div class="card">
                        <div class="card-head"><h2>Thông tin người thuê</h2></div>
                        <div class="card-body">
                            <label class="field full">Họ tên người thuê
                                <input type="text" name="ten" maxlength="100" required data-kiem-tra="ten" value="<?= htmlspecialchars($ten_nguoi_thue) ?>">
                                <small class="loi-truong" data-loi-cho="ten"></small>
                            </label>
                            <label class="field full">Số điện thoại
                                <input type="tel" name="sdt" maxlength="11" inputmode="numeric" required data-kiem-tra="sdt" value="<?= htmlspecialchars($sdt_nguoi_thue) ?>" placeholder="Ví dụ: 0901234567">
                                <small class="loi-truong" data-loi-cho="sdt"></small>
                            </label>
                            <label class="field full">Số CCCD/CMND
                                <input type="text" name="cccd" maxlength="12" inputmode="numeric" required data-kiem-tra="cccd" value="<?= htmlspecialchars($cccd_nguoi_thue) ?>" placeholder="Nhập 9 hoặc 12 chữ số">
                                <small class="loi-truong" data-loi-cho="cccd"></small>
                            </label>
                            <label class="field full">Địa chỉ
                                <input type="text" name="dia_chi" maxlength="255" required data-kiem-tra="dia_chi" value="<?= htmlspecialchars($dia_chi) ?>" placeholder="Số nhà, đường, phường/xã, tỉnh/thành">
                                <small class="loi-truong" data-loi-cho="dia_chi"></small>
                            </label>
                            <p style="color:#777; font-size:.9rem;">Đặt giúp người khác? Hãy điền thông tin của người trực tiếp đến thuê. Đơn vẫn nằm trong tài khoản <?= htmlspecialchars($khach['ND_Email']) ?>.</p>
                        </div>
                    </div>

                    <div class="card">
                        <div class="card-head"><h2>Ghi chú đơn thuê</h2></div>
                        <div class="card-body">
                            <label class="field full">Ghi chú
                                <textarea name="note" rows="3" maxlength="1000" data-kiem-tra="note" placeholder="Ví dụ: concept muốn chụp, số người tham gia…"><?= htmlspecialchars($_POST['note'] ?? '') ?></textarea>
                                <small class="loi-truong" data-loi-cho="note"></small>
                            </label>
                        </div>
                    </div>

                    <div class="card">
                        <div class="card-head"><h2>Phương thức thanh toán</h2></div>
                        <div class="card-body">

                            <label class="pay-option">
                                <input type="radio" name="payment" value="tien_mat" checked>
                                <div>
                                    <strong>Tiền mặt</strong>
                                    <span>Thanh toán trực tiếp tại studio khi đến nhận dịch vụ.</span>
                                </div>
                            </label>

                            <label class="pay-option">
                                <input type="radio" name="payment" value="qr">
                                <div>
                                    <strong>Chuyển khoản QR (giả lập)</strong>
                                    <span>Quét mã QR để thanh toán. Đây là bước mô phỏng, không trừ tiền thật.</span>
                                </div>
                            </label>

                        </div>
                    </div>

                    <div class="card">
                        <div class="card-head"><h2>Thông tin nhận hoàn tiền</h2></div>
                        <div class="card-body">
                            <p style="color:#777; font-size:.9rem;">Thông tin tài khoản để VIBE Studio hoàn tiền nếu đơn bị hủy: hủy trước 48 giờ hoàn 100%, từ 24 đến dưới 48 giờ hoàn 50%, hủy dưới 24 giờ không hoàn. Vui lòng nhập tài khoản chính chủ.</p>
                            <label class="field full">Ngân hàng
                                <select name="ngan_hang" required data-kiem-tra="ngan_hang">
                                    <option value="">-- Chọn ngân hàng --</option>
                                    <?php foreach ($ds_ngan_hang as $bin => $ten_ngan_hang) : ?>
                                        <option value="<?= htmlspecialchars((string) $bin, ENT_QUOTES, 'UTF-8') ?>" <?= $ngan_hang_nhan === (string) $bin ? 'selected' : '' ?>><?= htmlspecialchars($ten_ngan_hang, ENT_QUOTES, 'UTF-8') ?></option>
                                    <?php endforeach; ?>
                                </select>
                                <small class="loi-truong" data-loi-cho="ngan_hang"></small>
                            </label>
                            <label class="field full">Số tài khoản
                                <input type="text" name="so_tk" maxlength="30" required data-kiem-tra="so_tk" value="<?= htmlspecialchars($so_tk_nhan, ENT_QUOTES, 'UTF-8') ?>" placeholder="Ví dụ: 0123456789">
                                <small class="loi-truong" data-loi-cho="so_tk"></small>
                            </label>
                            <label class="field full">Chủ tài khoản
                                <input type="text" name="chu_tk" maxlength="100" required data-kiem-tra="chu_tk" value="<?= htmlspecialchars($chu_tk_nhan, ENT_QUOTES, 'UTF-8') ?>" placeholder="Tên in trên thẻ/tài khoản">
                                <small class="loi-truong" data-loi-cho="chu_tk"></small>
                            </label>
                        </div>
                    </div>

                </fieldset>

                <div class="submit-row">
                    <button type="submit" class="btn-dark" <?= $empty ? 'disabled' : '' ?>>ĐẶT THUÊ</button>
                </div>
            </form>

            <aside class="summary">
                <p class="panel-title">Đơn thuê của bạn</p>
                <div class="summary-items">
                    <?php if ($empty) : ?>
                        <p class="none">Chưa có sản phẩm nào.</p>
                    <?php else : ?>
                        <?php foreach ($cart_items as $item) : ?>
                            <div class="summary-row summary-item">
                                <div class="summary-item-left">
                                    <img class="summary-item-img" src="<?= htmlspecialchars(duong_dan_anh($item['anh'] ?: 'default.png')) ?>" alt="<?= htmlspecialchars($item['ten']) ?>">
                                    <div class="summary-item-info">
                                        <span class="summary-item-name"><?= htmlspecialchars($item['ten']) ?> × <?= (int) $item['qty'] ?></span>
                                        <?php if (!empty($item['kich_co'])) : ?>
                                            <small class="summary-item-size">Size: <?= htmlspecialchars($item['kich_co']) ?></small>
                                        <?php endif; ?>
                                        <?php
                                        $ten_mau_checkout = (string) ($item['trang_phuc_ten'] ?? '');
                                        $anh_mau_checkout = (string) ($item['trang_phuc_anh'] ?? '');
                                        $mau_checkout = str_replace('|', ' + ', $ten_mau_checkout !== '' ? $ten_mau_checkout : $anh_mau_checkout);
                                        ?>
                                        <?php if ($mau_checkout !== '') : ?>
                                            <small class="summary-item-size">Mẫu: <?= htmlspecialchars($mau_checkout) ?></small>
                                        <?php endif; ?>
                                        <?php if (!empty($item['phong_chup_ten'])) : ?>
                                            <small class="summary-item-size">Phòng chụp: <?= htmlspecialchars($item['phong_chup_ten']) ?></small>
                                        <?php endif; ?>
                                        <?php if ($item['loai'] === 'phong_chup' && !empty($item['bo_phan'])) : ?>
                                            <small class="summary-item-size">Món trong phòng: <?= htmlspecialchars(implode(', ', $item['bo_phan']), ENT_QUOTES, 'UTF-8') ?></small>
                                        <?php endif; ?>
                                        <small class="summary-item-time">
                                            <?= htmlspecialchars(dinh_dang_ngay_gio($item['bat_dau'])) ?>
                                            <?php if (!la_don_vi_luot((string) $item['don_vi'])) : ?>
                                                → <?= htmlspecialchars(dinh_dang_ngay_gio($item['ket_thuc'])) ?>
                                            <?php endif; ?>
                                            (<?= (int) $item['so_don_vi'] ?> <?= htmlspecialchars(nhan_don_vi((string) $item['don_vi'])) ?>)
                                        </small>
                                    </div>
                                </div>
                                <span class="summary-item-price"><?= dinh_dang_tien($item['subtotal']) ?></span>
                            </div>
                        <?php endforeach; ?>
                    <?php endif; ?>
                </div>

                <?php foreach ($combo['danh_sach'] as $c) : ?>
                    <div class="summary-row">
                        <span><?= htmlspecialchars($c['ten']) ?> (−<?= (int) $c['phan_tram'] ?>%)</span>
                        <span style="color: var(--success); font-weight: 700;">−<?= dinh_dang_tien($c['giam']) ?></span>
                    </div>
                <?php endforeach; ?>

                <?php if (!empty($giam_may_anh) && $giam_may_anh > 0) : ?>
                    <div class="summary-row">
                        <span>Giảm thuê dài hạn</span>
                        <span style="color: var(--success); font-weight: 700;">−<?= dinh_dang_tien($giam_may_anh) ?></span>
                    </div>
                <?php endif; ?>

                <?php if ($discount > 0) : ?>
                    <div class="summary-row">
                        <span>Giảm giá (<?= htmlspecialchars($coupon_code) ?>)</span>
                        <span style="color: var(--success); font-weight: 700;">−<?= dinh_dang_tien($discount) ?></span>
                    </div>
                <?php endif; ?>

                <div class="summary-row total"><span>Tổng cộng</span><span><?= dinh_dang_tien($totals['total']) ?></span></div>
                <p class="ship-note" style="color: var(--success);">Thanh toán 100% online qua chuyển khoản QR được giảm thêm <?= (int) GIAM_THANH_TOAN_ONLINE_PHAN_TRAM ?>% ở bước thanh toán.</p>
                <p class="ship-note"><a href="cart.php" style="border-bottom:1px solid #888">Chỉnh sửa giỏ hàng</a></p>
            </aside>
        </div>
    <?php endif; ?>
</section>

<script>
document.addEventListener('DOMContentLoaded', function () {
    var form = document.getElementById('checkoutForm');
    if (!form) return;

    // Cùng điều kiện với phần kiểm tra phía server trong checkout.php.
    var quyTac = {
        ten: function (v) { return v !== '' && v.length <= 100; },
        sdt: function (v) { return /^0[0-9]{9,10}$/.test(v); },
        cccd: function (v) { return /^(\d{9}|\d{12})$/.test(v); },
        dia_chi: function (v) { return v !== '' && v.length <= 255; },
        ngan_hang: function (v) { return v !== ''; },
        so_tk: function (v) { return /^[0-9A-Za-z]{4,30}$/.test(v); },
        chu_tk: function (v) { return v !== '' && v.length <= 100; },
        note: function (v) { return v.length <= 1000; }
    };

    var thongBaoLoi = {
        ten: 'Vui lòng nhập họ tên người thuê (tối đa 100 ký tự).',
        sdt: 'Số điện thoại phải bắt đầu bằng 0 và có 10 hoặc 11 chữ số.',
        cccd: 'Số CCCD/CMND phải có 9 hoặc 12 chữ số.',
        dia_chi: 'Vui lòng nhập địa chỉ (tối đa 255 ký tự).',
        ngan_hang: 'Vui lòng chọn ngân hàng nhận hoàn tiền.',
        so_tk: 'Số tài khoản phải có 4-30 ký tự chữ hoặc số.',
        chu_tk: 'Vui lòng nhập tên chủ tài khoản (tối đa 100 ký tự).',
        note: 'Ghi chú không được dài quá 1000 ký tự.'
    };

    function kiemTraMot(o) {
        var ten = o.getAttribute('data-kiem-tra');
        var giaTri = (o.value || '').trim();
        var hopLe = quyTac[ten] ? quyTac[ten](giaTri) : true;
        var oLoi = o.parentElement.querySelector('[data-loi-cho="' + ten + '"]');

        o.classList.toggle('truong-khong-hop-le', !hopLe);
        // Ô ghi chú không bắt buộc: để trống thì không tô xanh.
        o.classList.toggle('truong-hop-le', hopLe && (giaTri !== '' || ten !== 'note'));

        if (oLoi) oLoi.textContent = hopLe ? '' : (thongBaoLoi[ten] || 'Giá trị không hợp lệ.');
        return hopLe;
    }

    form.querySelectorAll('[data-kiem-tra]').forEach(function (o) {
        o.addEventListener('blur', function () { kiemTraMot(o); });
        o.addEventListener('input', function () {
            if (o.value.trim() !== '' || o.classList.contains('truong-khong-hop-le')) {
                kiemTraMot(o);
            }
        });
        o.addEventListener('change', function () { kiemTraMot(o); });
    });

    form.addEventListener('submit', function (e) {
        var hopLe = true;
        var oDauTien = null;

        form.querySelectorAll('[data-kiem-tra]').forEach(function (o) {
            if (!kiemTraMot(o)) {
                hopLe = false;
                if (!oDauTien) oDauTien = o;
            }
        });

        if (!form.querySelector('input[name="payment"]:checked')) {
            hopLe = false;
        }

        if (!hopLe) {
            e.preventDefault();
            if (oDauTien) oDauTien.focus();
        }
    });
});
</script>

<?php require_once '../includes/footer.php'; ?>