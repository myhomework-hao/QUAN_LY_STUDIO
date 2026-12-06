
<?php
require_once '../config/app.php';
require_once '../config/db.php';
require_once '../config/auth.php';
require_once '../includes/security.php';

// Trang chat cần phiên đăng nhập: guest được dẫn tới trang đăng nhập trước.
yeu_cau_dang_nhap();

$product_id = filter_input(INPUT_GET, 'product_id', FILTER_VALIDATE_INT);
$product_id = $product_id && $product_id > 0 ? $product_id : null;

$tieu_de_trang = 'Chat hỗ trợ - VIBE STUDIO';
$trang_hien_tai = 'chat';

require_once '../includes/header.php';
?>

<link rel="stylesheet" href="<?= BASE_URL ?>assets/css/chat.css?v=<?= is_file(__DIR__ . '/../assets/css/chat.css') ? filemtime(__DIR__ . '/../assets/css/chat.css') : 1 ?>">

<main class="chat-page">
    <section class="chat-container">
        <aside class="chat-sidebar">
            <div class="chat-brand">
                <div class="chat-brand-icon">
                    <i class="fa-regular fa-comments"></i>
                </div>
                <div>
                    <h2>VIBE STUDIO</h2>
                    <p>Hỗ trợ khách hàng</p>
                </div>
            </div>

            <div class="chat-welcome">
                <span class="chat-online-dot"></span>
                <div>
                    <strong>Trợ lý AI</strong>
                    <p>Luôn sẵn sàng hỗ trợ bạn</p>
                </div>
            </div>

            <div class="chat-help">
                <h3>Bạn cần hỗ trợ?</h3>

                <button type="button" class="chat-suggestion"
                    data-message="Tôi muốn hỏi giá thuê sản phẩm.">
                    <i class="fa-solid fa-tag"></i>
                    Giá thuê sản phẩm
                </button>

                <button type="button" class="chat-suggestion"
                    data-message="Tôi có ngân sách khoảng 500 nghìn, tư vấn giúp tôi.">
                    <i class="fa-solid fa-wallet"></i>
                    Tư vấn theo ngân sách
                </button>

                <button type="button" class="chat-suggestion"
                    data-message="Tôi muốn biết cách đặt thuê.">
                    <i class="fa-regular fa-calendar-check"></i>
                    Cách đặt thuê
                </button>

                <button type="button" class="chat-suggestion"
                    data-message="Tôi muốn gặp nhân viên hỗ trợ.">
                    <i class="fa-solid fa-headset"></i>
                    Gặp nhân viên
                </button>
            </div>

            <div class="chat-sidebar-note">
                <i class="fa-solid fa-shield-halved"></i>
                <span>Thông tin trao đổi được lưu trong cuộc hội thoại.</span>
            </div>
        </aside>

        <section class="chat-main">
            <header class="chat-header">
                <div class="chat-header-info">
                    <div class="chat-avatar">
                        <i class="fa-solid fa-headset"></i>
                    </div>
                    <div>
                        <h1>Trò chuyện với VIBE</h1>
                        <p>
                            <span class="chat-online-dot"></span>
                            <span id="chat-status">Trợ lý AI đang trực tuyến</span>
                        </p>
                    </div>
                </div>

                <span class="chat-mode-label" id="chat-mode-label">
                    <i class="fa-solid fa-robot"></i>
                    <span id="chat-mode-text">Trợ lý AI</span>
                </span>
            </header>

            <div class="chat-product-context" id="chat-product-context"
                data-product-id="<?= $product_id ?? '' ?>"
                <?= $product_id ? '' : 'hidden' ?>>
                <i class="fa-solid fa-camera"></i>
                <span>Đang trao đổi về sản phẩm bạn đã chọn</span>
            </div>

            <div class="chat-messages" id="chat-messages"
                aria-live="polite">
                <div class="chat-message bot-message">
                    <div class="message-avatar">
                        <i class="fa-solid fa-robot"></i>
                    </div>
                    <div class="message-content">
                        <span class="message-sender">Trợ lý AI</span>
                        <div class="message-bubble">
                            Xin chào! Chào mừng bạn đến với VIBE STUDIO.
                            Bạn muốn tìm hiểu về sản phẩm, giá thuê hay
                            cần nhân viên hỗ trợ?
                        </div>
                        <time>Vừa xong</time>
                    </div>
                </div>
            </div>

            <div class="chat-quick-actions">
                <button type="button" data-message="Tôi muốn hỏi giá thuê.">
                    Hỏi giá thuê
                </button>
                <button type="button" id="chat-request-staff">
                    Gặp nhân viên
                </button>
                <button type="button" id="chat-end">
                    Kết thúc
                </button>
            </div>

            <form class="chat-input-area" id="chat-form">
                <label class="sr-only" for="chat-input">
                    Nội dung tin nhắn
                </label>

                <textarea id="chat-input" name="message"
                    placeholder="Nhập tin nhắn của bạn..."
                    rows="1" maxlength="2000" required></textarea>

                <button type="submit" id="chat-send"
                    aria-label="Gửi tin nhắn">
                    <i class="fa-solid fa-paper-plane"></i>
                </button>
            </form>

            <p class="chat-footer-note">
                VIBE STUDIO · Đồng hành cùng buổi chụp của bạn
            </p>
        </section>
    </section>
</main>

<script>
    window.CHAT_CONFIG = {
        productId: <?= $product_id ? (int) $product_id : 'null' ?>,
        apiUrl: <?= json_encode(BASE_URL . 'api/chat_api.php') ?>,
        csrf: <?= json_encode(csrf_token()) ?>
    };
</script>
<script src="<?= BASE_URL ?>assets/js/chat.js?v=<?= is_file(__DIR__ . '/../assets/js/chat.js') ? filemtime(__DIR__ . '/../assets/js/chat.js') : 1 ?>" defer></script>

<?php require_once '../includes/footer.php'; ?>
