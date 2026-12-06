document.addEventListener('DOMContentLoaded', () => {
    const form = document.getElementById('chat-form');
    const input = document.getElementById('chat-input');
    const messages = document.getElementById('chat-messages');
    const sendButton = document.getElementById('chat-send');

    if (!form || !input || !messages || !sendButton) {
        return;
    }

    const config = window.CHAT_CONFIG || {};
    const apiUrl = config.apiUrl;
    const productId = config.productId || null;

    let conversationId = null;
    let isSending = false;
    let lastId = 0;
    let boLayTin = null;
    let daKetThuc = false;
    let daMo = false;
    let trangThai = 'dang_mo';
    let tenNhanVien = '';
    const tinDaXem = new Set();

    function scrollToBottom() {
        messages.scrollTop = messages.scrollHeight;
    }

    function formatTime(date = new Date()) {
        return date.toLocaleTimeString('vi-VN', {
            hour: '2-digit',
            minute: '2-digit'
        });
    }

    // Vẽ một bong bóng chat; mọi nội dung đều dùng textContent để chống XSS.
    function addMessage(content, sender, time = formatTime(), sanPham = null, tuyChon = {}) {
        const isUser = sender === 'khach';
        const isStaff = sender === 'nhanvien';

        const wrapper = document.createElement('div');
        wrapper.className = isUser
            ? 'chat-message user-message'
            : (isStaff ? 'chat-message staff-message' : 'chat-message bot-message');
        if (tuyChon.error) {
            wrapper.classList.add('chat-message--error');
        }

        const avatar = document.createElement('div');
        avatar.className = 'message-avatar';

        const avatarIcon = document.createElement('i');
        avatarIcon.className = isUser
            ? 'fa-solid fa-user'
            : (isStaff ? 'fa-solid fa-headset' : 'fa-solid fa-robot');
        avatar.appendChild(avatarIcon);

        const contentBox = document.createElement('div');
        contentBox.className = 'message-content';

        const senderName = document.createElement('span');
        senderName.className = 'message-sender';
        if (isUser) {
            senderName.textContent = 'Bạn';
        } else if (isStaff) {
            senderName.textContent = 'Nhân viên hỗ trợ' + (tenNhanVien ? ' · ' + tenNhanVien : '');
        } else {
            senderName.textContent = 'Trợ lý AI';
        }

        const bubble = document.createElement('div');
        bubble.className = 'message-bubble';
        bubble.textContent = content;

        const timeElement = document.createElement('time');
        timeElement.textContent = time;

        contentBox.append(senderName, bubble, timeElement);

        if (!isUser && Array.isArray(sanPham) && sanPham.length > 0) {
            const list = renderSanPham(sanPham);
            if (list) {
                contentBox.insertBefore(list, timeElement);
            }
        }

        wrapper.append(avatar, contentBox);
        messages.appendChild(wrapper);
        scrollToBottom();
        return wrapper;
    }

    function formatMessageTime(gia_tri) {
        const thoiGian = new Date(String(gia_tri || '').replace(' ', 'T'));
        return Number.isNaN(thoiGian.getTime()) ? formatTime() : formatTime(thoiGian);
    }

    function formatTien(so) {
        const n = Number(so);
        if (Number.isNaN(n)) return '';
        try {
            return new Intl.NumberFormat('vi-VN').format(n) + '₫';
        } catch (e) {
            return String(Math.round(n)) + '₫';
        }
    }

    function duongDanGoc() {
        return String(config.apiUrl || '').replace(/api\/chat_api\.php.*$/, '');
    }

    function renderSanPham(sanPham) {
        if (!Array.isArray(sanPham) || sanPham.length === 0) {
            return null;
        }
        const base = duongDanGoc();
        const container = document.createElement('div');
        container.className = 'chat-product-list';

        sanPham.forEach(sp => {
            const card = document.createElement('a');
            card.className = 'chat-product-card';
            card.href = base + 'user/service-detail.php?id=' + encodeURIComponent(sp && sp.id ? sp.id : '');

            const img = document.createElement('img');
            img.className = 'chat-product-thumb';
            img.src = base + 'assets/uploads/' + (sp && sp.anh ? sp.anh : 'default.png');
            img.alt = sp && sp.ten ? sp.ten : '';
            img.loading = 'lazy';
            card.appendChild(img);

            const info = document.createElement('div');
            info.className = 'chat-product-info';

            const name = document.createElement('strong');
            name.className = 'chat-product-name';
            name.textContent = sp && sp.ten ? sp.ten : '';
            info.appendChild(name);

            const meta = document.createElement('div');
            meta.className = 'chat-product-meta';

            const code = document.createElement('span');
            code.className = 'chat-product-code';
            code.textContent = sp && sp.ma ? sp.ma : '';
            meta.appendChild(code);

            const price = document.createElement('span');
            price.className = 'chat-product-price';
            price.textContent = formatTien(sp && sp.gia) + ' / ' + (sp && sp.don_vi ? sp.don_vi : '');
            meta.appendChild(price);

            info.appendChild(meta);

            if (sp && sp.sizes) {
                const size = document.createElement('div');
                size.className = 'chat-product-size';
                size.textContent = 'Size: ' + sp.sizes;
                info.appendChild(size);
            } else if (sp && sp.so_luong !== null && sp.so_luong !== undefined) {
                const qty = document.createElement('div');
                qty.className = 'chat-product-qty';
                qty.textContent = (Number(sp.so_luong) > 0)
                    ? ('Số lượng: ' + sp.so_luong)
                    : 'Tạm hết';
                info.appendChild(qty);
            }

            if (sp && sp.dong_phu) {
                const sub = document.createElement('div');
                sub.className = 'chat-product-sub';
                sub.textContent = sp.dong_phu;
                info.appendChild(sub);
            }

            card.appendChild(info);
            container.appendChild(card);
        });

        return container;
    }

    function ghiNhan(m) {
        const id = Number(m && m.id);
        if (id > 0) {
            tinDaXem.add(id);
            if (id > lastId) lastId = id;
        }
    }

    function themTin(m) {
        const id = Number(m && m.id);
        if (id > 0 && tinDaXem.has(id)) {
            return;
        }
        ghiNhan(m);
        addMessage(m.content, m.sender || 'bot', formatMessageTime(m.created_at), m.san_pham);
    }

    // Chỉ báo "đang nhập" khi chờ phản hồi, không lưu vào CSDL.
    let nodeDangNhap = null;
    function hienDangNhap(nhan) {
        if (!nodeDangNhap) {
            nodeDangNhap = document.createElement('div');
            nodeDangNhap.className = 'chat-typing';
            const av = document.createElement('div');
            av.className = 'message-avatar';
            av.innerHTML = '<i class="fa-solid fa-robot"></i>';
            const noiDung = document.createElement('div');
            noiDung.className = 'chat-typing-text';
            nodeDangNhap.append(av, noiDung);
            messages.appendChild(nodeDangNhap);
        }
        nodeDangNhap.querySelector('.chat-typing-text').textContent = nhan || 'Trợ lý AI đang soạn tin...';
        messages.appendChild(nodeDangNhap);
        scrollToBottom();
    }

    function anDangNhap() {
        if (nodeDangNhap) {
            nodeDangNhap.remove();
            nodeDangNhap = null;
        }
    }

    // Dòng trạng thái (chờ nhân viên / đang hỗ trợ / đã kết thúc), chỉ giữ một dòng.
    function thongBaoTrangThai(noiDung) {
        let notice = messages.querySelector('.chat-handoff-notice');
        if (!noiDung) {
            if (notice) notice.remove();
            return;
        }
        if (!notice) {
            notice = document.createElement('p');
            notice.className = 'chat-handoff-notice';
            messages.appendChild(notice);
        }
        if (notice.textContent === noiDung) {
            return;
        }
        notice.textContent = noiDung;
        scrollToBottom();
    }

    function capNhatTrangThai(d) {
        if (!d || !d.status) {
            return;
        }
        trangThai = d.status;
        tenNhanVien = d.staff_name || '';

        const statusEl = document.getElementById('chat-status');
        const modeText = document.getElementById('chat-mode-text');
        const modeLabel = document.getElementById('chat-mode-label');
        const nutNhanVien = document.getElementById('chat-request-staff');
        const nutKetThuc = document.getElementById('chat-end');

        let chu = 'Trợ lý AI đang trực tuyến';
        let cheDo = 'Trợ lý AI';
        let icon = 'fa-robot';
        let thongBao = '';

        if (trangThai === 'cho_nhan_vien') {
            chu = 'Đang chờ nhân viên phản hồi...';
            cheDo = 'Chờ nhân viên';
            icon = 'fa-user-clock';
            thongBao = 'Cuộc trò chuyện đang chờ nhân viên tiếp nhận. Trợ lý AI tạm dừng trả lời.';
        } else if (trangThai === 'dang_ho_tro') {
            chu = (tenNhanVien ? 'Nhân viên ' + tenNhanVien : 'Nhân viên') + ' đang hỗ trợ bạn';
            cheDo = 'Nhân viên hỗ trợ';
            icon = 'fa-headset';
            thongBao = (tenNhanVien ? 'Nhân viên ' + tenNhanVien : 'Nhân viên') + ' đang hỗ trợ trực tiếp cuộc trò chuyện này.';
        } else if (trangThai === 'da_dong') {
            chu = 'Cuộc trò chuyện đã kết thúc';
            cheDo = 'Đã kết thúc';
            icon = 'fa-circle-check';
            thongBao = 'Cuộc trò chuyện đã kết thúc. Bạn hãy bắt đầu cuộc trò chuyện mới nếu cần hỗ trợ thêm.';
        }

        if (statusEl) statusEl.textContent = chu;
        if (modeText) modeText.textContent = cheDo;
        if (modeLabel) {
            const i = modeLabel.querySelector('i');
            if (i) i.className = 'fa-solid ' + icon;
        }

        daKetThuc = trangThai === 'da_dong';
        input.disabled = isSending || daKetThuc;
        sendButton.disabled = isSending || daKetThuc;
        input.placeholder = daKetThuc
            ? 'Cuộc trò chuyện đã kết thúc'
            : (trangThai === 'dang_ho_tro' ? 'Nhắn cho nhân viên...' : 'Nhập tin nhắn của bạn...');

        if (nutNhanVien) nutNhanVien.hidden = !conversationId || trangThai !== 'dang_mo';
        if (nutKetThuc) nutKetThuc.hidden = !conversationId || daKetThuc;

        thongBaoTrangThai(thongBao);
    }

    function danhDauLoiAi() {
        const bots = messages.querySelectorAll('.bot-message');
        if (bots.length) {
            bots[bots.length - 1].classList.add('chat-message--error');
        }
    }

    function dinhLayTin() {
        if (boLayTin) {
            clearInterval(boLayTin);
            boLayTin = null;
        }
    }

    function setSending(sending) {
        isSending = sending;
        sendButton.disabled = sending || daKetThuc;
        input.disabled = sending || daKetThuc;
        sendButton.innerHTML = sending
            ? '<i class="fa-solid fa-spinner fa-spin"></i>'
            : '<i class="fa-solid fa-paper-plane"></i>';
    }

    async function goiApi(body) {
        const response = await fetch(apiUrl, {
            method: 'POST',
            credentials: 'same-origin',
            headers: {
                'Content-Type': 'application/json',
                'Accept': 'application/json'
            },
            body: JSON.stringify({
                ...body,
                csrf: config.csrf || ''
            })
        });

        let result = {};
        try {
            result = await response.json();
        } catch (e) {
            result = { success: false, message: 'Phản hồi không hợp lệ.' };
        }
        return { response, result };
    }

    // Xử lý danh sách tin trả về: server đã lưu tin của khách nên vẽ tất cả,
    // themTin() tự bỏ qua tin trùng theo id.
    function xuLyTin(list) {
        let coMoi = false;
        (list || []).forEach(m => {
            themTin(m);
            coMoi = true;
        });
        return coMoi;
    }

    async function sendMessage(text) {
        const message = String(text || '').trim();

        if (!message || isSending || daKetThuc) {
            return;
        }

        if (!apiUrl) {
            addMessage('Chưa cấu hình địa chỉ API chat. Vui lòng kiểm tra CHAT_CONFIG.', 'bot', formatTime(), null, { error: true });
            return;
        }

        const tinLacQuan = addMessage(message, 'khach');
        input.value = '';
        setSending(true);
        hienDangNhap(trangThai === 'dang_ho_tro' ? 'Nhân viên đang soạn tin...' : 'Trợ lý AI đang soạn tin...');

        try {
            const { response, result } = await goiApi({
                action: 'send',
                message: message,
                conversation_id: conversationId,
                product_id: productId
            });

            if (response.status === 401) {
                tinLacQuan.remove();
                addMessage(
                    'Bạn cần đăng nhập trước khi gửi tin nhắn. Hãy đăng nhập rồi quay lại cuộc trò chuyện nhé.',
                    'bot'
                );
                return;
            }

            if (response.status === 409) {
                daKetThuc = true;
                dinhLayTin();
                capNhatTrangThai({ status: 'da_dong', staff_name: tenNhanVien });
            }

            if (!response.ok || !result.success) {
                throw new Error(result.message || 'Không thể gửi tin nhắn.');
            }

            if (result.conversation_id) {
                conversationId = Number(result.conversation_id);
            }

            // Gỡ bong bóng tạm để server vẽ lại tin đã lưu (kể cả tin của khách).
            tinLacQuan.remove();
            xuLyTin(result.messages);
            capNhatTrangThai(result);

            if (result.ai_error) {
                danhDauLoiAi();
            }

            if (result.handoff) {
                thongBaoTrangThai('Đã chuyển yêu cầu sang nhân viên. Trợ lý AI dừng trả lời cho đến khi nhân viên kết thúc hỗ trợ.');
            }

            batDauLayTin();
        } catch (error) {
            console.error('Lỗi chat:', error);
            tinLacQuan.remove();
            addMessage(
                error.message === 'Failed to fetch'
                    ? 'Không kết nối được máy chủ. Bạn hãy kiểm tra XAMPP và thử lại.'
                    : error.message || 'Đã xảy ra lỗi. Vui lòng thử lại.',
                'bot',
                formatTime(),
                null,
                { error: true }
            );
        } finally {
            anDangNhap();
            setSending(false);
            input.focus();
        }
    }

    async function layTinMoi() {
        if (!conversationId || isSending || document.hidden || daKetThuc) {
            return;
        }

        try {
            const { response, result } = await goiApi({
                action: 'poll',
                conversation_id: conversationId,
                after_id: lastId
            });

            if (!response.ok || !result.success) {
                return;
            }

            if (result.status === 'da_dong') {
                daKetThuc = true;
                dinhLayTin();
                capNhatTrangThai(result);
                return;
            }

            if (xuLyTin(result.messages)) {
                scrollToBottom();
            }
            capNhatTrangThai(result);
        } catch (error) {
            // Lỗi tạm thời: lần hỏi sau sẽ thử lại.
        }
    }

    function batDauLayTin() {
        if (boLayTin || !conversationId || !apiUrl) {
            return;
        }
        boLayTin = setInterval(layTinMoi, 4000);
    }

    async function moCuocTroChuyen() {
        if (daMo || !apiUrl) {
            return;
        }
        daMo = true;

        try {
            const { response, result } = await goiApi({ action: 'open' });

            if (response.status === 401) {
                addMessage('Bạn cần đăng nhập để xem lịch sử trò chuyện.', 'bot');
                return;
            }

            if (!result.success) {
                addMessage(result.message || 'Không tải được lịch sử trò chuyện. Bạn thử tải lại trang nhé.', 'bot', formatTime(), null, { error: true });
                return;
            }

            if (result.conversation_id) {
                conversationId = Number(result.conversation_id);
                xuLyTin(result.messages);
                capNhatTrangThai(result);
                batDauLayTin();
            } else {
                capNhatTrangThai({ status: 'dang_mo', staff_name: null });
            }
        } catch (error) {
            // Không chặn việc gửi tin mới nếu mở lịch sử lỗi.
        }
    }

    async function yeuCauNhanVien() {
        if (!apiUrl || isSending || daKetThuc) {
            return;
        }

        if (!confirm('Chuyển cuộc trò chuyện cho nhân viên hỗ trợ?')) {
            return;
        }

        try {
            hienDangNhap('Đang chuyển cho nhân viên...');
            const { response, result } = await goiApi({
                action: 'request_staff',
                conversation_id: conversationId,
                product_id: productId,
                after_id: lastId
            });

            if (!response.ok || !result.success) {
                throw new Error(result.message || 'Không chuyển được cho nhân viên.');
            }

            if (result.conversation_id) {
                conversationId = Number(result.conversation_id);
            }
            xuLyTin(result.messages);
            capNhatTrangThai(result);
            thongBaoTrangThai('Đã ghi nhận yêu cầu gặp nhân viên. Trợ lý AI dừng trả lời.');
            batDauLayTin();
        } catch (error) {
            addMessage(error.message || 'Không chuyển được cho nhân viên. Vui lòng thử lại.', 'bot', formatTime(), null, { error: true });
        } finally {
            anDangNhap();
        }
    }

    async function ketThucTroChuyen() {
        if (!conversationId || daKetThuc) {
            return;
        }
        if (!confirm('Kết thúc cuộc trò chuyện này? Bạn sẽ cần bắt đầu cuộc trò chuyện mới để chat tiếp.')) {
            return;
        }

        try {
            const { response, result } = await goiApi({
                action: 'close',
                conversation_id: conversationId
            });

            if (!response.ok || !result.success) {
                throw new Error(result.message || 'Không kết thúc được cuộc trò chuyện.');
            }

            daKetThuc = true;
            dinhLayTin();
            capNhatTrangThai({ status: 'da_dong', staff_name: tenNhanVien });
        } catch (error) {
            addMessage(error.message || 'Không kết thúc được cuộc trò chuyện.', 'bot', formatTime(), null, { error: true });
        }
    }

    form.addEventListener('submit', event => {
        event.preventDefault();
        sendMessage(input.value);
    });

    input.addEventListener('keydown', event => {
        if (event.key === 'Enter' && !event.shiftKey) {
            event.preventDefault();
            form.requestSubmit();
        }
    });

    document.querySelectorAll('[data-message]').forEach(button => {
        button.addEventListener('click', () => {
            sendMessage(button.dataset.message);
        });
    });

    const nutNhanVien = document.getElementById('chat-request-staff');
    if (nutNhanVien) {
        nutNhanVien.addEventListener('click', yeuCauNhanVien);
    }

    const nutKetThuc = document.getElementById('chat-end');
    if (nutKetThuc) {
        nutKetThuc.addEventListener('click', ketThucTroChuyen);
    }

    // Mở lại cuộc trò chuyện gần nhất khi vào trang.
    moCuocTroChuyen();
});
