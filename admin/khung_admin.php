<?php
require_once __DIR__ . '/../config/app.php';
require_once __DIR__ . '/../config/auth.php';
require_once __DIR__ . '/../config/db.php';
require_once __DIR__ . '/../includes/donhang.php';
require_once __DIR__ . '/../includes/don_vi.php';
require_once __DIR__ . '/../includes/security.php';

date_default_timezone_set('Asia/Ho_Chi_Minh');
yeu_cau_vai_tro('admin');

const SO_DONG_MOI_TRANG = 10;

function h($chuoi): string
{
    return htmlspecialchars((string) $chuoi, ENT_QUOTES, 'UTF-8');
}

function gia_tri(PDO $conn, string $sql, array $tham_so = [])
{
    $stmt = $conn->prepare($sql);
    $stmt->execute($tham_so);
    return $stmt->fetchColumn();
}

function lay_nhieu(PDO $conn, string $sql, array $tham_so = []): array
{
    $stmt = $conn->prepare($sql);
    $stmt->execute($tham_so);
    return $stmt->fetchAll(PDO::FETCH_ASSOC);
}

function lay_mot(PDO $conn, string $sql, array $tham_so = [])
{
    $stmt = $conn->prepare($sql);
    $stmt->execute($tham_so);
    return $stmt->fetch(PDO::FETCH_ASSOC);
}

function dat_thong_bao(string $noi_dung, string $loai = 'success'): void
{
    $_SESSION['admin_thong_bao'] = [$loai, $noi_dung];
}

function chuyen_huong(string $duong_dan): void
{
    header('Location: ' . $duong_dan);
    exit;
}

function ve_trang_truoc(string $trang_goc): string
{
    parse_str((string) ($_POST['ve'] ?? ''), $truy_van);
    $chuoi = http_build_query($truy_van);
    return $trang_goc . ($chuoi !== '' ? '?' . $chuoi : '');
}

function ten_don_vi_gia(string $don_vi): string
{
    return nhan_don_vi($don_vi);
}

function gia_hien_thi($gia, string $don_vi): string
{
    return dinh_dang_tien($gia) . ' / ' . ten_don_vi_gia($don_vi);
}

function lop_badge_don(string $trang_thai): string
{
    return [
        'cho' => 'badge-cho',
        'duyet' => 'badge-xac-nhan',
        'xong' => 'badge-hoan-thanh',
        'huy' => 'badge-huy',
    ][lop_trang_thai($trang_thai)];
}

function doanh_thu_khoang(PDO $conn, string $tu, string $den): float
{
    return (float) gia_tri(
        $conn,
        "SELECT COALESCE(SUM(DDL_TongTien), 0) FROM dondatlich
         WHERE DDL_TrangThai = ?
           AND COALESCE(DDL_ThoiDiemHoanThanh, DDL_NgayTao) >= ?
           AND COALESCE(DDL_ThoiDiemHoanThanh, DDL_NgayTao) < ?",
        [TRANG_THAI_HOAN_THANH, $tu, $den]
    );
}

function lien_ket_trang(int $trang): string
{
    $truy_van = $_GET;
    $truy_van['trang'] = $trang;
    return '?' . http_build_query($truy_van);
}

function hien_phan_trang(int $tong_trang, int $trang): void
{
    if ($tong_trang <= 1) {
        return;
    }
    echo '<nav class="pager" aria-label="Phân trang">';
    if ($trang > 1) {
        echo '<a href="' . h(lien_ket_trang($trang - 1)) . '">← Trước</a>';
    }
    for ($i = 1; $i <= $tong_trang; $i++) {
        if ($i === 1 || $i === $tong_trang || abs($i - $trang) <= 2) {
            echo '<a href="' . h(lien_ket_trang($i)) . '"' . ($i === $trang ? ' class="active" aria-current="page"' : '') . '>' . $i . '</a>';
        } elseif (abs($i - $trang) === 3) {
            echo '<span>…</span>';
        }
    }
    if ($trang < $tong_trang) {
        echo '<a href="' . h(lien_ket_trang($trang + 1)) . '">Sau →</a>';
    }
    echo '</nav>';
}

function trang_hien_tai(int $tong, int &$tong_trang): int
{
    $tong_trang = max(1, (int) ceil($tong / SO_DONG_MOI_TRANG));
    return min(max(1, (int) ($_GET['trang'] ?? 1)), $tong_trang);
}

function ngay_viet_nam(): string
{
    $thu = ['Chủ Nhật', 'Thứ Hai', 'Thứ Ba', 'Thứ Tư', 'Thứ Năm', 'Thứ Sáu', 'Thứ Bảy'];
    return $thu[(int) date('w')] . ', ' . date('d/m/Y');
}

function admin_dau(string $tieu_de, string $muc_chon): void
{
    $menu = [
        'tong-quan' => ['Tổng quan', 'dashboard.php'],
        'don-hang' => ['Đơn hàng', 'don-hang.php'],
        'nguoi-dung' => ['Người dùng', 'nguoi-dung.php'],
        'nhan-vien' => ['Nhân viên', 'nhan-vien.php'],
        'dich-vu' => ['Dịch vụ', 'dich-vu.php'],
        'thong-ke' => ['Thống kê', 'thong-ke.php'],
        'ma-giam-gia' => ['Mã giảm giá', 'ma-giam-gia.php'],
    ];
    $thong_bao = $_SESSION['admin_thong_bao'] ?? null;
    unset($_SESSION['admin_thong_bao']);
    ?>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title><?= h($tieu_de) ?> | VIBE Studio</title>
    <!-- Trỏ ra thư mục assets chung ở root; version theo mtime để sửa CSS là trình duyệt nạp bản mới -->
    <link rel="stylesheet" href="<?= BASE_URL ?>assets/css/dashboard.css?v=<?= is_file(__DIR__ . '/../assets/css/dashboard.css') ? filemtime(__DIR__ . '/../assets/css/dashboard.css') : 1 ?>">
</head>
<body>

<div class="admin">

    <aside class="admin-sidebar">
        <!-- Đã bỏ thư mục rác TP/, trỏ thẳng vào admin/dashboard.php -->
        <a href="<?= BASE_URL ?>admin/dashboard.php" class="admin-logo">VIBE <i>Admin</i></a>

        <nav class="admin-menu" aria-label="Menu quản trị">
            <?php foreach ($menu as $ma => [$ten, $lien_ket]) : ?>
                <a href="<?= h($lien_ket) ?>" class="<?= $ma === $muc_chon ? 'active' : '' ?>"><?= h($ten) ?></a>
            <?php endforeach; ?>
        </nav>

        <!-- Trỏ về trang chủ ở root -->
        <a href="<?= BASE_URL ?>index.php" class="admin-back">← Về trang chủ</a>
    </aside>

    <div class="admin-main">

        <header class="admin-topbar">
            <div>
                <h1><?= h($tieu_de) ?></h1>
                <p><?= h(ngay_viet_nam()) ?></p>
            </div>
            <div class="admin-user">
                <span><?= h(ten_nguoi_dung_hien_tai()) ?></span>
                <form method="POST" action="<?= BASE_URL ?>user/logout.php" class="dang-xuat-form">
                    <?= csrf_input() ?>
                    <button type="submit" class="btn-line">Đăng xuất</button>
                </form>
            </div>
        </header>

        <?php if ($thong_bao) : ?>
            <p class="flash flash-<?= h($thong_bao[0]) ?>" role="alert"><?= h($thong_bao[1]) ?></p>
        <?php endif; ?>
<?php
}

function admin_cuoi(): void
{
    ?>
    </div>
</div>

</body>
</html>
<?php
}