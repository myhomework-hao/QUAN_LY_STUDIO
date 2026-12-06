<?php
// Gọi app.php và auth.php nằm ở thư mục cha /config/
require_once __DIR__ . '/../config/app.php';
require_once __DIR__ . '/../config/auth.php';
 
$tieu_de_trang = $tieu_de_trang ?? 'VIBE STUDIO';
$trang_hien_tai = $trang_hien_tai ?? '';
$css_rieng = $css_rieng ?? [];
 
$da_dang_nhap = da_dang_nhap();
$so_luong_gio = 0;
if (isset($_SESSION['cart']) && is_array($_SESSION['cart'])) {
    foreach ($_SESSION['cart'] as $mon_hang) {
        if (is_array($mon_hang)) {
            $so_luong_gio += (int) ($mon_hang['qty'] ?? 0);
        }
    }
}
?>
 
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><?= htmlspecialchars($tieu_de_trang) ?></title>

    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>

    <link href="https://fonts.googleapis.com/css2?family=Bodoni+Moda:ital,wght@0,400;0,500;0,600;0,700;1,400;1,500&family=Cormorant+Garamond:ital,wght@0,400;0,500;0,600;0,700;1,500&family=Manrope:wght@400;500;600;700&family=Montserrat:wght@400;500;600;700&family=Playfair+Display:ital,wght@0,500;1,500&display=swap" rel="stylesheet">

    <?php $tep_common = __DIR__ . '/../assets/css/common.css'; ?>
    <link rel="stylesheet" href="<?= BASE_URL ?>assets/css/common.css?v=<?= is_file($tep_common) ? filemtime($tep_common) : 1 ?>">

    <?php $tep_theme = __DIR__ . '/../assets/css/vibe-theme.css'; ?>
    <link rel="stylesheet" href="<?= BASE_URL ?>assets/css/vibe-theme.css?v=<?= is_file($tep_theme) ? filemtime($tep_theme) : 1 ?>">
    <!-- Thư viện icon dùng chung -->
    <link rel="stylesheet"
          href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.7.2/css/all.min.css">

    <?php foreach ($css_rieng as $file_css): ?>
        <link rel="stylesheet" href="<?= htmlspecialchars($file_css) ?>">
    <?php endforeach; ?>

    <style>
        /* Tinh chỉnh căn chỉnh Navbar */
        .header .logo {
            display: inline-flex;
            align-items: center;
            text-decoration: none;
        }

        .header .hamburger {
            display: none;
            width: 40px;
            height: 40px;
            border: 0;
            background: transparent;
            color: #111111;
            align-items: center;
            justify-content: center;
            flex-direction: column;
            gap: 5px;
            cursor: pointer;
        }

        .header .hamburger span {
            width: 22px;
            height: 2px;
            display: block;
            background: currentColor;
            transition: transform 0.25s ease, opacity 0.25s ease;
        }

        .header .hamburger.is-open span:nth-child(1) {
            transform: translateY(7px) rotate(45deg);
        }

        .header .hamburger.is-open span:nth-child(2) {
            opacity: 0;
        }

        .header .hamburger.is-open span:nth-child(3) {
            transform: translateY(-7px) rotate(-45deg);
        }

        .header .mobile-current {
            display: none;
            align-items: center;
            min-width: 0;
            color: #111111;
            font-size: 11px;
            font-weight: 700;
            letter-spacing: 1.2px;
            white-space: nowrap;
        }

        .header .logo-mark {
            width: 210px;
            height: 58px;
            flex-shrink: 0;
            display: block;
        }

        .header .navbar {
            display: flex;
            align-items: center;
            gap: 15px;
        }

        .header .navbar a {
            font-size: 12px;
            letter-spacing: 1.5px;
            font-weight: 500;
            color: #666666;
            padding: 8px 18px;
            border-radius: 30px; /* Tạo hình bo tròn viền dạng Pill */
            text-decoration: none;
            transition: all 0.3s cubic-bezier(0.25, 0.8, 0.25, 1);
            display: inline-block;
        }
        
        /* HIỆU ỨNG 1: Trỏ chuột vào chữ sẽ nổi lên nhẹ và đậm màu hơn */
        .header .navbar a:hover {
            color: #111111;
            transform: translateY(-2px);
        }

        /* HIỆU ỨNG 2: Khi click/đang ở trang đó (Active) -> Tô tròn đen bao phủ nguyên chữ */
        .header .navbar a.active {
            background-color: #111111 !important;
            color: #ffffff !important;
            font-weight: 600;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.15); /* Đổ bóng nhẹ tạo chiều sâu */
            transform: translateY(0);
        }

        @media (max-width: 900px) {
            .header .mobile-current {
                display: none;
            }

            .header .logo {
                position: relative;
                z-index: 2;
            }

            .header .hamburger {
                display: inline-flex;
                position: relative;
                z-index: 2;
                width: 40px;
                height: 40px;
                margin-left: 6px;
                border: 1px solid #e5e5e5;
                border-radius: 10px;
                background: #ffffff;
                box-shadow: 0 3px 12px rgba(17, 17, 17, 0.05);
            }

            .header .hamburger span {
                width: 18px;
                height: 1.5px;
            }

            .header .header-right {
                position: relative;
                z-index: 2;
            }

            .header .navbar {
                position: fixed;
                left: 12px;
                right: 12px;
                top: calc(var(--header-height) + 8px);
                z-index: 999;
                max-height: calc(100vh - var(--header-height));
                overflow-y: auto;
                display: none;
                flex-direction: column;
                align-items: stretch;
                gap: 0;
                padding: 8px;
                background: #ffffff;
                border-bottom: 1px solid #e5e5e5;
                border: 1px solid #ededed;
                border-radius: 14px;
                box-shadow: 0 18px 45px rgba(17, 17, 17, 0.14);
            }

            .header .navbar.is-open {
                display: flex;
            }

            .header .navbar a {
                width: 100%;
                border-radius: 8px;
                padding: 13px 14px;
                font-size: 12px;
                border-bottom: 1px solid #f2f2f2;
            }

            .header .navbar a:last-child {
                border-bottom: 0;
            }
        }

        @media (max-width: 600px) {
            .header .logo-mark {
                width: 104px;
                height: 34px;
            }

            .header .header-right {
                gap: 4px;
            }

            .header .header-right .header-icon {
                width: 30px;
                height: 30px;
            }

            .header .header-right .header-icon svg {
                width: 19px;
                height: 19px;
            }
        }

    </style>
