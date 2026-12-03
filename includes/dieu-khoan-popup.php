<?php
// Popup điều khoản & chính sách dùng chung cho trang đăng nhập / đăng ký.
// Nội dung lấy từ user/policy.php ở chế độ nhúng (?nhung=1) để không phải chép lại văn bản.
?>
<div class="dieu-khoan-popup" id="dieu-khoan-popup" hidden>
    <div class="dieu-khoan-hop" role="dialog" aria-modal="true" aria-labelledby="dieu-khoan-tieu-de" tabindex="-1">
        <div class="dieu-khoan-dau">
            <h2 id="dieu-khoan-tieu-de">Chính sách &amp; điều khoản</h2>
            <button type="button" class="dieu-khoan-dong" data-dong-dieu-khoan aria-label="Đóng">&times;</button>
        </div>
        <iframe id="dieu-khoan-khung" title="Nội dung chính sách và điều khoản"
                src="about:blank" data-src="<?= BASE_URL ?>user/policy.php?nhung=1"></iframe>
    </div>
</div>

<script>
(function () {
    var popup = document.getElementById('dieu-khoan-popup');
    if (!popup) { return; }

    var khung = document.getElementById('dieu-khoan-khung');
    var hop = popup.querySelector('.dieu-khoan-hop');
    var nutDong = popup.querySelector('[data-dong-dieu-khoan]');
    var daNap = false;
    var dangMo = false;
    var nutTruocDo = null;

    // Mở popup: nạp nội dung chính sách lần đầu, khóa cuộn trang nền
    function mo() {
        if (!daNap && khung) {
            khung.src = khung.dataset.src;
            daNap = true;
        }
        nutTruocDo = document.activeElement;
        popup.hidden = false;
        dangMo = true;
        document.body.classList.add('khoa-cuon');
        if (hop) { hop.focus(); }
    }

    // Đóng popup: trả lại cuộn trang và vị trí focus cũ
    function dong() {
        popup.hidden = true;
        dangMo = false;
        document.body.classList.remove('khoa-cuon');
        if (nutTruocDo && nutTruocDo.focus) { nutTruocDo.focus(); }
    }

    document.querySelectorAll('[data-mo-dieu-khoan]').forEach(function (nut) {
        nut.addEventListener('click', function (e) {
            e.preventDefault();
            mo();
        });
    });

    if (nutDong) { nutDong.addEventListener('click', dong); }

    // Bấm ra vùng tối bên ngoài khung để đóng
    popup.addEventListener('click', function (e) {
        if (e.target === popup) { dong(); }
    });

    // Phím Esc để đóng
    document.addEventListener('keydown', function (e) {
        if (e.key === 'Escape' && dangMo) { dong(); }
    });
})();
</script>
