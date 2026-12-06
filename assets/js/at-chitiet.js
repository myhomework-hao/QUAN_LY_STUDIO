/* ==================================================
   VIBE STUDIO - TRANG CHI TIẾT DỊCH VỤ & ĐẶT THUÊ
   Số lượng + kiểm tra tồn kho + kiểm tra form giỏ hàng
================================================== */

document.addEventListener('DOMContentLoaded', function () {
    // --------------------------------------------------
    // PHẦN 0: BÁO LỖI NGAY TẠI FORM ĐẶT THUÊ (không chuyển trang)
    // --------------------------------------------------
    function layHopThongBao(form) {
        let hop = form.querySelector('.loi-dat-thue-tai-cho');
        if (!hop) {
            hop = document.createElement('p');
            hop.className = 'rental-message loi-dat-thue-tai-cho';
            hop.setAttribute('role', 'alert');
            hop.hidden = true;
            const hangNut = form.querySelector('.detail-buttons');
            if (hangNut && hangNut.parentNode) {
                hangNut.parentNode.insertBefore(hop, hangNut);
            } else {
                form.appendChild(hop);
            }
        }
        return hop;
    }

    function baoLoiDat(form, noiDung) {
        if (!form) return;
        const hop = layHopThongBao(form);
        hop.textContent = noiDung || '';
        hop.hidden = !noiDung;
        hop.style.color = noiDung ? '#c00' : '';
    }

    function toMauTruong(input, trangThai) {
        if (!input) return;
        input.style.borderColor = trangThai === 'loi' ? '#d9534f'
            : trangThai === 'ok' ? '#2e7d32'
            : '#dcdcdc';
    }

    // Kiểm tra các ô bắt buộc và thứ tự thời gian trước khi gửi form.
    function kiemTraTruongFormDat(form) {
        let hopLe = true;
        let loiDau = '';
        const oSoLuong = form.querySelector('#so-luong-gui');
        const donVi = (oSoLuong?.dataset.donVi || '').trim().toLowerCase();
        const laLuot = ['lượt', 'luot'].includes(donVi);

        form.querySelectorAll('input[required], select[required], textarea[required]').forEach(function (o) {
            if (o.type === 'hidden') return;
            if (o.value.trim() === '') {
                hopLe = false;
                toMauTruong(o, 'loi');
                if (!loiDau) {
                    loiDau = o.id === 'kich_co_chon'
                        ? 'Vui lòng chọn kích cỡ trước khi đặt thuê.'
                        : 'Vui lòng nhập đầy đủ các ô bắt buộc.';
                }
            } else {
                toMauTruong(o, 'ok');
            }
        });

        const ngayNhan = form.querySelector('[name="ngay_nhan"]');
        const gioNhan = form.querySelector('[name="gio_nhan"]');
        const ngayTra = form.querySelector('[name="ngay_tra"]');
        const gioTra = form.querySelector('[name="gio_tra"]');

        if (!laLuot && ngayNhan && gioNhan && ngayTra && gioTra
            && ngayNhan.value && gioNhan.value && ngayTra.value && gioTra.value) {
            const batDau = new Date((ngayNhan.value + ' ' + gioNhan.value + ':00').replace(' ', 'T'));
            const ketThuc = new Date((ngayTra.value + ' ' + gioTra.value + ':00').replace(' ', 'T'));
            if (!Number.isNaN(batDau.getTime()) && !Number.isNaN(ketThuc.getTime()) && ketThuc <= batDau) {
                hopLe = false;
                toMauTruong(ngayTra, 'loi');
                toMauTruong(gioTra, 'loi');
                if (!loiDau) loiDau = 'Thời gian trả phải lớn hơn thời gian nhận.';
            }
        }

        const soLuong = parseInt(oSoLuong ? oSoLuong.value : '1', 10) || 0;
        if (soLuong <= 0) {
            hopLe = false;
            if (!loiDau) loiDau = 'Số lượng thuê phải lớn hơn 0.';
        }

        baoLoiDat(form, hopLe ? '' : loiDau);
        return hopLe;
    }

    // Gửi form bằng AJAX để nhận lỗi (trùng phòng, hết kho, thiếu size...) và hiện tại chỗ.
    function guiFormDatThu(form) {
        const nut = form.querySelector('button[type="submit"]');
        const nutBiKhoaTruoc = nut ? nut.disabled : false;
        if (nut) nut.disabled = true;
        baoLoiDat(form, '');

        fetch(form.getAttribute('action') || 'cart.php', {
            method: 'POST',
            body: new FormData(form),
            headers: {
                'X-Requested-With': 'XMLHttpRequest',
                'Accept': 'application/json'
            },
            credentials: 'same-origin'
        })
            .then(function (res) { return res.json(); })
            .then(function (data) {
                if (data && data.can_dang_nhap) {
                    baoLoiDat(form, data.loi || 'Vui lòng đăng nhập để có thể tiếp tục thao tác.');
                    if (nut) nut.disabled = nutBiKhoaTruoc;
                    return;
                }

                if (data && data.ok) {
                    window.location.href = data.chuyen_huong || 'cart.php';
                    return;
                }

                baoLoiDat(form, (data && (data.loi || data.thong_bao))
                    || 'Không thể thêm dịch vụ vào giỏ hàng. Vui lòng thử lại.');

                if (data && data.truong_loi === 'kich_co') {
                    toMauTruong(form.querySelector('#kich_co_chon'), 'loi');
                } else if (data && (data.truong_loi === 'thoi_gian' || data.truong_loi === 'phong_chup')) {
                    ['ngay-nhan', 'gio-nhan', 'ngay-tra', 'gio-tra'].forEach(function (id) {
                        toMauTruong(document.getElementById(id), 'loi');
                    });
                }

                if (nut) nut.disabled = nutBiKhoaTruoc;
            })
            .catch(function () {
                baoLoiDat(form, 'Không kết nối được tới hệ thống. Vui lòng kiểm tra mạng và thử lại.');
                if (nut) nut.disabled = nutBiKhoaTruoc;
            });
    }

    // --------------------------------------------------
    // PHẦN 1: SỐ LƯỢNG & KIỂM TRA TỒN KHO THEO THỜI GIAN
    // --------------------------------------------------
    const oSoLuong = document.getElementById('so-luong-gui');

    if (oSoLuong) {
        const soLuongHienThi = document.getElementById('quantity');
        const nutTru = document.getElementById('quantity-minus');
        const nutCong = document.getElementById('quantity-plus');
        const btnDatThue = document.querySelector('.rental-button');
        const nhanTrangThai = document.getElementById('nhan-trang-thai');

        const ngayNhanInput = document.getElementById('ngay-nhan');
        const gioNhanInput = document.getElementById('gio-nhan');
        const ngayTraInput = document.getElementById('ngay-tra');
        const gioTraInput = document.getElementById('gio-tra');
        const serviceId = oSoLuong.form?.querySelector('input[name="service_id"]')?.value;
        const oKichCo = document.getElementById('kich_co_chon');

        const donVi = (oSoLuong.dataset.donVi || '').trim().toLowerCase();
        const khoaDonVi = ['giờ', 'gio'].includes(donVi) ? 'gio'
            : ['ngày', 'ngay'].includes(donVi) ? 'ngay'
            : ['lượt', 'luot'].includes(donVi) ? 'luot'
            : ['bộ', 'bo'].includes(donVi) ? 'bo'
            : donVi;

        const laLuot = khoaDonVi === 'luot';
        const nhanDonVi = { gio: 'giờ', ngay: 'ngày', luot: 'lượt', bo: 'bộ' }[khoaDonVi] || donVi;

        const oGia = Math.max(0, parseInt(oSoLuong.dataset.gia, 10) || 0);
        const tongTienSo = document.getElementById('tong-tien-so');
        const tongTienChiTiet = document.getElementById('tong-tien-chi-tiet');

        const apiKho = oSoLuong.dataset.api || '../api/kiem_tra_kho.php';

        const toiDaBanDau = parseInt(oSoLuong.dataset.toiDa, 10);
        let toiDa = Number.isFinite(toiDaBanDau) ? Math.max(0, toiDaBanDau) : 1;
        let soLuong = toiDa > 0 ? 1 : 0;

        let maYeuCau = 0;
        let khungDaBao = '';

        function capNhatSoLuong() {
            if (soLuongHienThi) soLuongHienThi.textContent = soLuong;
            oSoLuong.value = soLuong;
            capNhatTongTien();
        }

        function batNut(choPhep) {
            if (!btnDatThue) return;

            btnDatThue.disabled = !choPhep;
            btnDatThue.style.opacity = choPhep ? '1' : '0.5';
            btnDatThue.style.cursor = choPhep ? 'pointer' : 'not-allowed';
        }

        function capNhatNhan(noiDung, hetHang) {
            if (!nhanTrangThai) return;

            nhanTrangThai.textContent = noiDung;
            nhanTrangThai.style.backgroundColor = hetHang ? '#ff4d4f' : '';
            nhanTrangThai.style.color = hetHang ? '#ffffff' : '';
        }

        function dinhDangThoiGian(ngay) {
            const hai = (so) => String(so).padStart(2, '0');

            return ngay.getFullYear() + '-' + hai(ngay.getMonth() + 1) + '-' + hai(ngay.getDate())
                + ' ' + hai(ngay.getHours()) + ':' + hai(ngay.getMinutes()) + ':00';
        }

        function dinhDangTien(soTien) {
            return new Intl.NumberFormat('vi-VN').format(soTien) + '₫';
        }

        function tinhSoDonVi(batDau, ketThuc) {
            if (khoaDonVi === 'luot' || khoaDonVi === 'bo') return 1;

            const giay = (ketThuc.getTime() - batDau.getTime()) / 1000;

            if (giay <= 0) return 0;
            if (khoaDonVi === 'gio') return Math.max(1, Math.ceil(giay / 3600));

            return Math.max(1, Math.round(giay / 86400));
        }

        function capNhatTongTien() {
            if (!tongTienSo) return;

            if (!ngayNhanInput || !ngayTraInput || !gioNhanInput || !gioTraInput) {
                tongTienSo.textContent = '—';
                return;
            }

            const batDau = new Date((ngayNhanInput.value + ' ' + (gioNhanInput.value || '08:00') + ':00').replace(' ', 'T'));
            const ketThuc = new Date((ngayTraInput.value + ' ' + (gioTraInput.value || '17:00') + ':00').replace(' ', 'T'));

            if (Number.isNaN(batDau.getTime()) || Number.isNaN(ketThuc.getTime())) {
                tongTienSo.textContent = '—';
                if (tongTienChiTiet) tongTienChiTiet.textContent = 'Chọn thời gian để xem giá';
                return;
            }

            const soDonVi = tinhSoDonVi(batDau, ketThuc);

            if (soDonVi === 0) {
                tongTienSo.textContent = '—';
                if (tongTienChiTiet) tongTienChiTiet.textContent = 'Thời gian trả phải sau thời gian nhận';
                return;
            }

            const daQua = ketThuc.getTime() <= Date.now();
            const batDauQua = batDau.getTime() <= Date.now();

            if (soLuong === 0) {
                tongTienSo.textContent = 'Hết hàng';
                if (tongTienChiTiet) tongTienChiTiet.textContent = 'Chọn khung giờ khác';
                return;
            }

            tongTienSo.textContent = dinhDangTien(oGia * soDonVi * soLuong);

            if (tongTienChiTiet) {
                tongTienChiTiet.textContent = soLuong + ' × ' + soDonVi + ' ' + nhanDonVi
                    + ' × ' + dinhDangTien(oGia) + '/' + nhanDonVi
                    + (batDauQua ? ' · giờ nhận đã qua, vui lòng chọn lại'
                        : daQua ? ' · khung giờ đã qua, vui lòng chọn lại' : '');
            }

            if (batDauQua || daQua) {
                batNut(false);
            }
        }

        capNhatSoLuong();

        if (toiDa === 0) {
            batNut(false);
        }

        if (nutCong) {
            nutCong.addEventListener('click', function () {
                if (soLuong < toiDa) {
                    soLuong++;
                    capNhatSoLuong();
                }
            });
        }

        if (nutTru) {
            nutTru.addEventListener('click', function () {
                if (soLuong > 1) {
                    soLuong--;
                    capNhatSoLuong();
                }
            });
        }

        if (ngayNhanInput && ngayTraInput && gioNhanInput && gioTraInput) {
            ngayNhanInput.addEventListener('change', function () {
                ngayTraInput.min = ngayNhanInput.value;

                if (ngayTraInput.value < ngayNhanInput.value) {
                    ngayTraInput.value = ngayNhanInput.value;
                }

                kiemTraVaGoiAjax(true);
            });

            gioNhanInput.addEventListener('change', function () { kiemTraVaGoiAjax(true); });
            ngayTraInput.addEventListener('change', function () { kiemTraVaGoiAjax(true); });
            gioTraInput.addEventListener('change', function () { kiemTraVaGoiAjax(true); });

            if (oKichCo) {
                oKichCo.addEventListener('change', function () { kiemTraVaGoiAjax(true); });
            }

            const oPhongChon = document.getElementById('phong_chup_chon');
            if (oPhongChon) {
                oPhongChon.addEventListener('change', function () { kiemTraVaGoiAjax(true); });
            }

            function kiemTraVaGoiAjax(baoHetHang) {
                const ngayNhan = ngayNhanInput.value;
                const gioNhan = gioNhanInput.value || '08:00';
                const ngayTra = ngayTraInput.value;
                const gioTra = gioTraInput.value || '17:00';

                if (!ngayNhan || !ngayTra || !serviceId) return;

                capNhatTongTien();

                const batDau = ngayNhan + ' ' + gioNhan + ':00';
                let ketThuc = ngayTra + ' ' + gioTra + ':00';

                const thoiDiemBatDau = new Date(batDau.replace(' ', 'T'));
                let thoiDiemKetThuc = new Date(ketThuc.replace(' ', 'T'));

                if (Number.isNaN(thoiDiemBatDau.getTime()) || Number.isNaN(thoiDiemKetThuc.getTime())) {
                    return;
                }

                if (thoiDiemBatDau.getTime() <= Date.now()) {
                    capNhatNhan('Thời gian nhận đã qua', true);
                    return;
                }

                if (laLuot && thoiDiemKetThuc <= thoiDiemBatDau) {
                    thoiDiemKetThuc = new Date(thoiDiemBatDau.getTime() + 60 * 60 * 1000);
                    ketThuc = dinhDangThoiGian(thoiDiemKetThuc);
                }

                if (!laLuot && thoiDiemKetThuc <= thoiDiemBatDau) {
                    alert('Thời gian trả phải lớn hơn thời gian nhận! Vui lòng chọn lại.');
                    batNut(false);
                    return;
                }

                kiemTraTonKhoTheoThoiGian(batDau, ketThuc, baoHetHang);
            }

            function kiemTraTonKhoTheoThoiGian(batDau, ketThuc, baoHetHang) {
                const yeuCauHienTai = ++maYeuCau;

                const thamSo = new URLSearchParams({
                    id: serviceId,
                    bat_dau: batDau,
                    ket_thuc: ketThuc
                });

                if (oKichCo && oKichCo.value) {
                    thamSo.set('kich_co', oKichCo.value);
                }
                const oPhong = oSoLuong.form?.querySelector('[name="phong_chup_id"]');
                if (oPhong && oPhong.value) {
                    thamSo.set('phong_chup_id', oPhong.value);
                }

                fetch(apiKho + '?' + thamSo.toString())
                    .then(function (res) {
                        if (!res.ok) throw new Error('HTTP ' + res.status);
                        return res.json();
                    })
                    .then(function (data) {
                        if (yeuCauHienTai !== maYeuCau) return;

                        if (data.loi) {
                            batNut(false);
                            capNhatNhan(data.loi, true);
                            baoLoiDat(oSoLuong.form, data.loi);
                            ['#ngay-nhan', '#gio-nhan', '#ngay-tra', '#gio-tra'].forEach(function (chon) {
                                toMauTruong(oSoLuong.form.querySelector(chon), 'loi');
                            });
                            return;
                        }

                        if (data.con_lai === undefined) return;

                        toiDa = Math.max(0, parseInt(data.con_lai, 10) || 0);
                        oSoLuong.dataset.toiDa = toiDa;

                        if (toiDa === 0) {
                            if (baoHetHang && khungDaBao !== batDau + ketThuc) {
                                khungDaBao = batDau + ketThuc;
                                alert('Khung giờ này đã hết sạch số lượng sản phẩm. Vui lòng chọn thời gian khác!');
                            }

                            soLuong = 0;
                            batNut(false);
                            capNhatNhan('Hết hàng trong khung giờ này', true);
                        } else {
                            khungDaBao = '';
                            batNut(true);
                            capNhatNhan('Còn ' + toiDa + ' sản phẩm trong khung giờ này', false);
                            baoLoiDat(oSoLuong.form, '');

                            if (soLuong > toiDa) soLuong = toiDa;
                            if (soLuong < 1) soLuong = 1;
                        }

                        capNhatSoLuong();
                    })
                    .catch(function (loi) {
                        console.error('Lỗi kiểm tra kho:', loi);
                    });
            }

            kiemTraVaGoiAjax(false);
        }
    }

    // --------------------------------------------------
    // PHẦN 2: KIỂM TRA FORM ĐẶT THUÊ RỒI GỬI (AJAX)
    // --------------------------------------------------
    const bookingForms = document.querySelectorAll('form[action="cart.php"]');
    bookingForms.forEach(function (form) {
        // Tự kiểm tra để hiện viền đỏ ngay trong form thay vì bong bóng mặc định của trình duyệt.
        form.noValidate = true;

        // Tô đỏ/viền xanh ngay khi khách chọn ngày giờ hoặc size.
        form.querySelectorAll('input[type="date"], input[type="time"], select').forEach(function (o) {
            o.addEventListener('change', function () {
                toMauTruong(o, o.value.trim() === '' ? 'loi' : 'ok');
            });
        });

        form.addEventListener('submit', function (e) {
            const serviceIdInput = form.querySelector('input[name="service_id"]');
            const soLuongInput = form.querySelector('input[name="so_luong"]');

            const id = parseInt(serviceIdInput ? serviceIdInput.value : '0', 10) || 0;
            const qty = parseInt(soLuongInput ? soLuongInput.value : '1', 10) || 0;

            if (id <= 0) {
                e.preventDefault();
                baoLoiDat(form, 'Không xác định được dịch vụ.');
                return;
            }

            if (qty <= 0) {
                e.preventDefault();
                baoLoiDat(form, 'Số lượng thuê phải lớn hơn 0.');
                return;
            }

            // Không gửi nếu còn ô bắt buộc trống hoặc thời gian trả không hợp lệ.
            if (!kiemTraTruongFormDat(form)) {
                e.preventDefault();
                return;
            }

            e.preventDefault();
            guiFormDatThu(form);
        });
    });

    // --------------------------------------------------
    // PHẦN 3: CHỌN MÓN TRONG PHÒNG (mặc định chọn tất cả)
    // --------------------------------------------------
    // Món trong phòng nằm ngoài form nhưng gắn với form qua thuộc tính form="formDatThue",
    // nên phải đọc qua form.elements thay vì form.querySelectorAll.
    const formDatThue = document.getElementById('formDatThue');
    const oChonTatCaBoPhan = document.getElementById('chon-tat-ca-bo-phan');

    if (formDatThue && oChonTatCaBoPhan) {
        const dsMonTrongPhong = Array.from(formDatThue.elements).filter(function (o) {
            return o.name === 'bo_phan[]' && !o.disabled;
        });

        if (dsMonTrongPhong.length) {
            // Đồng bộ ô "chọn tất cả" theo các món đang được chọn.
            function capNhatChonTatCa() {
                const soDaChon = dsMonTrongPhong.filter(function (o) { return o.checked; }).length;
                oChonTatCaBoPhan.checked = soDaChon === dsMonTrongPhong.length;
                oChonTatCaBoPhan.indeterminate = soDaChon > 0 && soDaChon < dsMonTrongPhong.length;
            }

            // Bấm "chọn tất cả" thì chọn/bỏ chọn toàn bộ món còn hoạt động.
            oChonTatCaBoPhan.addEventListener('change', function () {
                dsMonTrongPhong.forEach(function (o) {
                    o.checked = oChonTatCaBoPhan.checked;
                });
                capNhatChonTatCa();
            });

            dsMonTrongPhong.forEach(function (o) {
                o.addEventListener('change', capNhatChonTatCa);
            });

            capNhatChonTatCa();
        }
    }
});