</head>
<body>
 
    <header class="header">
        <a href="<?= BASE_URL ?>index.php" class="logo" aria-label="VIBE Studio - Trang chủ">
            <img src="<?= BASE_URL ?>assets/images/vibe-logo.svg" class="logo-mark" alt="VIBE Studio">
        </a>
 
        <nav class="navbar" id="menu-chinh">
            <a href="<?= BASE_URL ?>index.php" class="<?= $trang_hien_tai === 'trang-chu' ? 'active' : '' ?>">TRANG CHỦ</a>
            <a href="<?= BASE_URL ?>user/services.php" class="<?= $trang_hien_tai === 'san-pham' ? 'active' : '' ?>">SẢN PHẨM</a>
            <a href="<?= BASE_URL ?>user/dich-vu.php" class="<?= $trang_hien_tai === 'dich-vu' ? 'active' : '' ?>">DỊCH VỤ</a>
            <a href="<?= BASE_URL ?>user/policy.php" class="<?= $trang_hien_tai === 'chinh-sach' ? 'active' : '' ?>">CHÍNH SÁCH</a>
        </nav>

        <button type="button" class="hamburger" aria-label="Mở menu" aria-expanded="false" aria-controls="menu-chinh">
            <span></span>
            <span></span>
            <span></span>
        </button>

        <?php
        $ten_trang_mobile = [
            'trang-chu' => 'TRANG CHỦ',
            'san-pham' => 'SẢN PHẨM',
            'dich-vu' => 'DỊCH VỤ',
            'chinh-sach' => 'CHÍNH SÁCH',
        ];
        $ten_trang_mobile_hien_tai = $ten_trang_mobile[$trang_hien_tai] ?? $tieu_de_trang;
        ?>
        <span class="mobile-current"><?= htmlspecialchars($ten_trang_mobile_hien_tai) ?></span>
 
        <div class="header-right">
            <a href="<?= BASE_URL ?>includes/search.php" class="header-icon" data-search-open aria-label="Tìm kiếm">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
                    <circle cx="11" cy="11" r="8"/>
                    <line x1="21" y1="21" x2="16.65" y2="16.65"/>
                </svg>
            </a>
 
            <?php require __DIR__ . '/taikhoanmenu.php'; ?>
 
            <!-- Trỏ đúng vào thư mục user/cart.php -->
            <a href="<?= BASE_URL ?>user/cart.php" class="header-icon cart-icon" aria-label="Giỏ hàng">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M6 7h12l1 13H5L6 7z"/>
                    <path d="M9 7V6a3 3 0 0 1 6 0v1"/>
                </svg>
                <span class="cart-badge"><?= $so_luong_gio ?></span>
            </a>
        </div>
    </header>
 
    <?php require __DIR__ . '/search_popup.php'; ?>
 
<script>
    const IS_LOGGED_IN = <?= !empty($_SESSION['user_id']) ? 'true' : 'false' ?>;

    // Điều khiển menu hamburger trên thiết bị di động.
    (function () {
        const nutMenu = document.querySelector('.header .hamburger');
        const menu = document.querySelector('.header #menu-chinh');
        if (!nutMenu || !menu) return;

        function dongMenu() {
            nutMenu.classList.remove('is-open');
            nutMenu.setAttribute('aria-expanded', 'false');
            nutMenu.setAttribute('aria-label', 'Mở menu');
            menu.classList.remove('is-open');
        }

        nutMenu.addEventListener('click', function () {
            if (window.innerWidth > 900) return;
            const dangMo = menu.classList.toggle('is-open');
            nutMenu.classList.toggle('is-open', dangMo);
            nutMenu.setAttribute('aria-expanded', dangMo ? 'true' : 'false');
            nutMenu.setAttribute('aria-label', dangMo ? 'Đóng menu' : 'Mở menu');
        });

        menu.querySelectorAll('a').forEach(function (link) {
            link.addEventListener('click', dongMenu);
        });

        document.addEventListener('keydown', function (event) {
            if (event.key === 'Escape') dongMenu();
        });

        window.addEventListener('resize', dongMenu);
    })();
</script>
