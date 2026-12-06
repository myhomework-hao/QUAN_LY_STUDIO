-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Máy chủ: 127.0.0.1
-- Thời gian đã tạo: Th12 06, 2026 lúc 09:27 AM
-- Phiên bản máy phục vụ: 10.4.32-MariaDB
-- Phiên bản PHP: 8.0.30

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Cơ sở dữ liệu: `studio`
--

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `baocao_huhong`
--

CREATE TABLE `baocao_huhong` (
  `BCHH_Ma` int(11) NOT NULL,
  `DV_Ma` int(11) NOT NULL,
  `NV_Ma` int(11) NOT NULL,
  `BCHH_BoPhan` varchar(120) DEFAULT NULL,
  `BCHH_MoTa` text NOT NULL,
  `BCHH_TrangThai` varchar(30) NOT NULL DEFAULT 'Chờ xử lý',
  `BCHH_NgayBao` datetime NOT NULL DEFAULT current_timestamp(),
  `BCHH_NgayCapNhat` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `baocao_huhong`
--

INSERT INTO `baocao_huhong` (`BCHH_Ma`, `DV_Ma`, `NV_Ma`, `BCHH_BoPhan`, `BCHH_MoTa`, `BCHH_TrangThai`, `BCHH_NgayBao`, `BCHH_NgayCapNhat`) VALUES
(1, 15, 1, 'Đèn softbox bên phải', 'hỏng', 'Đã xử lý', '2026-11-23 09:33:48', '2026-11-23 15:33:08'),
(2, 31, 1, NULL, 'hư', 'Đang bảo trì', '2026-11-23 14:17:18', '2026-11-23 15:33:18');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `cau_hinh`
--

CREATE TABLE `cau_hinh` (
  `CH_Khoa` varchar(50) NOT NULL,
  `CH_GiaTri` varchar(255) NOT NULL,
  `CH_MoTa` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_vietnamese_ci;

--
-- Đang đổ dữ liệu cho bảng `cau_hinh`
--

INSERT INTO `cau_hinh` (`CH_Khoa`, `CH_GiaTri`, `CH_MoTa`) VALUES
('buoc_thoi_gian_phut', '60', 'Bước chọn giờ (phút). VD 30 hoặc 60'),
('cho_phep_chon_ngoai_gio', '0', '1 = cho phép chọn ngoài giờ mở/đóng cửa'),
('gio_dong_cua', '20:00', 'Giờ đóng cửa studio (HH:MM)'),
('gio_mo_cua', '08:00', 'Giờ mở cửa studio (HH:MM)');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `chat_hoi_thoai`
--

CREATE TABLE `chat_hoi_thoai` (
  `CHT_Ma` int(11) NOT NULL,
  `ND_Ma` int(11) NOT NULL,
  `NV_Ma` int(11) DEFAULT NULL,
  `CHT_TieuDe` varchar(150) DEFAULT NULL,
  `CHT_CheDo` varchar(20) NOT NULL DEFAULT 'bot',
  `CHT_TrangThai` varchar(30) NOT NULL DEFAULT 'dang_mo',
  `CHT_NgayTao` datetime NOT NULL DEFAULT current_timestamp(),
  `CHT_NgayCapNhat` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `CHT_NgayDong` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Đang đổ dữ liệu cho bảng `chat_hoi_thoai`
--

INSERT INTO `chat_hoi_thoai` (`CHT_Ma`, `ND_Ma`, `NV_Ma`, `CHT_TieuDe`, `CHT_CheDo`, `CHT_TrangThai`, `CHT_NgayTao`, `CHT_NgayCapNhat`, `CHT_NgayDong`) VALUES
(1, 4, 1, 'Hỗ trợ khách hàng VIBE STUDIO', 'nhanvien', 'dang_ho_tro', '2026-11-01 14:45:34', '2026-11-07 15:25:37', NULL),
(2, 4, 1, 'Tư vấn: Fujifilm X-S20', 'nhanvien', 'da_dong', '2026-11-01 15:26:15', '2026-11-07 15:25:50', '2026-11-07 15:25:50'),
(3, 6, NULL, 'Tư vấn: Bộ Đồ Retro', 'bot', 'dang_mo', '2026-11-02 07:19:35', '2026-11-02 07:19:35', NULL),
(4, 6, 1, 'Tư vấn: Bộ Đồ Retro', 'nhanvien', 'dang_ho_tro', '2026-11-02 07:19:53', '2026-11-02 19:01:14', NULL),
(5, 4, NULL, 'Hỗ trợ khách hàng VIBE STUDIO', 'nhanvien', 'da_dong', '2026-11-09 13:08:22', '2026-11-23 13:03:37', '2026-11-23 13:03:37'),
(8, 4, NULL, 'Hỗ trợ khách hàng VIBE STUDIO', 'bot', 'dang_mo', '2026-11-23 13:03:45', '2026-12-05 13:32:47', NULL),
(9, 10, NULL, 'Hỗ trợ khách hàng VIBE STUDIO', 'nhanvien', 'da_dong', '2026-12-06 13:55:51', '2026-12-06 13:56:22', '2026-12-06 13:56:22'),
(10, 10, NULL, 'Hỗ trợ khách hàng VIBE STUDIO', 'bot', 'da_dong', '2026-12-06 13:56:24', '2026-12-06 13:56:28', '2026-12-06 13:56:28'),
(11, 10, NULL, 'Hỗ trợ khách hàng VIBE STUDIO', 'bot', 'da_dong', '2026-12-06 14:04:47', '2026-12-06 14:08:00', '2026-12-06 14:08:00'),
(12, 10, NULL, 'Hỗ trợ khách hàng VIBE STUDIO', 'nhanvien', 'da_dong', '2026-12-06 14:08:02', '2026-12-06 14:08:44', '2026-12-06 14:08:44'),
(13, 10, NULL, 'Hỗ trợ khách hàng VIBE STUDIO', 'nhanvien', 'da_dong', '2026-12-06 14:08:45', '2026-12-06 14:09:10', '2026-12-06 14:09:10'),
(14, 10, NULL, 'Hỗ trợ khách hàng VIBE STUDIO', 'nhanvien', 'da_dong', '2026-12-06 14:09:14', '2026-12-06 14:09:39', '2026-12-06 14:09:39'),
(15, 10, NULL, 'Hỗ trợ khách hàng VIBE STUDIO', 'nhanvien', 'da_dong', '2026-12-06 14:09:42', '2026-12-06 14:10:20', '2026-12-06 14:10:20'),
(16, 10, NULL, 'Hỗ trợ khách hàng VIBE STUDIO', 'nhanvien', 'da_dong', '2026-12-06 14:10:39', '2026-12-06 14:13:20', '2026-12-06 14:13:20'),
(17, 10, NULL, 'Hỗ trợ khách hàng VIBE STUDIO', 'nhanvien', 'da_dong', '2026-12-06 14:13:22', '2026-12-06 14:14:11', '2026-12-06 14:14:11'),
(18, 10, NULL, 'Hỗ trợ khách hàng VIBE STUDIO', 'nhanvien', 'da_dong', '2026-12-06 14:14:13', '2026-12-06 14:18:13', '2026-12-06 14:18:13'),
(19, 10, NULL, 'Hỗ trợ khách hàng VIBE STUDIO', 'nhanvien', 'da_dong', '2026-12-06 14:18:16', '2026-12-06 14:18:35', '2026-12-06 14:18:35'),
(20, 10, NULL, 'Hỗ trợ khách hàng VIBE STUDIO', 'bot', 'dang_mo', '2026-12-06 14:18:37', '2026-12-06 14:20:13', NULL);

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `chat_tin_nhan`
--

CREATE TABLE `chat_tin_nhan` (
  `CTN_Ma` bigint(20) NOT NULL,
  `CHT_Ma` int(11) NOT NULL,
  `CTN_NguoiGui` varchar(20) NOT NULL,
  `ND_Ma` int(11) DEFAULT NULL,
  `NV_Ma` int(11) DEFAULT NULL,
  `CTN_NoiDung` text NOT NULL,
  `CTN_ThoiDiem` datetime NOT NULL DEFAULT current_timestamp(),
  `CTN_DaDoc` tinyint(1) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Đang đổ dữ liệu cho bảng `chat_tin_nhan`
--

INSERT INTO `chat_tin_nhan` (`CTN_Ma`, `CHT_Ma`, `CTN_NguoiGui`, `ND_Ma`, `NV_Ma`, `CTN_NoiDung`, `CTN_ThoiDiem`, `CTN_DaDoc`) VALUES
(1, 1, 'khach', 4, NULL, 'hi', '2026-11-01 14:45:34', 1),
(2, 1, 'bot', NULL, NULL, 'Xin chào bạn! VIBE STUDIO có thể hỗ trợ thông tin sản phẩm, giá thuê và cách đặt lịch. Bạn muốn tìm hiểu điều gì?', '2026-11-01 14:45:34', 1),
(3, 1, 'khach', 4, NULL, 'Tôi muốn hỏi giá thuê dịch vụ.', '2026-11-01 14:45:38', 1),
(4, 1, 'bot', NULL, NULL, 'Bạn có thể xem giá thuê và đơn vị tính ngay trên thẻ sản phẩm hoặc trang chi tiết sản phẩm. Nếu bạn cần tư vấn giá cho thời gian thuê cụ thể, hãy nhắn “Gặp nhân viên”.', '2026-11-01 14:45:38', 1),
(5, 1, 'khach', 4, NULL, 'Tôi muốn đặt lịch chụp ảnh.', '2026-11-01 14:45:44', 1),
(6, 1, 'bot', NULL, NULL, 'Bạn hãy chọn sản phẩm, nhấn “Thuê ngay”, nhập thông tin và thời gian thuê, sau đó kiểm tra lại đơn trước khi xác nhận. Nếu cần trợ giúp, hãy nhắn “Gặp nhân viên”.', '2026-11-01 14:45:44', 1),
(7, 1, 'khach', 4, NULL, 'Tôi cần nhân viên hỗ trợ.', '2026-11-01 14:45:46', 1),
(8, 1, 'bot', NULL, NULL, 'Mình đã ghi nhận yêu cầu hỗ trợ trực tiếp. Tin nhắn của bạn sẽ được lưu để nhân viên tiếp nhận. Hiện hệ thống cần có nhân viên trực và giao diện quản lý chat để nhân viên phản hồi.', '2026-11-01 14:45:46', 1),
(9, 1, 'khach', 4, NULL, 'hi', '2026-11-01 14:55:23', 1),
(10, 1, 'khach', 4, NULL, 'Tôi muốn hỏi giá thuê dịch vụ.', '2026-11-01 14:55:31', 1),
(11, 1, 'khach', 4, NULL, 'Tôi muốn đặt lịch chụp ảnh.', '2026-11-01 14:55:33', 1),
(12, 1, 'khach', 4, NULL, 'Tôi cần nhân viên hỗ trợ.', '2026-11-01 14:55:34', 1),
(13, 1, 'khach', 4, NULL, 'Tôi cần nhân viên hỗ trợ.', '2026-11-01 14:55:36', 1),
(14, 1, 'khach', 4, NULL, 'Tôi muốn hỏi giá thuê dịch vụ.', '2026-11-01 15:22:44', 1),
(15, 1, 'khach', 4, NULL, 'Tôi muốn đặt lịch chụp ảnh.', '2026-11-01 15:22:48', 1),
(16, 1, 'khach', 4, NULL, 'Tôi cần nhân viên hỗ trợ.', '2026-11-01 15:22:52', 1),
(17, 1, 'bot', NULL, NULL, 'Nhân viên Nhân viên mẫu đã tham gia hỗ trợ bạn.', '2026-11-01 15:24:49', 1),
(18, 1, 'nhanvien', NULL, 1, 'xin chào t có thể giúp gì cho bạn', '2026-11-01 15:25:03', 1),
(19, 2, 'khach', 4, NULL, 'Tôi muốn hỏi giá thuê sản phẩm.', '2026-11-01 15:26:15', 1),
(20, 2, 'bot', NULL, NULL, 'Bạn có thể xem giá thuê và đơn vị tính ngay trên thẻ sản phẩm hoặc trang chi tiết sản phẩm. Nếu bạn cần tư vấn giá cho thời gian thuê cụ thể, hãy nhắn “Gặp nhân viên”.', '2026-11-01 15:26:15', 1),
(21, 2, 'khach', 4, NULL, 'Tôi muốn hỏi giá thuê.', '2026-11-01 15:26:18', 1),
(22, 2, 'bot', NULL, NULL, 'Bạn có thể xem giá thuê và đơn vị tính ngay trên thẻ sản phẩm hoặc trang chi tiết sản phẩm. Nếu bạn cần tư vấn giá cho thời gian thuê cụ thể, hãy nhắn “Gặp nhân viên”.', '2026-11-01 15:26:18', 1),
(23, 2, 'khach', 4, NULL, 'Tôi cần nhân viên hỗ trợ.', '2026-11-01 15:26:19', 1),
(24, 2, 'bot', NULL, NULL, 'Mình đã chuyển yêu cầu của bạn cho nhân viên VIBE STUDIO. Nhân viên sẽ phản hồi ngay tại khung chat này, bạn vui lòng chờ trong giây lát nhé.', '2026-11-01 15:26:19', 1),
(25, 2, 'bot', NULL, NULL, 'Nhân viên Nhân viên mẫu đã tham gia hỗ trợ bạn.', '2026-11-01 15:26:49', 1),
(26, 2, 'nhanvien', NULL, 1, 'hi', '2026-11-01 15:26:49', 1),
(27, 1, 'khach', 4, NULL, 'Tôi muốn hỏi giá thuê dịch vụ.', '2026-11-01 15:29:14', 1),
(28, 1, 'khach', 4, NULL, 'Tôi muốn đặt lịch chụp ảnh.', '2026-11-01 15:29:15', 1),
(29, 1, 'khach', 4, NULL, 'Tôi cần nhân viên hỗ trợ.', '2026-11-01 15:29:16', 1),
(30, 1, 'khach', 4, NULL, 'hi', '2026-11-01 15:30:46', 1),
(31, 1, 'khach', 4, NULL, 'hi', '2026-11-01 15:31:03', 1),
(32, 3, 'khach', 6, NULL, 'Tôi muốn hỏi giá thuê.', '2026-11-02 07:19:35', 1),
(33, 3, 'bot', NULL, NULL, 'Bạn có thể xem giá thuê và đơn vị tính ngay trên thẻ sản phẩm hoặc trang chi tiết sản phẩm. Nếu bạn cần tư vấn giá cho thời gian thuê cụ thể, hãy nhắn “Gặp nhân viên”.', '2026-11-02 07:19:35', 0),
(34, 4, 'khach', 6, NULL, 'Tôi cần nhân viên hỗ trợ.', '2026-11-02 07:19:53', 1),
(35, 4, 'bot', NULL, NULL, 'Mình đã chuyển yêu cầu của bạn cho nhân viên VIBE STUDIO. Nhân viên sẽ phản hồi ngay tại khung chat này, bạn vui lòng chờ trong giây lát nhé.', '2026-11-02 07:19:53', 1),
(36, 1, 'khach', 4, NULL, 'hi', '2026-11-02 18:53:06', 1),
(37, 1, 'khach', 4, NULL, 'hi', '2026-11-02 18:57:14', 1),
(38, 4, 'bot', NULL, NULL, 'Nhân viên Nhân viên mẫu đã tham gia hỗ trợ bạn.', '2026-11-02 19:01:14', 0),
(39, 1, 'khach', 4, NULL, 'hi', '2026-11-02 19:46:45', 1),
(40, 1, 'khach', 4, NULL, 'Tôi muốn hỏi giá thuê.', '2026-11-07 13:53:28', 1),
(41, 1, 'khach', 4, NULL, 'Tôi cần nhân viên hỗ trợ.', '2026-11-07 13:53:29', 1),
(42, 1, 'nhanvien', NULL, 1, 'chào bạn , t có thể giúp gì nào', '2026-11-07 15:25:37', 0),
(43, 2, 'bot', NULL, NULL, 'Nhân viên đã kết thúc cuộc trò chuyện. Cảm ơn bạn đã liên hệ VIBE STUDIO!', '2026-11-07 15:25:50', 1),
(44, 5, 'khach', 4, NULL, 'Tôi muốn hỏi giá thuê dịch vụ.', '2026-11-09 13:08:22', 1),
(45, 5, 'bot', NULL, NULL, 'Bạn có thể xem giá thuê và đơn vị tính ngay trên thẻ sản phẩm hoặc trang chi tiết sản phẩm. Nếu bạn cần tư vấn giá cho thời gian thuê cụ thể, hãy nhắn “Gặp nhân viên”.', '2026-11-09 13:08:22', 1),
(46, 5, 'khach', 4, NULL, 'Gặp nhân viên', '2026-11-09 13:09:03', 1),
(47, 5, 'bot', NULL, NULL, 'Mình đã chuyển yêu cầu của bạn cho nhân viên VIBE STUDIO. Nhân viên sẽ phản hồi ngay tại khung chat này, bạn vui lòng chờ trong giây lát nhé.', '2026-11-09 13:09:03', 1),
(50, 5, 'khach', 4, NULL, 'hi bạn', '2026-11-09 13:09:12', 1),
(51, 5, 'khach', 4, NULL, 'hi bạn', '2026-11-09 13:09:18', 1),
(52, 5, 'khach', 4, NULL, 'hi', '2026-11-09 13:09:25', 1),
(53, 5, 'khach', 4, NULL, 'Tôi muốn hỏi giá thuê.', '2026-11-09 13:09:51', 1),
(54, 5, 'khach', 4, NULL, 'Tôi cần nhân viên hỗ trợ.', '2026-11-09 13:09:53', 1),
(55, 5, 'khach', 4, NULL, 'Tôi muốn hỏi giá thuê sản phẩm.', '2026-11-09 13:10:04', 1),
(56, 5, 'khach', 4, NULL, 'Tôi muốn biết cách đặt thuê.', '2026-11-09 13:10:07', 1),
(58, 5, 'khach', 4, NULL, 'Tôi muốn gặp nhân viên hỗ trợ.', '2026-11-09 13:10:15', 1),
(59, 5, 'khach', 4, NULL, 'Tôi muốn hỏi giá thuê.', '2026-11-09 13:10:17', 1),
(60, 5, 'khach', 4, NULL, 'hi', '2026-11-09 13:10:29', 1),
(65, 5, 'khach', 4, NULL, 'hu', '2026-11-09 15:03:07', 1),
(66, 5, 'khach', 4, NULL, 'Tôi muốn hỏi giá thuê.', '2026-11-11 15:02:20', 1),
(67, 5, 'bot', NULL, NULL, 'Xin lỗi bạn, hiện nhân viên đang bận nên chưa kịp phản hồi. Mình đã ghi lại tin nhắn của bạn và nhân viên sẽ liên hệ lại sớm nhất có thể. Giờ làm việc của studio: 08:00 – 20:00.\n[[auto:cho-nv]]', '2026-11-23 13:03:31', 1),
(68, 8, 'khach', 4, NULL, 'máy ảnh canon', '2026-11-23 13:03:45', 1),
(69, 8, 'bot', NULL, NULL, 'Mình tìm thấy 2 sản phẩm phù hợp:\n[[sp:4,5]]', '2026-11-23 13:03:45', 1),
(70, 8, 'khach', 4, NULL, 'có gói chụp ảnh concept đám cưới hong', '2026-11-23 13:06:18', 1),
(71, 8, 'bot', NULL, NULL, 'Mình tìm thấy 5 sản phẩm phù hợp:\n[[sp:11,14,45,46,47]]', '2026-11-23 13:06:18', 1),
(72, 8, 'khach', 4, NULL, 'vậy chụp ảnh hanbook cái nào rẻ nhất', '2026-11-23 13:06:50', 1),
(73, 8, 'bot', NULL, NULL, 'Cảm ơn bạn đã liên hệ VIBE STUDIO. Mình chưa có đủ thông tin để trả lời chính xác. Bạn có thể hỏi về giá thuê, cách đặt lịch hoặc nhắn “Gặp nhân viên” để được hỗ trợ trực tiếp.', '2026-11-23 13:06:50', 1),
(74, 8, 'khach', 4, NULL, 'Hanbook', '2026-11-23 13:19:26', 1),
(75, 8, 'bot', NULL, NULL, 'Cảm ơn bạn đã liên hệ VIBE STUDIO. Mình chưa có đủ thông tin để trả lời chính xác. Bạn có thể hỏi về giá thuê, cách đặt lịch hoặc nhắn “Gặp nhân viên” để được hỗ trợ trực tiếp.', '2026-11-23 13:19:26', 1),
(76, 8, 'khach', 4, NULL, 'váy cưới', '2026-11-23 13:19:33', 1),
(77, 8, 'bot', NULL, NULL, 'Mình tìm thấy 5 sản phẩm phù hợp:\n[[sp:45,46,47,48,49]]', '2026-11-23 13:19:33', 1),
(78, 8, 'khach', 4, NULL, 'hanbok', '2026-11-23 13:19:44', 1),
(79, 8, 'bot', NULL, NULL, 'Mình tìm thấy 5 sản phẩm phù hợp:\n[[sp:19,81,82,83,84]]', '2026-11-23 13:19:44', 1),
(80, 8, 'khach', 4, NULL, 'có sản phẩm kanon hong', '2026-11-23 13:19:58', 1),
(81, 8, 'bot', NULL, NULL, 'Cảm ơn bạn đã liên hệ VIBE STUDIO. Mình chưa có đủ thông tin để trả lời chính xác. Bạn có thể hỏi về giá thuê, cách đặt lịch hoặc nhắn “Gặp nhân viên” để được hỗ trợ trực tiếp.', '2026-11-23 13:19:58', 1),
(82, 8, 'khach', 4, NULL, 'có sản phẩm canon hong', '2026-11-23 13:20:11', 1),
(83, 8, 'bot', NULL, NULL, 'Mình tìm thấy 4 sản phẩm phù hợp:\n[[sp:4,5,33,35]]', '2026-11-23 13:20:11', 1),
(84, 8, 'khach', 4, NULL, 'tư vấn chụp ảnh cưới', '2026-11-23 15:49:43', 0),
(85, 8, 'bot', NULL, NULL, 'Mình tìm thấy 5 sản phẩm phù hợp:\n[[sp:45,46,47,48,49]]', '2026-11-23 15:49:43', 1),
(86, 8, 'khach', 4, NULL, 'gợi ý gói chụp cho t với', '2026-12-05 13:22:18', 0),
(87, 8, 'bot', NULL, NULL, 'Cảm ơn bạn đã liên hệ VIBE STUDIO. Mình chưa có đủ thông tin để trả lời chính xác. Bạn có thể hỏi về giá thuê, cách đặt lịch hoặc nhắn “Gặp nhân viên” để được hỗ trợ trực tiếp.', '2026-12-05 13:22:38', 1),
(88, 8, 'khach', 4, NULL, 'có máy cannon hong', '2026-12-05 13:22:55', 0),
(89, 8, 'bot', NULL, NULL, 'VIBE Studio hiện có sẵn máy ảnh Canon cho thuê bạn nhé! Bên mình có các dòng máy gồm Canon EOS với giá 300.000 VNĐ/ngày và Canon EOS 250D với giá 400.000 VNĐ/ngày. Bạn có muốn đặt thuê dòng máy nào không ạ?\n[[sp:4,5]]', '2026-12-05 13:23:03', 1),
(90, 8, 'khach', 4, NULL, 'có máy toshiba hong', '2026-12-05 13:23:20', 0),
(91, 8, 'bot', NULL, NULL, 'Cảm ơn bạn đã liên hệ VIBE STUDIO. Mình chưa có đủ thông tin để trả lời chính xác. Bạn có thể hỏi về giá thuê, cách đặt lịch hoặc nhắn “Gặp nhân viên” để được hỗ trợ trực tiếp.', '2026-12-05 13:23:40', 1),
(92, 8, 'khach', 4, NULL, 'có máy canon hong', '2026-12-05 13:31:25', 0),
(93, 8, 'bot', NULL, NULL, 'Mình tìm thấy 2 sản phẩm phù hợp:\n[[sp:4,5]]', '2026-12-05 13:31:25', 0),
(94, 8, 'khach', 4, NULL, 'có máy toshiba hong', '2026-12-05 13:31:35', 0),
(95, 8, 'bot', NULL, NULL, 'Cảm ơn bạn đã liên hệ VIBE STUDIO. Mình chưa có đủ thông tin để trả lời chính xác. Bạn có thể hỏi về giá thuê, cách đặt lịch hoặc nhắn “Gặp nhân viên” để được hỗ trợ trực tiếp.', '2026-12-05 13:31:55', 0),
(96, 8, 'khach', 4, NULL, 'giá máy ảnh nào rẻ nhất mà bên bạn có', '2026-12-05 13:32:27', 0),
(97, 8, 'bot', NULL, NULL, 'Cảm ơn bạn đã liên hệ VIBE STUDIO. Mình chưa có đủ thông tin để trả lời chính xác. Bạn có thể hỏi về giá thuê, cách đặt lịch hoặc nhắn “Gặp nhân viên” để được hỗ trợ trực tiếp.', '2026-12-05 13:32:47', 0),
(98, 9, 'khach', 10, NULL, 'Tôi cần nhân viên hỗ trợ.', '2026-12-06 13:55:51', 0),
(99, 9, 'bot', NULL, NULL, 'Mình đã chuyển yêu cầu của bạn cho nhân viên VIBE STUDIO. Nhân viên sẽ phản hồi ngay tại khung chat này, bạn vui lòng chờ trong giây lát nhé.', '2026-12-06 13:55:51', 0),
(100, 9, 'khach', 10, NULL, 'e ngu chua', '2026-12-06 13:55:59', 0),
(101, 10, 'khach', 10, NULL, 'Tôi muốn hỏi giá thuê dịch vụ.', '2026-12-06 13:56:24', 0),
(102, 10, 'bot', NULL, NULL, 'Bạn có thể xem giá thuê và đơn vị tính ngay trên thẻ sản phẩm hoặc trang chi tiết sản phẩm. Nếu bạn cần tư vấn giá cho thời gian thuê cụ thể, hãy nhắn “Gặp nhân viên”.', '2026-12-06 13:56:24', 1),
(103, 11, 'khach', 10, NULL, 'Tôi muốn hỏi giá thuê dịch vụ.', '2026-12-06 14:04:47', 0),
(104, 11, 'bot', NULL, NULL, 'Bạn có thể xem giá thuê và đơn vị tính ngay trên thẻ sản phẩm hoặc trang chi tiết sản phẩm. Nếu bạn cần tư vấn giá cho thời gian thuê cụ thể, hãy nhắn “Gặp nhân viên”.', '2026-12-06 14:04:59', 1),
(105, 11, 'khach', 10, NULL, 'e ngu chua', '2026-12-06 14:05:02', 0),
(106, 11, 'bot', NULL, NULL, 'Trợ lý AI đang tạm thời gián đoạn nên chưa trả lời được ngay. Mình đã ghi nhận tin nhắn của bạn. Bạn có thể thử lại sau ít phút hoặc nhắn \"Gặp nhân viên\" để được hỗ trợ trực tiếp.', '2026-12-06 14:05:16', 1),
(107, 12, 'khach', 10, NULL, 'Tôi muốn hỏi giá thuê dịch vụ.', '2026-12-06 14:08:02', 0),
(108, 12, 'bot', NULL, NULL, 'Chào bạn! Mình có thể giúp bạn biết giá thuê cho dịch vụ nào nhé—phòng chụp, gói look, máy ảnh, phụ kiện hay trang phục? Bạn đang quan tâm thuê gì và trong bao lâu?', '2026-12-06 14:08:04', 0),
(109, 12, 'khach', 10, NULL, 'm ngu lom\'', '2026-12-06 14:08:25', 0),
(110, 13, 'khach', 10, NULL, 'Tôi muốn hỏi giá thuê dịch vụ.', '2026-12-06 14:08:45', 0),
(111, 13, 'bot', NULL, NULL, 'Chào bạn! Mình có rất nhiều dịch vụ cho thuê như phòng chụp, trang phục, máy ảnh, phụ kiện… Bạn đang quan tâm tới loại nào (ví dụ: gói Look, phòng studio, áo dài, hay phụ kiện ánh sáng)? Ngoài ra, bạn muốn chụp trong nhà hay ngoài trời, ngày giờ dự kiến và số người tham gia là bao nhiêu?', '2026-12-06 14:08:47', 0),
(112, 13, 'khach', 10, NULL, 'm ngu lom\'', '2026-12-06 14:08:54', 0),
(113, 14, 'khach', 10, NULL, 'Tôi muốn hỏi giá thuê dịch vụ.', '2026-12-06 14:09:14', 0),
(114, 14, 'bot', NULL, NULL, 'Chào bạn! Mình có thể giúp bạn biết giá thuê cho dịch vụ nào nhé—bạn đang quan tâm phòng chụp, máy ảnh, phụ kiện, hay trang phục nào? Bạn có nhu cầu chụp trong nhà hay ngoài trời, và dự định thuê bao lâu?', '2026-12-06 14:09:15', 0),
(115, 14, 'khach', 10, NULL, 'phong', '2026-12-06 14:09:24', 0),
(116, 15, 'khach', 10, NULL, 'Tôi muốn hỏi giá thuê dịch vụ.', '2026-12-06 14:09:42', 1),
(117, 15, 'bot', NULL, NULL, 'Bạn muốn thuê dịch vụ nào ạ? Ví dụ: gói Look chụp ảnh, phòng studio, máy ảnh, phụ kiện hay trang phục. Bạn có nhu cầu chụp trong nhà hay ngoài trời, ngày giờ và số người tham gia không? ', '2026-12-06 14:09:44', 1),
(118, 15, 'bot', NULL, NULL, 'Nhân viên đã kết thúc cuộc trò chuyện. Cảm ơn bạn đã liên hệ VIBE STUDIO!', '2026-12-06 14:10:20', 1),
(119, 16, 'khach', 10, NULL, 'Tôi muốn hỏi giá thuê dịch vụ.', '2026-12-06 14:10:39', 0),
(120, 16, 'bot', NULL, NULL, 'Chào bạn! Mình có thể giúp bạn biết giá thuê cho dịch vụ nào nhé? Bạn đang cần thuê phòng chụp, máy ảnh, trang phục, phụ kiện hay gói chụp ảnh nào? Ngoài ra, bạn muốn chụp trong nhà hay ngoài trời, thời gian dự kiến và số người tham gia là bao nhiêu?', '2026-12-06 14:10:42', 1),
(121, 17, 'khach', 10, NULL, 'Tôi muốn hỏi giá thuê dịch vụ.', '2026-12-06 14:13:22', 0),
(122, 17, 'bot', NULL, NULL, 'Bạn muốn thuê loại dịch vụ nào ạ? Ví dụ như phòng chụp, máy ảnh, phụ kiện, hoặc trang phục. Bạn dự định chụp trong nhà hay ngoài trời, và khoảng thời gian bao lâu? ', '2026-12-06 14:13:25', 0),
(123, 18, 'khach', 10, NULL, 'Tôi muốn hỏi giá thuê dịch vụ.', '2026-12-06 14:14:13', 0),
(124, 18, 'bot', NULL, NULL, 'Chào bạn! Mình có thể giúp bạn biết giá thuê cho dịch vụ nào nhé? Bạn đang muốn thuê phòng chụp, máy ảnh, phụ kiện ánh sáng hay trang phục nào? ', '2026-12-06 14:14:15', 0),
(125, 19, 'khach', 10, NULL, 'Tôi muốn đặt lịch chụp ảnh.', '2026-12-06 14:18:16', 0),
(126, 19, 'bot', NULL, NULL, 'Chào bạn! Bạn muốn chụp loại ảnh nào (cặp đôi, gia đình, cá nhân…) và muốn ở trong studio hay ngoài trời? Ngân sách và ngày giờ dự kiến bạn dự định là bao nhiêu? Số người tham gia chụp là bao nhiêu?\n[[sp:70,92]]', '2026-12-06 14:18:18', 1),
(127, 20, 'khach', 10, NULL, 'Tôi muốn hỏi giá thuê dịch vụ.', '2026-12-06 14:18:37', 0),
(128, 20, 'bot', NULL, NULL, 'Chào bạn! Bạn muốn thuê dịch vụ nào của VIBE STUDIO ạ? Ví dụ như gói Look, phòng studio, máy ảnh, phụ kiện hay trang phục nào, và bạn dự định chụp trong nhà hay ngoài trời, ngày giờ dự kiến thế nào? Mình sẽ gửi giá chi tiết ngay sau khi biết rõ nhu cầu.', '2026-12-06 14:18:39', 1),
(129, 20, 'khach', 10, NULL, 'giá phòng', '2026-12-06 14:18:49', 0),
(130, 20, 'bot', NULL, NULL, 'Mình tìm thấy 5 sản phẩm phù hợp:\n[[sp:9,10,11,12,13]]', '2026-12-06 14:18:50', 1),
(131, 20, 'khach', 10, NULL, 'm ngu lom\'', '2026-12-06 14:19:16', 0),
(132, 20, 'bot', NULL, NULL, 'Các phòng chụp của chúng mình có giá như sau:\n\n- **Phòng Studio Trắng (DV-009)** – 200.000đ/giờ  \n- **Phòng Vintage (DV-010)** – 250.000đ/giờ  \n- **Phòng Concept Hàn Quốc (DV-011)** – 220.000đ/giờ  \n- **Phòng Ánh Sáng Tự Nhiên (DV-013)** – 280.000đ/giờ  \n- **Phòng Phông Trơn (DV-014)** – 250.000đ/giờ  \n- **Phòng Minimal (DV-015)** – 180.000đ/giờ  \n- **Phòng Cyclorama (DV-016)** – 350.000đ/giờ  \n\nNếu bạn cần biết chi tiết hơn hoặc muốn đặt phòng, mình sẽ hỗ trợ ngay.  \n[[sp:DV-009,DV-010,DV-011,DV-013,DV-014]]', '2026-12-06 14:19:17', 1),
(133, 20, 'khach', 10, NULL, 'm hiểu tiếng ng ko', '2026-12-06 14:19:31', 0),
(134, 20, 'bot', NULL, NULL, 'Mình tìm thấy 5 sản phẩm phù hợp:\n[[sp:9,10,11,12,13]]', '2026-12-06 14:19:33', 1),
(135, 20, 'khach', 10, NULL, 'đề suất các phòng hàn quốc', '2026-12-06 14:20:11', 0),
(136, 20, 'bot', NULL, NULL, 'Phòng Concept Hàn Quốc (DV-011) là không gian sáng, nhẹ nhàng, phù hợp cho các buổi chụp ảnh cá nhân, lookbook hay ảnh cặp đôi. Giá thuê **220.000 đ/giờ**, sức chứa tối đa 6 người, trang bị sofa đen, bàn trà nhỏ, thảm khu chụp, phông nền trắng, đèn softbox và đèn đứng studio. Nếu bạn muốn kết hợp thêm trang phục Hanbok hay phụ kiện Hàn Quốc, mình có thể gợi ý các mẫu phù hợp.\n\n[[sp:DV-011]]', '2026-12-06 14:20:13', 0);

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `chitietdon`
--

CREATE TABLE `chitietdon` (
  `CTD_Ma` int(11) NOT NULL,
  `DDL_Ma` int(11) NOT NULL,
  `DV_Ma` int(11) NOT NULL,
  `CTD_SoLuong` int(11) NOT NULL DEFAULT 1,
  `CTD_KichCo` varchar(20) DEFAULT NULL,
  `CTD_BatDau` datetime NOT NULL,
  `CTD_KetThuc` datetime NOT NULL,
  `CTD_DonGia` decimal(12,0) NOT NULL,
  `CTD_ThanhTien` decimal(12,0) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_vietnamese_ci;

--
-- Đang đổ dữ liệu cho bảng `chitietdon`
--

INSERT INTO `chitietdon` (`CTD_Ma`, `DDL_Ma`, `DV_Ma`, `CTD_SoLuong`, `CTD_KichCo`, `CTD_BatDau`, `CTD_KetThuc`, `CTD_DonGia`, `CTD_ThanhTien`) VALUES
(1, 1, 8, 1, NULL, '2026-10-20 08:00:00', '2026-10-20 20:00:00', 380000, 380000),
(2, 2, 3, 1, NULL, '2026-10-20 08:00:00', '2026-10-20 20:00:00', 350000, 350000),
(3, 3, 7, 1, NULL, '2026-10-20 08:00:00', '2026-10-22 08:00:00', 450000, 900000),
(4, 4, 7, 1, NULL, '2026-10-25 08:00:00', '2026-10-26 08:00:00', 450000, 450000),
(5, 5, 7, 1, NULL, '2026-10-24 08:00:00', '2026-10-25 08:00:00', 450000, 450000),
(6, 6, 20, 1, NULL, '2026-10-26 08:00:00', '2026-10-27 08:00:00', 200000, 200000),
(7, 7, 8, 1, NULL, '2026-10-27 08:00:00', '2026-10-28 08:00:00', 380000, 380000),
(8, 8, 24, 1, NULL, '2026-10-27 08:00:00', '2026-11-05 08:00:00', 180000, 1620000),
(9, 8, 8, 3, NULL, '2026-10-27 08:00:00', '2026-10-28 08:00:00', 380000, 1140000),
(10, 9, 7, 1, NULL, '2026-10-27 08:00:00', '2026-10-28 08:00:00', 450000, 450000),
(11, 10, 6, 1, NULL, '2026-10-27 08:00:00', '2026-10-28 08:00:00', 320000, 320000),
(12, 11, 1, 1, NULL, '2026-10-31 08:00:00', '2026-11-02 08:00:00', 500000, 1000000),
(13, 12, 12, 1, NULL, '2026-11-01 08:00:00', '2026-11-01 17:00:00', 300000, 2700000),
(14, 13, 8, 2, NULL, '2026-11-03 08:00:00', '2026-11-03 20:00:00', 380000, 760000),
(15, 14, 8, 1, NULL, '2026-11-02 21:00:00', '2026-11-03 21:00:00', 380000, 380000),
(16, 15, 8, 1, NULL, '2026-11-07 16:00:00', '2026-11-09 16:00:00', 380000, 760000),
(17, 16, 8, 1, NULL, '2026-11-09 14:00:00', '2026-11-10 14:00:00', 380000, 380000),
(22, 21, 7, 1, NULL, '2026-11-14 22:00:00', '2026-11-17 22:00:00', 450000, 1350000),
(23, 22, 7, 1, NULL, '2026-11-13 22:00:00', '2026-11-14 22:00:00', 450000, 450000),
(24, 23, 6, 1, NULL, '2026-11-13 23:00:00', '2026-11-20 23:00:00', 320000, 2240000),
(25, 23, 6, 1, NULL, '2026-11-13 23:00:00', '2026-12-03 23:00:00', 320000, 6400000),
(26, 24, 37, 1, NULL, '2026-11-24 08:00:00', '2026-11-24 17:00:00', 2500000, 2500000),
(27, 25, 100, 1, 'Nữ: M', '2026-12-05 08:00:00', '2026-12-05 17:00:00', 3500000, 31500000),
(28, 26, 93, 1, 'Nữ: S', '2026-12-05 08:00:00', '2026-12-05 17:00:00', 3500000, 31500000),
(29, 27, 44, 1, NULL, '2026-12-05 08:00:00', '2026-12-05 17:00:00', 2900000, 26100000),
(30, 28, 57, 1, 'Nữ: L', '2026-12-05 08:00:00', '2026-12-05 17:00:00', 220000, 220000),
(31, 29, 5, 1, NULL, '2026-12-06 15:00:00', '2026-12-07 15:00:00', 400000, 400000),
(32, 29, 35, 1, NULL, '2026-12-06 15:00:00', '2026-12-07 15:00:00', 450000, 450000),
(33, 30, 91, 1, 'M', '2026-12-06 15:00:00', '2026-12-07 15:00:00', 1200000, 1200000),
(34, 30, 30, 1, NULL, '2026-12-06 15:00:00', '2026-12-06 16:00:00', 100000, 100000),
(35, 30, 75, 1, 'M', '2026-12-06 15:00:00', '2026-12-06 20:00:00', 240000, 240000),
(36, 31, 3, 1, NULL, '2026-12-06 15:00:00', '2026-12-06 16:00:00', 350000, 350000),
(37, 32, 82, 1, 'M', '2026-12-06 15:00:00', '2026-12-06 16:00:00', 1200000, 1200000),
(38, 32, 78, 1, 'M', '2026-12-06 15:00:00', '2026-12-06 16:00:00', 250000, 250000),
(39, 32, 22, 1, 'S', '2026-12-06 15:00:00', '2026-12-06 16:00:00', 160000, 160000),
(40, 32, 25, 1, NULL, '2026-12-06 15:00:00', '2026-12-06 16:00:00', 30000, 30000),
(41, 32, 45, 1, 'M', '2026-12-06 15:00:00', '2026-12-06 17:00:00', 180000, 180000),
(42, 33, 6, 1, NULL, '2026-12-06 15:00:00', '2026-12-06 16:00:00', 320000, 320000),
(43, 33, 74, 1, 'S', '2026-12-06 15:00:00', '2026-12-06 16:00:00', 200000, 200000),
(44, 33, 25, 1, NULL, '2026-12-06 15:00:00', '2026-12-06 16:00:00', 30000, 30000),
(45, 33, 36, 1, NULL, '2026-12-06 15:00:00', '2026-12-07 15:00:00', 1300000, 1300000),
(46, 33, 30, 1, NULL, '2026-12-06 15:00:00', '2026-12-06 16:00:00', 100000, 100000),
(47, 33, 28, 1, NULL, '2026-12-06 15:00:00', '2026-12-06 16:00:00', 20000, 20000),
(48, 34, 36, 1, NULL, '2026-12-06 15:05:00', '2026-12-06 16:00:00', 1300000, 1300000),
(49, 34, 29, 2, NULL, '2026-12-06 16:00:00', '2026-12-06 17:00:00', 300000, 600000),
(50, 34, 26, 1, NULL, '2026-12-06 16:00:00', '2026-12-06 17:00:00', 45000, 45000),
(51, 34, 25, 1, NULL, '2026-12-06 16:00:00', '2026-12-06 17:00:00', 30000, 30000),
(52, 35, 7, 1, NULL, '2026-12-06 16:00:00', '2026-12-07 16:00:00', 450000, 450000);

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `chitietdon_bophan`
--

CREATE TABLE `chitietdon_bophan` (
  `CTD_Ma` int(11) NOT NULL,
  `CTDBP_Ten` varchar(120) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_vietnamese_ci;

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `dangnhap_thatbai`
--

CREATE TABLE `dangnhap_thatbai` (
  `DNTB_Ma` int(11) NOT NULL,
  `DNTB_Email` varchar(100) NOT NULL,
  `DNTB_IP` varchar(45) NOT NULL,
  `DNTB_ThoiGian` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `dangnhap_thatbai`
--

INSERT INTO `dangnhap_thatbai` (`DNTB_Ma`, `DNTB_Email`, `DNTB_IP`, `DNTB_ThoiGian`) VALUES
(20, 'haob2404874@student.ctu.edu.vn', '::1', '2026-12-06 14:25:10'),
(21, 'haob2404855@student.ctu.edu.vn', '::1', '2026-12-06 14:25:24'),
(22, 'haob2404855@student.ctu.edu.vn', '::1', '2026-12-06 14:25:29'),
(23, 'haob2404855@student.ctu.edu.vn', '::1', '2026-12-06 14:25:35'),
(24, 'haob2404855@student.ctu.edu.vn', '::1', '2026-12-06 14:25:39'),
(25, 'haob2404855@student.ctu.edu.vn', '::1', '2026-12-06 14:25:52'),
(27, 'hao1@gmail.com', '::1', '2026-12-06 14:44:12');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `danhgia`
--

CREATE TABLE `danhgia` (
  `DG_Ma` int(11) NOT NULL,
  `ND_Ma` int(11) NOT NULL,
  `DDL_Ma` int(11) NOT NULL,
  `DV_Ma` int(11) NOT NULL,
  `DG_SoSao` tinyint(1) NOT NULL,
  `DG_NoiDung` text DEFAULT NULL,
  `DG_NgayTao` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_vietnamese_ci;

--
-- Đang đổ dữ liệu cho bảng `danhgia`
--

INSERT INTO `danhgia` (`DG_Ma`, `ND_Ma`, `DDL_Ma`, `DV_Ma`, `DG_SoSao`, `DG_NoiDung`, `DG_NgayTao`) VALUES
(1, 4, 6, 20, 5, NULL, '2026-10-27 12:20:44'),
(2, 4, 7, 8, 5, 'trải nghiệm tốt', '2026-10-27 12:23:47'),
(3, 4, 4, 7, 4, 'tốt', '2026-10-27 12:26:50'),
(4, 4, 1, 8, 5, 'Máy ảnh chụp đẹp, pin trâu, rất hài lòng.', '2026-10-26 10:00:00'),
(5, 4, 2, 3, 4, 'Máy nhẹ, dễ dùng, phù hợp người mới.', '2026-10-27 09:30:00'),
(6, 4, 8, 24, 5, 'Trang phục đẹp, form chuẩn, đáng tiền.', '2026-11-06 14:00:00'),
(7, 4, 8, 8, 4, 'Máy ảnh nhỏ gọn, ảnh nét tốt.', '2026-11-06 14:30:00'),
(8, 4, 15, 8, 5, 'Thuê 2 ngày, máy hoạt động ổn định.', '2026-11-10 09:00:00'),
(9, 4, 16, 8, 3, 'Máy ổn, nhưng pin hơi yếu vào cuối ngày.', '2026-11-11 10:00:00'),
(10, 4, 24, 37, 5, 'gút', '2026-12-06 14:51:12'),
(11, 10, 29, 5, 5, 'ngon', '2026-12-06 15:04:54'),
(12, 10, 29, 35, 5, 'xịn', '2026-12-06 15:05:00'),
(13, 10, 30, 91, 5, 'mặc mát, thơm sạch sẻ', '2026-12-06 15:05:25'),
(14, 10, 30, 30, 5, 'ok', '2026-12-06 15:05:51'),
(15, 10, 30, 75, 5, 'đẹp', '2026-12-06 15:05:58'),
(16, 19, 31, 3, 5, 'chụp đẹp', '2026-12-06 15:16:24'),
(17, 19, 32, 82, 4, 'dịch vụ tuyệt vời, nhân viên tận tâm', '2026-12-06 15:17:08'),
(18, 19, 32, 78, 5, 'đẹp', '2026-12-06 15:17:17'),
(19, 19, 32, 45, 3, 'ko có size bự mặc hơi trật', '2026-12-06 15:18:41'),
(20, 19, 32, 22, 5, 'hơi trật', '2026-12-06 15:18:56'),
(21, 19, 32, 25, 5, 'ngon bổ rẻ', '2026-12-06 15:19:06');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `dichvu`
--

CREATE TABLE `dichvu` (
  `DV_Ma` int(11) NOT NULL,
  `DV_Ten` varchar(150) NOT NULL,
  `DV_Loai` varchar(30) NOT NULL,
  `DV_MoTa` text DEFAULT NULL,
  `DV_MoTaChiTiet` text DEFAULT NULL,
  `DV_GiaThue` decimal(12,0) NOT NULL,
  `DV_DonViTinh` varchar(20) NOT NULL DEFAULT 'giờ',
  `DV_HinhAnh` varchar(255) DEFAULT NULL,
  `DV_SoLuong` int(11) NOT NULL DEFAULT 1,
  `DV_DangBan` tinyint(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_vietnamese_ci;

--
-- Đang đổ dữ liệu cho bảng `dichvu`
--

INSERT INTO `dichvu` (`DV_Ma`, `DV_Ten`, `DV_Loai`, `DV_MoTa`, `DV_MoTaChiTiet`, `DV_GiaThue`, `DV_DonViTinh`, `DV_HinhAnh`, `DV_SoLuong`, `DV_DangBan`) VALUES
(1, 'Lumix', 'thiet_bi', 'Máy ảnh Full Frame phù hợp cho chụp chân dung và sự kiện.', NULL, 500000, 'ngày', 'cam1.png', 3, 1),
(2, 'Sony 7C', 'thiet_bi', 'Máy ảnh đa dụng, chất lượng hình ảnh cao, phù hợp nhiều concept.', NULL, 450000, 'ngày', 'cam2.png', 3, 1),
(3, 'Fujifilm X-S10', 'thiet_bi', 'Máy ảnh Fujifilm dễ sử dụng, thích hợp cho người mới bắt đầu.', NULL, 350000, 'ngày', 'cam3.png', 3, 1),
(4, 'Canon EOS', 'thiet_bi', 'Thiết kế nhỏ gọn, tiện lợi cho chụp ảnh cá nhân.', NULL, 300000, 'ngày', 'cam4.png', 3, 1),
(5, 'Canon EOS 250D', 'thiet_bi', 'Máy ảnh phong cách cổ điển, phù hợp chụp chân dung nghệ thuật.', NULL, 400000, 'ngày', 'cam5.png', 1, 1),
(6, 'Fujifilm X-T4', 'thiet_bi', 'Máy ảnh nhỏ gọn, lấy nét nhanh và dễ dàng sử dụng.', NULL, 320000, 'ngày', 'cam6.png', 3, 1),
(7, 'Fujifilm X-T5', 'thiet_bi', 'Máy ảnh Full Frame phù hợp cho nhiều thể loại chụp ảnh chuyên nghiệp.', NULL, 450000, 'ngày', 'cam7.png', 3, 1),
(8, 'Fujifilm X-A5', 'thiet_bi', 'Máy ảnh nhỏ gọn, phù hợp chụp ảnh và quay video sáng tạo.', NULL, 380000, 'ngày', 'cam8.png', 3, 1),
(9, 'Phòng Studio Trắng', 'phong_chup', 'Không gian trắng tối giản, phù hợp chụp chân dung và sản phẩm.', 'Phông nền trắng\nĐèn softbox bên trái\nĐèn softbox bên phải\nĐèn chiếu sáng trên ray trần\nBàn làm việc\nGhế đẩu\nMàn hình theo dõi', 200000, 'giờ', 'phong1.png', 1, 1),
(10, 'Phòng Vintage', 'phong_chup', 'Không gian mang phong cách vintage, ấm áp và độc đáo.', 'Sofa xanh vintage\nBàn trà gỗ\nBàn ăn gỗ\nGhế ăn gỗ\nKhung tranh treo tường\nĐèn tản sáng studio\nRay trượt máy quay', 250000, 'giờ', 'phong2.png', 1, 1),
(11, 'Phòng Concept Hàn Quốc', 'phong_chup', 'Không gian sáng, nhẹ nhàng phù hợp chụp ảnh cá nhân, lookbook.', 'Sofa đen\nBàn trà nhỏ\nThảm khu chụp\nPhông nền trắng\nĐèn softbox\nĐèn đứng studio', 220000, 'giờ', 'phong3.png', 1, 1),
(12, 'Phòng Lighting', 'phong_chup', 'Không gian ngoài trời với nhiều góc chụp tự nhiên, thoáng đãng.', 'Phông nền cuộn trắng\r\nĐèn softbox\r\nĐèn tản sáng dạng lưới\r\nGiàn khung treo đèn\r\nXe đẩy máy quay\r\nMàn hình theo dõi', 300000, 'giờ', 'phong4.png', 1, 1),
(13, 'Phòng Ánh Sáng Tự Nhiên', 'phong_chup', 'Không gian lãng mạn dành cho các concept chụp ảnh đôi, cưới.', 'Ghế bành trắng\r\nBàn đá lớn\r\nChậu cây trang trí\r\nKệ trang trí\r\nPhông nền trắng\r\nĐèn softbox', 280000, 'giờ', 'phong5.png', 1, 1),
(14, 'Phòng Phông Trơn', 'phong_chup', 'Không gian trang trí nhiều hoa tươi và màu sắc sinh động.', 'Phông nền trắng\r\nGhế gỗ\r\nGhế đẩu gỗ\r\nĐèn softbox bên trái\r\nĐèn softbox bên phải\r\nMàn hình theo dõi', 250000, 'giờ', 'phong6.png', 1, 1),
(15, 'Phòng Minimal', 'phong_chup', 'Không gian tối giản, hiện đại, dễ dàng phối hợp nhiều concept.', 'Phông nền trắng\nĐèn softbox bên trái\nĐèn softbox bên phải\nMàn hình theo dõi\nGiá treo trang phục\nBàn làm việc\nGhế bàn', 180000, 'giờ', 'phong7.png', 1, 1),
(16, 'Phòng Cyclorama', 'phong_chup', 'Không gian sang trọng, đẳng cấp, thích hợp chụp ảnh thời trang.', 'Phông nền trắng\r\nĐèn softbox bên trái\r\nĐèn softbox bên phải\r\nMàn hình theo dõi\r\nGiá treo trang phục\r\nBàn dụng cụ', 350000, 'giờ', 'phong8.png', 1, 1),
(17, 'Streetwear', 'trang_phuc', 'Trang phục phong cách đường phố pha chút cổ điển cực kỳ cá tính và nổi bật.', NULL, 150000, 'ngày', 'bo1.png', 10, 1),
(18, 'Aesthetic Grunge', 'trang_phuc', 'Trang phục với phong cách Y2K pha chút Vintage Grunge đầy cá tính.', NULL, 180000, 'ngày', 'bo2.png', 10, 1),
(19, 'Hanbok Hàn Quốc', 'trang_phuc', 'Trang phục Hanbok truyền thống nhiều màu sắc nổi bật.', NULL, 200000, 'ngày', 'bo3.png', 10, 1),
(20, 'Mori Boy', 'trang_phuc', 'Trang phục mang phong cách Mori Boy kết hợp với Goblincore hoặc Gorpcore nhẹ.', NULL, 200000, 'ngày', 'bo4.png', 10, 1),
(21, 'Gothic Minimalist', 'trang_phuc', 'Trang phục mang phong cách Darkwear cá tính. ', NULL, 220000, 'ngày', 'bo5.png', 10, 1),
(22, 'Retro', 'trang_phuc', 'Trang phục mang phong cách retro năng động, cá tính.', NULL, 160000, 'ngày', 'bo6.png', 10, 1),
(23, 'Napoleon Jacket', 'trang_phuc', 'Bộ trang phục mang đậm phong cách Subversive Grunge kết hợp Dark Coquette.', NULL, 170000, 'ngày', 'bo7.png', 10, 1),
(24, 'Zoey Dress', 'trang_phuc', 'Bộ trang phục mang phong cách Coquette kết hợp với tông màu nâu và hồng nữ tính.', NULL, 180000, 'ngày', 'bo8.png', 10, 1),
(25, 'Chân đèn Victory MD-240A', 'phu_kien', 'Chân đèn chắc chắn, chịu lực cao cho đèn flash studio.', NULL, 30000, 'giờ', 'chanden1.png', 4, 1),
(26, 'Chân đèn AMmastar AT-850', 'phu_kien', 'Thiết kế ba chân thấp và xoè rộng giúp hạ thấp trọng tâm, tăng cường độ chịu lực và chống lật hiệu quả cho các thiết bị gắn phía trên', NULL, 45000, 'giờ', 'chanden2.png', 3, 1),
(27, 'Chân đèn Jinbei M1', 'phu_kien', 'Chân đèn với thiết kế ba chân có độ cao khác nhau xếp chồng lên nhau được, giúp chịu tải trọng lớn của đèn studio', NULL, 60000, 'giờ', 'chanden3.png', 2, 1),
(28, 'Chân đèn mini LS-32', 'phu_kien', 'Chân đèn nhỏ gọn hỗ trợ đánh sáng góc thấp.', NULL, 20000, 'giờ', 'chanden4.png', 5, 1),
(29, 'Chân máy quay Ulanzi MT -81', 'phu_kien', 'Chân máy ảnh vững chãi, đầu bi mượt mà.', NULL, 300000, 'giờ', 'chanmay1.png', 3, 1),
(30, 'Chân máy ảnh Tripob Beike Q166A', 'phu_kien', 'Chân máy chất liệu carbon siêu nhẹ, dễ di chuyển.', NULL, 100000, 'giờ', 'chanmay2.png', 2, 1),
(31, 'Tấm hắt sáng phẳng', 'phu_kien', 'Đạo cụ hắt sáng hỗ trợ đổi màu (vàng, bạc, trắng, đen, mờ).', NULL, 100000, 'lượt', 'hatsang1.png', 4, 0),
(32, 'Tấm hắt sáng 5in1 80cm', 'phu_kien', 'Tấm hắt sáng kích thước lớn dùng cho chụp toàn thân.', NULL, 800000, 'lượt', 'hatsang2.png', 3, 1),
(33, 'Len Canon RF 85mm f/2 Macro', 'phu_kien', 'Len chụp chân dung quốc dân, nhỏ gọn, nét tốt.', NULL, 500000, 'ngày', 'len1.png', 3, 1),
(34, 'Len Nikon PC-E 45mm f2.8D ED', 'phu_kien', 'Len zoom cao cấp khẩu lớn chuyên nghiệp.', NULL, 400000, 'ngày', 'len2.png', 2, 1),
(35, 'Len Canon EF 20-35mm f/2.8L USM', 'phu_kien', 'Len chuyên chụp phong cảnh, không gian rộng trong studio.', NULL, 450000, 'ngày', 'len3.png', 2, 1),
(36, 'Len Fujifilm XF 500mm F5.6 LM', 'phu_kien', 'Len chuyên chụp cận cảnh chi tiết sản phẩm, trang sức.', NULL, 1300000, 'ngày', 'len4.png', 2, 1),
(37, 'Look 1 - Royal White', 'dich_vu', 'Gói chụp ánh cưới phong cách hoàng gia thanh lịch tại studio, bao gồm:\r\nĐội ngũ thực hiện chuyên nghiệp: Nhiếp ảnh gia chính trực tiếp hướng dẫn tạo dáng tự nhiên, bắt trọn cảm xúc; chuyên viên makeup và làm tóc riêng biệt cho cô dâu - chú rể.\r\nTrang phục trọn gói: Tự chọn 01 mẫu váy dòng Luxury (kèm phụ kiện găng tay, voan cài tóc) và 01 bộ Suit đen cổ điển 3 mảnh cho chú rể.\r\nĐạo cụ & Bối cảnh: Độc quyền sử dụng set chụp Royal White tại studio với ánh sáng tự nhiên kết hợp đèn studio cao cấp và bó hoa cưới cầm tay nghệ thuật.\r\nHậu kỳ & Bàn giao: Trả toàn bộ file ảnh gốc ngay sau buổi chụp; tặng kèm gói chỉnh sửa chuyên sâu (cân chỉnh ánh sáng, làm mịn da, chỉnh vóc dáng tự nhiên) cho các ảnh chọn lọc.\r\nCam kết: Không phát sinh chi phí ẩn, hỗ trợ tận tình từ khâu thử đồ đến khi nhận ảnh hoàn thiện.', 'cuoi1.png,vay1.png,vay2.png,vay3.png,vay4.png,vay5.png', 2500000, 'ngày', 'cuoi12.png', 1, 1),
(38, 'Look 2 - Classic Couple', 'dich_vu', 'Look 2 – Classic Couple tập trung khai thác vẻ đẹp trong trẻo, ngọt ngào và những khoảnh khắc tương tác tự nhiên nhất của cặp đôi trên nền phông lụa trắng tinh khôi.\r\nChi tiết dịch vụ bao gồm:\r\nĐội ngũ thực hiện chuyên nghiệp: Nhiếp ảnh gia chính tận tâm bắt trọn từng biểu cảm tự nhiên, không gượng gạo; chuyên viên makeup & làm tóc theo phong cách Hàn Quốc nhẹ nhàng, trong trẻo.\r\n-Trang phục trọn gói: 01 váy cưới dáng xòe nhẹ cúp ngực tinh tế cho cô dâu và 01 bộ Suit 3 mảnh tông màu be/kem hiện đại kèm cà vạt cho chú rể.\r\nBối cảnh & Ánh sáng: Set chụp tối giản tại studio với hiệu ứng ánh sáng mềm mại, giúp làm nổi bật thần thái và sự gắn kết của hai nhân vật chính.\r\nHậu kỳ & Bàn giao: Bàn giao toàn bộ ảnh gốc sau buổi chụp; chỉnh sửa màu sắc trong trẻo và retouch tự nhiên cho các ảnh được chọn.\r\nCam kết: Ekip hỗ trợ tận tình từ khâu chọn đồ đến lúc hoàn thiện sản phẩm, không phát sinh chi phí ngoài gói.', 'Bao gồm: Trang phục cô dâu chú rể, makeup tone Hàn Quốc, chụp không giới hạn file tại 2 bối cảnh studio.', 2200000, 'ngày', 'cuoi2.png', 1, 1),
(39, 'Look 3 - European Vintage', 'dich_vu', 'Look 3 – European Vintage tái hiện vẻ đẹp lãng mạn, quý phái đậm chất điện ảnh châu Âu cổ điển với tông màu kem ấm áp và bố cục nghệ thuật tinh tế.\r\nChi tiết dịch vụ bao gồm:\r\nĐội ngũ thực hiện chuyên nghiệp: Nhiếp ảnh gia chính trực tiếp lên góc máy nghệ thuật, bắt trọn thần thái sang trọng; chuyên viên makeup & làm tóc theo phong cách cổ điển thanh lịch, tôn đường nét tự nhiên.\r\nTrang phục trọn gói: 01 mẫu váy cưới thiết kế cao cấp phối tay voan mềm mại cho cô dâu và 01 bộ Suit hai hàng khuy (Double-breasted) tông beige nâu cổ điển chuẩn phom dáng cho chú rể.\r\nBối cảnh & Đạo cụ: Độc quyền sử dụng set chụp European Vintage tại studio với phông lụa rủ, cụm hoa trắng kem lớn, ghế tựa cổ điển và hệ thống ánh sáng studio chuyên dụng.\r\nHậu kỳ & Bàn giao: Trả toàn bộ file ảnh gốc sau buổi chụp; chỉnh sửa màu sắc theo tone vintage sang trọng, retouch da và chi tiết trang phục hoàn hảo cho các ảnh chọn lọc.\r\nCam kết: Thuê trọn gói tại TP. Cần Thơ, ekip hỗ trợ tận tâm xuyên suốt buổi chụp và không phát sinh chi phí ẩn.', 'Bao gồm: Váy cưới đuôi cá hoặc xòe bồng, vest tông trầm, hỗ trợ phụ kiện hoa cầm tay và khăn voan.', 2800000, 'ngày', 'cuoi3.png', 1, 1),
(40, 'Look 4 - Modern Confetti', 'dich_vu', 'Look 4 – Modern Confetti mang không khí lễ hội tươi vui, hiện đại và tràn đầy năng lượng hạnh phúc, lý tưởng cho các cặp đôi yêu thích sự tự nhiên, rạng rỡ.\r\nChi tiết dịch vụ bao gồm:\r\nĐội ngũ thực hiện chuyên nghiệp: Nhiếp ảnh gia chính có kỹ thuật bắt khoảnh khắc chuyển động (action) sắc nét, hướng dẫn tương tác vui tươi; chuyên viên makeup & làm tóc phong cách trẻ trung, ngọt ngào.\r\nTrang phục trọn gói: 01 mẫu váy cưới cúp ngực dáng bồng nhẹ thanh thoát cho cô dâu (kèm bó hoa cầm tay đồng điệu) và 01 bộ Suit 3 mảnh tông kem trắng sang trọng cho chú rể.\r\nBối cảnh & Đạo cụ: Set chụp tại studio với rèm lụa rủ mềm mại, cụm hoa pastel nhẹ nhàng cùng đạo cụ pháo giấy (confetti) lấp lánh tạo điểm nhấn sinh động cho khung hình.\r\nHậu kỳ & Bàn giao: Trả toàn bộ file ảnh gốc ngay sau buổi chụp; chỉnh sửa màu sắc trong trẻo, tươi tắn và retouch tự nhiên cho các ảnh được chọn.\r\nCam kết: Thuê trọn gói tại TP. Cần Thơ, ekip hỗ trợ tận tâm xuyên suốt buổi chụp và không phát sinh chi phí ẩn.', 'Bao gồm: Trang phục hiện đại, đạo cụ pháo giấy/hoa tươi, ekip nhiếp ảnh gia và stylist theo sát buổi chụp.', 2400000, 'ngày', 'cuoi4.png', 1, 1),
(41, 'Look 5 - Champagne Toast', 'dich_vu', 'Look 5 – Champagne Toast tái hiện không gian tiệc rượu chúc mừng thân mật, sang trọng và đầy cảm xúc với gam màu vàng champagne ấm áp kết hợp phong cách thời trang cưới hiện đại.   \r\nChi tiết dịch vụ bao gồm:\r\nĐội ngũ thực hiện chuyên nghiệp: Nhiếp ảnh gia chính giàu kinh nghiệm bắt trọn những khoảnh khắc nâng ly rạng rỡ, tự nhiên; chuyên viên makeup & làm tóc theo phong cách sang trọng, cuốn hút.\r\nTrang phục trọn gói: 01 mẫu váy cưới cúp ngực dáng ôm xẻ tà phối ren tinh tế cho cô dâu và 01 bộ Suit tông xám khói kết hợp sơ mi cổ bèo/thắt nơ kiểu quý tộc cho chú rể.\r\nBối cảnh & Đạo cụ: Set chụp tiệc rượu độc quyền tại studio với phông rèm lụa vàng ánh kim, bàn tiệc trang trí hoa Calla Lily (hoa loa kèn trắng), dây ngọc trai cổ điển và đạo cụ ly Champagne sẵn sàng.\r\nHậu kỳ & Bàn giao: Bàn giao toàn bộ ảnh gốc ngay sau buổi chụp; chỉnh sửa màu sắc tone ấm quý phái, retouch da và chi tiết trang phục hoàn hảo cho các ảnh chọn lọc.\r\nCam kết: Thuê trọn gói tại TP. Cần Thơ, ekip hỗ trợ tận tâm xuyên suốt buổi chụp và không phát sinh chi phí ngoài gói.', 'Bao gồm: Bàn tiệc decor sẵn, ly champagne, trang phục dự tiệc/cưới cao cấp và chỉnh màu nghệ thuật.', 2600000, 'ngày', 'cuoi5.png', 1, 1),
(42, 'Look 6 - Luxury Golden', 'dich_vu', 'Look 6 – Luxury Golden là gói chụp cao cấp mang đậm hơi thở yến tiệc hoàng gia lộng lẫy, kết hợp hoàn hảo giữa ánh sáng vàng ấm áp, đèn chùm pha lê kiêu sa và phong thái sang trọng bậc nhất của cặp đôi.\r\nChi tiết dịch vụ bao gồm:\r\nĐội ngũ thực hiện chuyên nghiệp: Nhiếp ảnh gia chính dày dặn kinh nghiệm làm chủ ánh sáng studio cao cấp, hướng dẫn thần thái sang trọng; chuyên viên makeup & làm tóc theo phong cách quý phái, chỉn chu từng chi tiết cho cô dâu – chú rể.\r\nTrang phục trọn gói: Tự chọn 01 thiết kế váy cưới dòng Haute Couture / Luxury đính kết tinh xảo (kèm phụ kiện trang sức đồng bộ) và 01 bộ Suit 3 mảnh tông nâu trầm cổ điển chuẩn phom dáng cho chú rể.\r\nBối cảnh & Đạo cụ: Độc quyền sử dụng set chụp Luxury Golden tại studio với hệ thống đèn chùm pha lê lớn, bàn tiệc hoa trắng cao cấp, nến trang trí và ly rượu Champagne sang trọng.\r\nHậu kỳ & Bàn giao: Bàn giao toàn bộ file ảnh gốc chất lượng cao ngay sau buổi chụp; gói chỉnh sửa hậu kỳ chuyên sâu (cân chỉnh ánh sáng vàng sang trọng, làm mịn da giữ kết cấu tự nhiên và hoàn thiện chi tiết váy cưới) cho các ảnh chọn lọc.\r\nCam kết: Thuê trọn gói tại TP. Cần Thơ, ekip hỗ trợ tận tâm từ khâu thử trang phục đến khi nhận sản phẩm hoàn thiện, cam kết không phát sinh chi phí.', 'Bao gồm: Bối cảnh đèn chùm pha lê, váy cưới đính kết thủ công, makeup chuyên nghiệp.', 3200000, 'ngày', 'cuoi6.png', 1, 1),
(43, 'Look 7 - Spring Blossom', 'dich_vu', 'Look 7 – Spring Blossom mang đến khung cảnh vườn hoa mùa xuân trong trẻo, ngọt ngào và đầy chất thơ, tôn vinh vẻ đẹp thanh thoát của cặp đôi dưới ánh nắng dịu nhẹ.\r\nChi tiết dịch vụ bao gồm:\r\nĐội ngũ thực hiện chuyên nghiệp: Nhiếp ảnh gia chính giàu kinh nghiệm hướng dẫn tạo dáng tự nhiên, lãng mạn; chuyên viên makeup & làm tóc theo phong cách nàng thơ nhẹ nhàng, tôn lên nét đẹp thanh tú cho cô dâu – chú rể.\r\nTrang phục trọn gói: 01 mẫu váy cưới cúp ngực tùng xòe bồng bềnh tinh khôi cho cô dâu và 01 bộ Tuxedo trắng sang trọng phối nơ cổ đen lịch lãm cho chú rể.\r\nBối cảnh & Đạo cụ: Set chụp Spring Blossom tại studio được trang trí cụm hoa tươi mùa xuân tone hồng – trắng pastel mềm mại, ghế sofa cong hiện đại cùng hiệu ứng ánh sáng cửa sổ tự nhiên.\r\nHậu kỳ & Bàn giao: Trả toàn bộ file ảnh gốc ngay sau buổi chụp; chỉnh sửa màu sắc tươi sáng, lãng mạn và retouch da tự nhiên cho các ảnh chọn lọc.\r\nCam kết: Thuê trọn gói tại TP. Cần Thơ, ekip hỗ trợ tận tâm xuyên suốt buổi chụp và không phát sinh chi phí ngoài gói.', 'Bao gồm: Decor hoa tươi theo mùa, 2 bộ trang phục tự chọn, tặng kèm 1 ảnh phóng lớn ép gỗ.', 2700000, 'ngày', 'cuoi7.png', 1, 1),
(44, 'Look 8 - Minimalist White', 'dich_vu', 'Look 8 – Minimalist White kết hợp nét tinh giản, thanh lịch của sắc trắng truyền thống với thần thái thời trang hiện đại, cá tính, tạo nên bộ ảnh cưới mang đậm dấu ấn tạp chí cao cấp.\r\nChi tiết dịch vụ bao gồm:\r\nĐội ngũ thực hiện chuyên nghiệp: Nhiếp ảnh gia chính giàu kinh nghiệm định hình bố cục và góc máy chuẩn phong cách tạp chí; chuyên viên makeup & làm tóc hiện đại, sắc sảo nhưng vẫn giữ nét tự nhiên cho cô dâu – chú rể.\r\nTrang phục trọn gói: 01 mẫu váy cưới trễ vai dáng A thanh lịch kết hợp tay ren mềm mại cho cô dâu và 01 bộ Tuxedo đen phom chuẩn phối nơ cổ lịch lãm cho chú rể.\r\nBối cảnh & Đạo cụ: Set chụp Minimalist White tại studio với rèm trắng tối giản, cụm hoa trang trí phối sắc xanh dịu mát làm điểm nhấn hiện đại cùng bó hoa cưới cầm tay đồng điệu.\r\nHậu kỳ & Bàn giao: Trả toàn bộ file ảnh gốc ngay sau buổi chụp; chỉnh sửa màu sắc tinh tế, cân sáng chuẩn mực và retouch tự nhiên cho các ảnh chọn lọc.\r\nCam kết: Thuê trọn gói tại TP. Cần Thơ, ekip hỗ trợ tận tâm xuyên suốt buổi chụp và không phát sinh chi phí ngoài gói.', 'Bao gồm: Trang phục cô dâu chú rể thiết kế riêng, makeup tone editorial, chụp tại studio với ánh sáng nghệ thuật.', 2900000, 'ngày', 'cuoi8.png', 1, 1),
(45, 'Mẫu 1 - Váy Cưới 1', 'trang_phuc', 'Trang phục cô dâu & chú rể.', NULL, 180000, 'ngày', 'vay1.png', 10, 1),
(46, 'Mẫu 2 - Váy Cưới 2', 'trang_phuc', 'Trang phục cô dâu & chú rể.', NULL, 180000, 'ngày', 'vay2.png', 10, 1),
(47, 'Mẫu 3 - Váy Cưới 3', 'trang_phuc', 'Trang phục cô dâu & chú rể.', NULL, 180000, 'ngày', 'vay3.png', 10, 1),
(48, 'Mẫu 4 - Váy Cưới 4', 'trang_phuc', 'Trang phục cô dâu & chú rể.', NULL, 180000, 'ngày', 'vay4.png', 10, 1),
(49, 'Mẫu 5 - Váy Cưới 5', 'trang_phuc', 'Trang phục cô dâu & chú rể.', NULL, 180000, 'ngày', 'vay5.png', 10, 1),
(50, 'Mẫu 6 - Váy Cưới 6', 'trang_phuc', 'Trang phục cô dâu & chú rể.', NULL, 180000, 'ngày', 'vay6.png', 10, 1),
(51, 'Mẫu 7 - Váy Cưới 7', 'trang_phuc', 'Trang phục cô dâu & chú rể.', NULL, 180000, 'ngày', 'vay7.png', 10, 1),
(52, 'Mẫu 8 - Váy Cưới 8', 'trang_phuc', 'Trang phục cô dâu & chú rể.', NULL, 180000, 'ngày', 'vay8.png', 10, 1),
(53, 'Mẫu 9 - Váy Cưới 9', 'trang_phuc', 'Trang phục cô dâu & chú rể.', NULL, 180000, 'ngày', 'vay9.png', 10, 1),
(54, 'Mẫu 10 - Váy Cưới 10', 'trang_phuc', 'Trang phục cô dâu & chú rể.', NULL, 180000, 'ngày', 'vay10.png', 10, 1),
(55, 'Mẫu 11 - Váy Cưới 11', 'trang_phuc', 'Trang phục cô dâu & chú rể.', NULL, 180000, 'ngày', 'vay11.png', 10, 1),
(56, 'Mẫu 12 - Váy Cưới 12', 'trang_phuc', 'Trang phục cô dâu & chú rể.', NULL, 180000, 'ngày', 'vay12.png', 10, 1),
(57, 'Áo Dài 1 - Tĩnh Mịch Hoa Loa Kèn', 'trang_phuc', 'Áo Dài 1 – Tĩnh Mịch Hoa Loa Kèn mang vẻ đẹp trầm mặc, dịu dàng và đậm chất hoài niệm phương Đông với vách gỗ chạm khắc cổ điển kết hợp sắc trắng thanh khiết của hoa loa kèn.\r\nChi tiết dịch vụ bao gồm:\r\nĐội ngũ thực hiện chuyên nghiệp: Nhiếp ảnh gia chính giàu kinh nghiệm bắt trọn nét dịu dàng, sâu lắng và hướng dẫn tạo dáng tự nhiên; chuyên viên makeup & làm tóc phong cách thanh tú, trang nhã cho khách hàng.\r\nBối cảnh & Đạo cụ: Góc chụp vách gỗ cổ kính, bàn ghế gỗ hoài cổ cùng bình hoa loa kèn trắng đặt trên đôn gỗ dưới ánh sáng tự nhiên tạo chiều sâu nghệ thuật.\r\nHậu kỳ & Bàn giao: Trả file ảnh chất lượng cao sau buổi chụp; chỉnh sửa màu sắc theo tone hoài cổ trầm ấm, cân sáng chuẩn mực và retouch da tự nhiên cho các ảnh chọn lọc.\r\nCam kết: Dịch vụ tại TP. Cần Thơ với ekip hỗ trợ tận tâm từ khâu chọn size, thử trang phục đến khi hoàn thiện sản phẩm, không phát sinh chi phí ẩn.', NULL, 1300000, 'ngày', 'aodai1.png', 1, 1),
(58, 'Áo Dài 2 - Thanh Khí Sen Trắng', 'trang_phuc', 'Áo Dài 2 – Thanh Khí Sen Trắng mang vẻ đẹp thuần khiết, nhã nhặn và thanh thoát qua sắc trắng của tà áo dài lụa mềm mại, dễ dàng biến hóa linh hoạt cho nhiều concept chụp ảnh cặp đôi, lễ gia tiên hoặc ảnh chân dung nghệ thuật.\r\nChi tiết dịch vụ bao gồm:\r\nTrang phục & Phụ kiện trọn gói (Tùy chọn kích cỡ):\r\nNữ (Size S, M, L): 01 bộ áo dài lụa trắng thiết kế thanh lịch, phom dáng nhẹ nhàng, rủ mềm mại theo từng chuyển động.\r\nNam (Size S, M, L, XL, XXL): 01 bộ trang phục nam chuẩn phom dáng, dễ phối hài hòa cùng tông trắng thanh khiết của nữ.\r\nĐội ngũ thực hiện chuyên nghiệp: Nhiếp ảnh gia chính giàu kinh nghiệm bắt trọn biểu cảm tự nhiên, tinh tế và hướng dẫn dáng mềm mại; chuyên viên makeup & làm tóc tạo lớp nền trong trẻo, giữ nét thanh tú suốt buổi chụp.\r\nBối cảnh & Đạo cụ: Không gian sáng nhẹ kết hợp cụm hoa sen/hoa trắng xanh tinh khôi và phụ kiện truyền thống tạo chiều sâu thanh nhã, dễ tùy biến theo nhiều phong cách.\r\nHậu kỳ & Bàn giao: Bàn giao file ảnh chất lượng cao sau buổi chụp; chỉnh sửa màu sắc theo tone thanh khiết, nhẹ nhàng, cân sáng chuẩn xác và retouch da tự nhiên cho các ảnh chọn lọc.\r\nCam kết: Dịch vụ tại TP. Cần Thơ với ekip hỗ trợ tận tâm từ khâu chọn size, thử trang phục đến khi hoàn thiện sản phẩm.', NULL, 2000000, 'ngày', 'aodai2.png', 1, 1),
(59, 'Áo Dài 3 - Duyên Xanh Bên Quạt', 'trang_phuc', 'Áo Dài 3 – Duyên Xanh Bên Quạt mang sắc xanh dịu mát, tươi tắn và tràn đầy sức sống, tôn lên vẻ trẻ trung, rạng rỡ của cặp đôi trong các buổi chụp ảnh kỷ niệm, lễ gia tiên hoặc concept truyền thống hiện đại.\r\nChi tiết dịch vụ bao gồm:\r\nTrang phục & Phụ kiện trọn gói (Tùy chọn kích cỡ):\r\nNữ (Size S, M, L): 01 bộ áo dài tông xanh nhẹ nhàng điểm họa tiết hoa lá tinh tế, tôn dáng thanh thoát, đi kèm quạt xếp tay duyên dáng.\r\nNam (Size S, M, L, XL, XXL): 01 bộ trang phục nam tông xanh lục bảo nổi bật với họa tiết thêu sắc nét, chuẩn phom dáng, hài hòa cùng trang phục nữ.\r\nĐội ngũ thực hiện chuyên nghiệp: Nhiếp ảnh gia chính giàu kinh nghiệm bắt trọn những khoảnh khắc tương tác tự nhiên, tươi tắn và hướng dẫn tạo dáng linh hoạt; chuyên viên makeup & làm tóc tạo kiểu nhẹ nhàng, giữ nét rạng rỡ suốt buổi chụp.\r\nBối cảnh & Đạo cụ: Góc chụp nhẹ nhàng với tông nền dịu mắt, bàn gỗ cổ điển và bình hoa trang trí tinh tế tạo nên khung hình hài hòa, nổi bật chủ thể.\r\nHậu kỳ & Bàn giao: Bàn giao file ảnh chất lượng cao sau buổi chụp; chỉnh sửa màu sắc theo tone tươi sáng, trong trẻo, cân sáng chuẩn xác và retouch da tự nhiên cho các ảnh chọn lọc.\r\nCam kết: Dịch vụ tại TP. Cần Thơ với ekip hỗ trợ tận tâm từ khâu chọn size, thử trang phục đến khi hoàn thiện sản phẩm.', NULL, 2300000, 'ngày', 'aodai3.png', 1, 1),
(60, 'Áo Dài 4 - Sắc Hồng Gia Tiên', 'trang_phuc', 'Áo Dài 4 – Sắc Hồng Gia Tiên mang sắc hồng sen dịu dàng, ấm áp cùng họa tiết hoa sen thêu tinh xảo, gợi nét đẹp truyền thống Việt Nam trang trọng và giàu ý nghĩa cho lễ gia tiên, chụp ảnh cưới truyền thống hoặc ảnh kỷ niệm cặp đôi.\r\nChi tiết dịch vụ bao gồm:\r\nTrang phục & Phụ kiện trọn gói (Tùy chọn kích cỡ):\r\nNữ (Size S, M, L): 01 bộ áo dài tông hồng sen thêu hoa sen tinh tế, phom dáng duyên dáng, đi kèm mấn đội đầu đồng màu và quạt tay trang nhã.\r\nNam (Size S, M, L, XL, XXL): 01 bộ áo dài nam đồng bộ tông hồng sen với họa tiết hoa sen hài hòa, chuẩn phom dáng, kèm khăn đóng truyền thống.\r\nĐội ngũ thực hiện chuyên nghiệp: Nhiếp ảnh gia chính giàu kinh nghiệm bắt trọn những khoảnh khắc trang nhã, tình cảm và hướng dẫn dáng chuẩn mực; chuyên viên makeup & làm tóc tạo lớp nền mịn màng, tôn nét dịu dàng suốt buổi chụp.\r\nBối cảnh & Đạo cụ: Không gian nội thất truyền thống với bộ tranh cổ điển phía sau, đôn gỗ chạm khắc và bình hoa sen nở rộ tạo chiều sâu ấm áp, đậm chất Việt.\r\nHậu kỳ & Bàn giao: Bàn giao file ảnh chất lượng cao sau buổi chụp; chỉnh sửa màu sắc theo tone ấm áp, hài hòa, cân sáng chuẩn xác và retouch da tự nhiên cho các ảnh chọn lọc.\r\nCam kết: Dịch vụ tại TP. Cần Thơ với ekip hỗ trợ tận tâm từ khâu chọn size, thử trang phục đến khi hoàn thiện sản phẩm.', NULL, 2200000, 'ngày', 'aodai4.png', 1, 1),
(61, 'Áo Dài 5 - Nàng Xuân Cổng Cổ', 'trang_phuc', 'Áo Dài 5 – Nàng Xuân Cổng Cổ gợi nét đẹp dịu dàng, thơ mộng như sắc xuân ghé thăm bên khung cổng cổ rêu phong, mang lại cảm giác vừa hoài cổ vừa tươi mới cho bộ ảnh kỷ niệm, lễ gia tiên hoặc concept nghệ thuật.\r\nChi tiết dịch vụ bao gồm:\r\nTrang phục & Phụ kiện trọn gói (Tùy chọn kích cỡ):\r\nNữ (Size S, M, L): 01 bộ trang phục truyền thống tông hồng phấn mềm mại, phom dáng thướt tha, đi kèm nón quai thao đính hoa nghệ thuật và dải lụa duyên dáng.\r\nNam (Size S, M, L, XL, XXL): 01 bộ trang phục nam đồng điệu tông màu với nữ, chuẩn phom dáng, hài hòa cả khi chụp đơn lẫn chụp cặp đôi.\r\nĐội ngũ thực hiện chuyên nghiệp: Nhiếp ảnh gia chính giàu kinh nghiệm tận dụng ánh sáng tự nhiên và góc máy chiều sâu tại cổng cổ, hướng dẫn biểu cảm tự nhiên, dịu dàng; chuyên viên makeup & làm tóc tạo lớp nền trong trẻo, giữ nét rạng rỡ suốt buổi chụp.\r\nBối cảnh & Đạo cụ: Khung cổng vòm cổ kính, mảng tường rêu phong nhuốm màu thời gian cùng tán cây xanh và phụ kiện nón hoa tạo nên tổng thể hài hòa, giàu chất thơ.\r\nHậu kỳ & Bàn giao: Bàn giao file ảnh chất lượng cao sau buổi chụp; chỉnh sửa màu sắc theo tone dịu nhẹ, hài hòa, cân sáng chuẩn mực và retouch da tự nhiên cho các ảnh chọn lọc.\r\nCam kết: Dịch vụ tại TP. Cần Thơ với ekip hỗ trợ tận tâm từ khâu chọn size, thử trang phục đến khi hoàn thiện sản phẩm.', NULL, 2600000, 'ngày', 'aodai5.png', 1, 1),
(62, 'Áo Dài 6 - Khúc Cầm Nón Hoa', 'trang_phuc', 'Áo Dài 6 – Khúc Cầm Nón Hoa mang sắc xanh cốm pastel dịu mắt kết hợp nét nữ tính, thơ mộng bên bậc thang đá cổ kính và đạo cụ đàn nguyệt, nón hoa tinh tế, rất hợp cho chụp ảnh chân dung nghệ thuật, concept cổ phong nhẹ nhàng hoặc ảnh đôi tại studio và ngoại cảnh.\r\nChi tiết dịch vụ bao gồm:\r\nTrang phục & Phụ kiện trọn gói (Tùy chọn kích cỡ):\r\nNữ (Size S, M, L): 01 bộ trang phục/áo dài tông xanh cốm pastel thêu hoa văn tinh tế phối tà/váy trắng thướt tha, đi kèm nón quai thao đính hoa và đạo cụ nhạc cụ truyền thống.\r\nNam (Size S, M, L, XL, XXL): 01 bộ trang phục nam đồng điệu tông màu và phong cách, chuẩn phom dáng, dễ phối hợp trong mọi khung hình.\r\nĐội ngũ thực hiện chuyên nghiệp: Nhiếp ảnh gia chính giàu kinh nghiệm bắt trọn thần thái dịu dàng, duyên dáng và hướng dẫn dáng mềm mại; chuyên viên makeup & làm tóc tạo kiểu thanh tú, giữ lớp nền tươi tắn suốt buổi chụp.\r\nBối cảnh & Đạo cụ: Bậc thang đá cổ điển, mảng tường gỗ trầm ấm, dải voan bay nhẹ cùng nón hoa và đàn nguyệt tạo nên tổng thể giàu tính nghệ thuật.\r\nHậu kỳ & Bàn giao: Bàn giao file ảnh chất lượng cao sau buổi chụp; chỉnh sửa màu sắc theo tone pastel dịu nhẹ, trong trẻo, cân sáng chuẩn xác và retouch da tự nhiên cho các ảnh chọn lọc.\r\nCam kết: Dịch vụ tại TP. Cần Thơ với ekip hỗ trợ tận tâm từ khâu chọn size, thử trang phục đến khi hoàn thiện sản phẩm.', NULL, 1500000, 'ngày', 'aodai6.png', 1, 1),
(63, 'Áo Dài 7 - Mộng Sen Voan Trắng', 'trang_phuc', 'Áo Dài 7 – Mộng Sen Voan Trắng gợi nét đẹp tinh khôi, mộng mơ và quý phái qua sắc trắng trang nhã hòa quyện cùng lớp voan mỏng bay nhẹ và sắc hoa sen dịu dàng, rất phù hợp cho các bộ ảnh nghệ thuật, chân dung nàng thơ hoặc ảnh kỷ niệm mang hơi thở truyền thống.\r\nChi tiết dịch vụ bao gồm:\r\nTrang phục & Phụ kiện trọn gói (Tùy chọn kích cỡ):\r\nNữ (Size S, M, L): 01 bộ trang phục/áo dài tông trắng thanh thoát, phom dáng dịu dàng, đi kèm khăn/mạng voan mỏng nhẹ, phụ kiện hoa sen đội đầu và hoa sen đạo cụ.\r\nNam (Size S, M, L, XL, XXL): 01 bộ trang phục nam đồng điệu tông màu và tinh thần concept, chuẩn phom dáng, dễ phối hợp trong mọi khung hình.\r\nĐội ngũ thực hiện chuyên nghiệp: Nhiếp ảnh gia chính giàu kinh nghiệm bắt trọn thần thái mộng mơ, uyển chuyển và tận dụng hiệu ứng ánh sáng, chuyển động của voan; chuyên viên makeup & làm tóc tạo lớp nền trong trẻo, giữ vẻ thanh tú suốt buổi chụp.\r\nBối cảnh & Đạo cụ: Không gian kiến trúc mái ngói hoài cổ, bậc đá sát mặt nước cùng bình hoa sen và phụ kiện hoa sen tạo nên tổng thể thơ mộng, đậm chất nghệ thuật.\r\nHậu kỳ & Bàn giao: Bàn giao file ảnh chất lượng cao sau buổi chụp; chỉnh sửa màu sắc theo tone trong trẻo, hài hòa, cân sáng chuẩn mực và retouch da tự nhiên cho các ảnh chọn lọc.\r\nCam kết: Dịch vụ tại TP. Cần Thơ với ekip hỗ trợ tận tâm từ khâu chọn size, thử trang phục đến khi hoàn thiện sản phẩm.', NULL, 2400000, 'ngày', 'aodai7.png', 1, 1),
(64, 'Áo Dài 8 - Phu Thê Son Sắt', 'trang_phuc', 'Áo Dài 8 – Phu Thê Son Sắt tôn vinh vẻ đẹp gắn kết, thủy chung và trang trọng qua sự hòa quyện giữa sắc đỏ son đằm thắm của nữ cùng sắc xanh đen trầm ổn của nam giữa không gian kiến trúc cổ điển, rất phù hợp cho bộ ảnh kỷ niệm, lễ gia tiên hoặc concept vintage phố cổ.\r\nChi tiết dịch vụ bao gồm:\r\nTrang phục & Phụ kiện trọn gói (Tùy chọn kích cỡ):\r\nNữ (Size S, M, L): 01 bộ trang phục/áo dài tông đỏ trầm ấm, phom dáng cổ điển đằm thắm, đi kèm quạt xếp tay duyên dáng.\r\nNam (Size S, M, L, XL, XXL): 01 bộ trang phục nam tông xanh đen/than trang nhã, chuẩn phom dáng, tạo sự tương phản hài hòa và tôn nét nam tính bên trang phục nữ.\r\nĐội ngũ thực hiện chuyên nghiệp: Nhiếp ảnh gia chính giàu kinh nghiệm bắt trọn những ánh nhìn, cử chỉ đồng điệu của cặp đôi và hướng dẫn dáng cổ điển tinh tế; chuyên viên makeup & làm tóc tạo lớp nền mịn màng, giữ nét rạng rỡ, hài hòa suốt buổi chụp.\r\nBối cảnh & Đạo cụ: Vách gỗ chạm khắc hoa văn cổ truyền, khung cửa vòm trang trí cùng bàn gỗ và bình hoa sắc đỏ tạo nên chiều sâu ấm áp, đậm chất hoài niệm.\r\nHậu kỳ & Bàn giao: Bàn giao file ảnh chất lượng cao sau buổi chụp; chỉnh sửa màu sắc theo tone cổ điển trầm ấm, cân sáng chuẩn xác và retouch da tự nhiên cho các ảnh chọn lọc.\r\nCam kết: Dịch vụ tại TP. Cần Thơ với ekip hỗ trợ tận tâm từ khâu chọn size, thử trang phục đến khi hoàn thiện sản phẩm.', NULL, 3000000, 'ngày', 'aodai8.png', 1, 1),
(69, 'Mẫu Áo Dài 1 - Gấm Đỏ Hoàng Gia', 'trang_phuc', 'Áo dài gấm đỏ sang trọng phù hợp lễ ăn hỏi và chụp ảnh cưới truyền thống.', NULL, 220000, 'ngày', 'ao1.png', 10, 1),
(70, 'Mẫu Áo Dài 2 - Lụa Trắng Thanh Lịch', 'trang_phuc', 'Áo dài lụa trắng tinh khôi, nhẹ nhàng, dễ phối hợp nhiều concept.', NULL, 200000, 'ngày', 'ao2.png', 10, 1),
(71, 'Mẫu Áo Dài 3 - Cổ Yếm Cách Tân', 'trang_phuc', 'Thiết kế áo dài cách tân cổ yếm trẻ trung, tôn dáng và nổi bật.', NULL, 210000, 'ngày', 'ao3.png', 10, 1),
(72, 'Mẫu Áo Dài 4 - Thêu Hoa Sen', 'trang_phuc', 'Áo dài họa tiết hoa sen thêu tinh xảo mang nét đẹp truyền thống Việt Nam.', NULL, 220000, 'ngày', 'ao4.png', 10, 1),
(73, 'Mẫu Áo Dài 5 - Cặp Đôi Gia Tiên', 'trang_phuc', 'Set áo dài đồng điệu dành cho cặp đôi chụp ảnh lễ gia tiên và kỷ niệm.', NULL, 260000, 'ngày', 'ao5.png', 10, 1),
(74, 'Mẫu Áo Dài 6 - Pastel Dịu Dàng', 'trang_phuc', 'Tông màu pastel ngọt ngào, nữ tính, phù hợp chụp studio và ngoại cảnh.', NULL, 200000, 'ngày', 'ao6.png', 10, 1),
(75, 'Mẫu Áo Dài 7 - Nhung Sang Trọng', 'trang_phuc', 'Chất liệu nhung cao cấp, lên ảnh đằm thắm và quý phái.', NULL, 240000, 'ngày', 'ao7.png', 10, 1),
(76, 'Mẫu Áo Dài 8 - Nàng Thơ Phố Cổ', 'trang_phuc', 'Phong cách áo dài cổ điển nhẹ nhàng, hợp concept phố cổ và vintage.', NULL, 210000, 'ngày', 'ao8.png', 10, 1),
(77, 'Mẫu Áo Dài 9 - Ren Hoa Tinh Xảo', 'trang_phuc', 'Phối ren hoa thanh thoát, tạo điểm nhấn mềm mại và duyên dáng.', NULL, 230000, 'ngày', 'ao9.png', 10, 1),
(78, 'Mẫu Áo Dài 10 - Tơ Tằm Ánh Kim', 'trang_phuc', 'Chất liệu tơ tằm bắt sáng nhẹ, sang trọng cho tiệc cưới và lễ hỏi.', NULL, 250000, 'ngày', 'ao10.png', 10, 1),
(79, 'Mẫu Áo Dài 11 - Ngọc Trai Thanh Tú', 'trang_phuc', 'Đính kết ngọc trai tinh tế, tôn nét dịu dàng của cô dâu.', NULL, 240000, 'ngày', 'ao11.png', 10, 1),
(80, 'Mẫu Áo Dài 12 - Hoàng Hôn Hiện Đại', 'trang_phuc', 'Form áo dài cách tân hiện đại, dễ di chuyển khi chụp ngoại cảnh.', NULL, 220000, 'ngày', 'ao12.png', 10, 1),
(81, 'Hanbok 1 - Hỷ Phục Gấm Trắng', 'trang_phuc', 'Hanbok cặp đôi trắng kem thêu họa tiết bạc trang nhã trong studio.', NULL, 1200000, 'ngày', 'phuc1.png', 10, 1),
(82, 'Mẫu Hanbok 2 - Ánh Trăng Thuần Khiết', 'trang_phuc', 'Hanbok trắng voan kết hợp vương miện và tua rua tinh tế trên nền tối.', NULL, 1200000, 'ngày', 'phuc2.png', 10, 1),
(83, 'Hanbok 3 - Tím Mộng Nàng Thơ', 'trang_phuc', 'Hanbok cặp đôi sắc hồng phấn và tím nhạt dịu dàng, thanh lịch.', NULL, 1200000, 'ngày', 'phuc3.png', 10, 1),
(84, 'Mẫu Hanbok 4 - Sương Mai Thanh Tân', 'trang_phuc', 'Hanbok cặp đôi trắng - xanh pastel nhẹ nhàng, tươi sáng.', NULL, 1200000, 'ngày', 'phuc4.png', 10, 1),
(85, 'Mẫu Hanbok 5 - Đào Phai Giao Duyên', 'trang_phuc', 'Hanbok cặp đôi hồng phấn kem nhạt bên bình hoa mùa xuân.', NULL, 1200000, 'ngày', 'phuc5.png', 10, 1),
(86, 'Mẫu Hanbok 6 - Xanh Lam Lưu Luyến', 'trang_phuc', 'Hanbok cặp đôi xanh lam thêu bạc thanh thoát cùng nhành hoa xanh.', NULL, 1200000, 'ngày', 'phuc6.png', 10, 1),
(87, 'Mẫu Hanbok 7 - Họa Tiết Thủy Mặc', 'trang_phuc', 'Hanbok xanh khói hoa văn cổ điển trên nền tranh hoa mẫu đơn.', NULL, 1200000, 'ngày', 'phuc7.png', 10, 1),
(88, 'Mẫu Hanbok 8 - Khổng Tước Hạc Tiên', 'trang_phuc', 'Hanbok cặp đôi họa tiết chim công và hạc sang trọng, đậm nét cổ phong.', NULL, 1200000, 'ngày', 'phuc8.png', 10, 1),
(89, 'Mẫu Hanbok 9 - Sơn Thủy Hữu Tình', 'trang_phuc', 'Hanbok cặp đôi thêu hoa hồng pastel giữa núi đồi xanh mát.', NULL, 1200000, 'ngày', 'phuc9.png', 10, 1),
(90, 'Mẫu Hanbok 10 - Dạ Khúc Huyền Bí', 'trang_phuc', 'Hanbok cặp đôi sắc xám khói và hồng ngọc trai nổi bật trên nền đen studio.', NULL, 1200000, 'ngày', 'phuc10.png', 10, 1),
(91, 'Mẫu Hanbok 11 - Nắng Mai Kiến Trúc', 'trang_phuc', 'Hanbok hồng phấn tay bồng và áo choàng kem thanh thoát bên cầu thang cong trắng.', NULL, 1200000, 'ngày', 'phuc11.png', 10, 1),
(92, 'Mẫu Hanbok 12 - Giao Thoa Lịch Lãm', 'trang_phuc', 'Sự kết hợp độc đáo giữa Hanbok cổ truyền và vest tuxedo đen sang trọng.', NULL, 1200000, 'ngày', 'phuc12.png', 10, 1),
(93, 'Hanbok 1 - Palace Corridor', 'goi_chup', 'Hanbok 1 – Palace Corridor tái hiện vẻ đẹp trang trọng, cổ điển của văn hóa hoàng gia Hàn Quốc giữa không gian hành lang cung điện truyền thống đầy chiều sâu và nghệ thuật.\r\nChi tiết dịch vụ bao gồm:\r\nĐội ngũ thực hiện chuyên nghiệp: Nhiếp ảnh gia chính giàu kinh nghiệm căn chỉnh bố cục đối xứng chuẩn điện ảnh cổ trang; chuyên viên makeup & tạo kiểu tóc truyền thống Hàn Quốc tỉ mỉ cho cả cặp đôi.\r\nBối cảnh & Ánh sáng: Bối cảnh hành lang cung điện cổ kính với họa tiết kiến trúc truyền thống đặc trưng, tận dụng ánh sáng tự nhiên tạo hiệu ứng chiều sâu sang trọng.\r\nHậu kỳ & Bàn giao: Bàn giao toàn bộ file ảnh gốc ngay sau buổi chụp; chỉnh sửa màu sắc theo tone phim cổ trang Hàn Quốc trầm ấm, retouch da tự nhiên cho các ảnh chọn lọc.\r\nCam kết: Thuê trang phục & gói chụp trọn gói tại TP. Cần Thơ, ekip hỗ trợ tận tâm từ khâu chọn size, mặc trang phục đến khi hoàn thiện sản phẩm.', NULL, 3500000, 'ngày', 'han1.png', 1, 1),
(94, 'Hanbok 2 - Traditional Hanok', 'goi_chup', 'Hanbok 2 – Traditional Hanok mang đến vẻ đẹp thanh lịch, bình yên và đậm chất thơ của văn hóa xứ Hàn với điểm nhấn kiến trúc nhà cổ Hanok mái ngói cong uy nghi dưới nền trời xanh.\r\nChi tiết dịch vụ bao gồm:\r\nĐội ngũ thực hiện chuyên nghiệp: Nhiếp ảnh gia chính giàu kinh nghiệm lấy trọn góc rộng kiến trúc nhà cổ kết hợp thần thái tự nhiên của cặp đôi; chuyên viên makeup & làm tóc phong cách cổ trang nhẹ nhàng, tinh tế.\r\nBối cảnh & Ánh sáng: Bối cảnh kiến trúc nhà cổ truyền thống Hanok kết hợp mảng xanh thiên nhiên thoáng đãng, tận dụng ánh sáng tự nhiên tạo nên những khung hình sống động, chân thực.\r\nHậu kỳ & Bàn giao: Bàn giao toàn bộ file ảnh gốc ngay sau buổi chụp; chỉnh sửa màu sắc theo tone phim Hàn Quốc trong trẻo, hài hòa và retouch da tự nhiên cho các ảnh chọn lọc.\r\nCam kết: Thuê trang phục & gói chụp trọn gói tại TP. Cần Thơ, ekip hỗ trợ tận tâm từ khâu chọn size, hướng dẫn mặc trang phục đến khi hoàn thiện sản phẩm.', NULL, 3500000, 'ngày', 'han2.png', 1, 1),
(95, 'Hanbok 3 - Cherry Blossom Palace', 'goi_chup', 'Hanbok 3 – Cherry Blossom Palace mang đến khung cảnh cổ trang lãng mạn, nên thơ bậc nhất với sắc hoa anh đào nở rộ trước cung điện uy nghi, kết hợp hài hòa giữa gam màu hồng phấn ngọt ngào và xanh ngọc thanh nhã.\r\nChi tiết dịch vụ bao gồm:\r\nĐội ngũ thực hiện chuyên nghiệp: Nhiếp ảnh gia chính giàu kinh nghiệm làm chủ góc máy nghệ thuật và ánh sáng tự nhiên, bắt trọn những khoảnh khắc tương tác tình tứ, tự nhiên; chuyên viên makeup & tạo kiểu tóc cổ trang Hàn Quốc tỉ mỉ, thanh thoát.\r\nBối cảnh & Ánh sáng: Bối cảnh cung điện hoàng gia cổ kính với điểm nhấn tán hoa anh đào mùa xuân rực rỡ, tận dụng ánh sáng tự nhiên tạo hiệu ứng màu sắc ngọt ngào, đậm chất điện ảnh.\r\nHậu kỳ & Bàn giao: Bàn giao toàn bộ file ảnh gốc ngay sau buổi chụp; chỉnh sửa màu sắc theo tone phim lãng mạn Hàn Quốc, retouch da tự nhiên cho các ảnh chọn lọc.\r\nCam kết: Thuê trang phục & gói chụp trọn gói tại TP. Cần Thơ, ekip hỗ trợ tận tâm từ khâu chọn size, mặc trang phục đến khi hoàn thiện sản phẩm.', NULL, 3500000, 'ngày', 'han3.png', 1, 1),
(96, 'Hanbok 4 - Winter Snow', 'goi_chup', 'Hanbok 4 – Winter Snow mang đến khung cảnh cổ trang đầy chất thơ và quyền quý giữa không gian cung điện mùa đông tuyết rơi, tôn lên sắc đỏ thẫm hoàng gia nổi bật dưới tán ô đỏ cổ điển.\r\nChi tiết dịch vụ bao gồm:\r\nĐội ngũ thực hiện chuyên nghiệp: Nhiếp ảnh gia chính giàu kinh nghiệm làm chủ ánh sáng và hiệu ứng tuyết rơi, bắt trọn những khoảnh khắc tương tác sâu lắng, đậm chất điện ảnh; chuyên viên makeup & tạo kiểu tóc cổ trang Hàn Quốc sắc sảo, sang trọng.\r\nBối cảnh & Đạo cụ: Bối cảnh kiến trúc cung điện cổ kính phủ tuyết trắng lãng mạn, đi kèm đạo cụ ô truyền thống màu đỏ (Jongiu-san) tạo điểm nhấn thị giác mạnh mẽ và ấn tượng.\r\nHậu kỳ & Bàn giao: Bàn giao toàn bộ file ảnh gốc ngay sau buổi chụp; chỉnh sửa màu sắc theo tone phim cổ trang Hàn Quốc trầm ấm, retouch da tự nhiên và hoàn thiện hiệu ứng ánh sáng cho các ảnh chọn lọc.\r\nCam kết: Thuê trang phục & gói chụp trọn gói tại TP. Cần Thơ, ekip hỗ trợ tận tâm từ khâu chọn size, hướng dẫn mặc trang phục đến khi hoàn thiện sản phẩm.', NULL, 3500000, 'ngày', 'han4.png', 1, 1),
(97, 'Hanbok 5 - Autumn Village', 'goi_chup', 'Hanbok 5 – Autumn Village mang đến khung cảnh làng cổ Hàn Quốc bình yên, hoài niệm dưới ánh nắng mùa thu dịu nhẹ, tôn vinh nét đẹp thanh tao, nhã nhặn của cặp đôi qua gam màu xám – trắng tinh tế.\r\nChi tiết dịch vụ bao gồm:\r\nĐội ngũ thực hiện chuyên nghiệp: Nhiếp ảnh gia chính giàu kinh nghiệm tận dụng ánh sáng tự nhiên và góc máy chiều sâu làng cổ, bắt trọn từng ánh nhìn tình tứ; chuyên viên makeup & tạo kiểu tóc cổ trang Hàn Quốc nhẹ nhàng, tự nhiên.\r\nBối cảnh & Ánh sáng: Bối cảnh kiến trúc làng cổ truyền thống với bờ tường đá, mái ngói cổ kính và hàng cây mùa thu tạo nên không gian nghệ thuật trầm lắng, đậm chất điện ảnh.\r\nHậu kỳ & Bàn giao: Bàn giao toàn bộ file ảnh gốc ngay sau buổi chụp; chỉnh sửa màu sắc theo tone phim mùa thu Hàn Quốc ấm áp, retouch da tự nhiên cho các ảnh chọn lọc.\r\nCam kết: Thuê trang phục & gói chụp trọn gói tại TP. Cần Thơ, ekip hỗ trợ tận tâm từ khâu chọn size, hướng dẫn mặc trang phục đến khi hoàn thiện sản phẩm.', NULL, 3500000, 'ngày', 'han5.png', 1, 1),
(98, 'Hanbok 6 - Royal Pavilion', 'goi_chup', 'Hanbok 6 – Royal Pavilion tái hiện vẻ đẹp thanh thoát, trang trọng của lễ cưới hoàng gia Hàn Quốc dưới mái hiên lầu các cổ kính, ghi lại khoảnh khắc cặp đôi nắm tay nhau đầy tự nhiên và bay bổng.\r\nChi tiết dịch vụ bao gồm:\r\nĐội ngũ thực hiện chuyên nghiệp: Nhiếp ảnh gia chính giàu kinh nghiệm bắt trọn những bước đi tự nhiên và độ bồng bềnh của tà áo lụa; chuyên viên makeup & tạo kiểu tóc cổ trang Hàn Quốc tỉ mỉ, thanh tú.\r\nBối cảnh & Ánh sáng: Bối cảnh hiên lầu các cung điện với trần gỗ chạm trổ hoa văn truyền thống rực rỡ kết hợp ánh sáng tự nhiên dịu nhẹ tạo chiều sâu nghệ thuật.\r\nHậu kỳ & Bàn giao: Bàn giao toàn bộ file ảnh gốc ngay sau buổi chụp; chỉnh sửa màu sắc theo tone phim cổ trang Hàn Quốc tươi sáng, retouch da tự nhiên cho các ảnh chọn lọc.\r\nCam kết: Thuê trang phục & gói chụp trọn gói tại TP. Cần Thơ, ekip hỗ trợ tận tâm từ khâu chọn size, hướng dẫn mặc lễ phục đến khi hoàn thiện sản phẩm.', NULL, 3500000, 'ngày', 'han6.png', 1, 1),
(99, 'Hanbok 7 - Traditional Wedding Gate', 'goi_chup', 'Hanbok 7 – Traditional Wedding Gate tái hiện trọn vẹn không khí nghi lễ hôn nhân truyền thống Hàn Quốc trang trọng và rực rỡ, nổi bật với sự kết hợp màu sắc cam đỏ – xanh đậm trước khung cổng gỗ mái ngói cổ kính.\r\nChi tiết dịch vụ bao gồm:\r\nĐội ngũ thực hiện chuyên nghiệp: Nhiếp ảnh gia chính giàu kinh nghiệm làm chủ ánh sáng nắng tự nhiên, bắt trọn những khoảnh khắc tương tác rạng rỡ và tự nhiên của cặp đôi; chuyên viên makeup & tạo kiểu tóc cổ trang Hàn Quốc chuẩn mực, sắc nét.\r\nBối cảnh & Ánh sáng: Bối cảnh cổng gỗ truyền thống với mái ngói âm dương cổ kính kết hợp ánh nắng tự nhiên tạo nên khung hình sống động, trang trọng và giàu tính văn hóa.\r\nHậu kỳ & Bàn giao: Bàn giao toàn bộ file ảnh gốc ngay sau buổi chụp; chỉnh sửa màu sắc rực rỡ, hài hòa chuẩn phong cách ảnh cưới Hàn Quốc, retouch da tự nhiên cho các ảnh chọn lọc.\r\nCam kết: Thuê trang phục & gói chụp trọn gói tại TP. Cần Thơ, ekip hỗ trợ tận tâm từ khâu chọn size, hướng dẫn mặc lễ phục cưới truyền thống đến khi hoàn thiện sản phẩm.', NULL, 3500000, 'ngày', 'han7.png', 1, 1),
(100, 'Hanbok 8 - Outdoor Garden', 'goi_chup', 'Hanbok 8 – Outdoor Garden mang đến hơi thở hiện đại pha lẫn nét cổ điển quý phái khi đưa lễ phục truyền thống Hàn Quốc hòa quyện vào không gian tiệc cưới sân vườn ngoài trời xanh mát và lãng mạn.\r\nChi tiết dịch vụ bao gồm:\r\nĐội ngũ thực hiện chuyên nghiệp: Nhiếp ảnh gia chính giàu kinh nghiệm tận dụng ánh sáng tự nhiên và hiệu ứng xóa phông nghệ thuật ngoài trời, bắt trọn ánh nhìn tình cảm, tự nhiên; chuyên viên makeup & tạo kiểu tóc cổ trang Hàn Quốc thanh thoát, giữ lớp nền bền đẹp suốt buổi chụp.\r\nBối cảnh & Ánh sáng: Bối cảnh sân vườn ngoài trời thoáng đãng với thảm cỏ xanh, cụm hoa trang trí tiệc cưới tinh tế và ánh nắng tự nhiên dịu nhẹ tạo nên khung hình ấm áp, giàu cảm xúc.\r\nHậu kỳ & Bàn giao: Bàn giao toàn bộ file ảnh gốc ngay sau buổi chụp; chỉnh sửa màu sắc theo tone phim Hàn Quốc trong trẻo, sang trọng và retouch da tự nhiên cho các ảnh chọn lọc.\r\nCam kết: Thuê trang phục & gói chụp trọn gói tại TP. Cần Thơ, ekip hỗ trợ tận tâm từ khâu chọn size, hướng dẫn mặc lễ phục đến khi hoàn thiện sản phẩm.', NULL, 3500000, 'ngày', 'han8.png', 1, 1);

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `dichvu_kichco`
--

CREATE TABLE `dichvu_kichco` (
  `DVK_Ma` int(11) NOT NULL,
  `DV_Ma` int(11) NOT NULL,
  `DVK_Ten` varchar(20) NOT NULL,
  `DVK_SoLuong` int(11) NOT NULL DEFAULT 0,
  `DVK_DangHoatDong` tinyint(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_vietnamese_ci;

--
-- Đang đổ dữ liệu cho bảng `dichvu_kichco`
--

INSERT INTO `dichvu_kichco` (`DVK_Ma`, `DV_Ma`, `DVK_Ten`, `DVK_SoLuong`, `DVK_DangHoatDong`) VALUES
(1, 17, 'S', 10, 1),
(2, 18, 'S', 10, 1),
(3, 19, 'S', 10, 1),
(4, 20, 'S', 10, 1),
(5, 21, 'S', 10, 1),
(6, 22, 'S', 10, 1),
(7, 23, 'S', 10, 1),
(8, 24, 'S', 10, 1),
(9, 17, 'M', 10, 1),
(10, 18, 'M', 10, 1),
(11, 19, 'M', 10, 1),
(12, 20, 'M', 10, 1),
(13, 21, 'M', 10, 1),
(14, 22, 'M', 10, 1),
(15, 23, 'M', 10, 1),
(16, 24, 'M', 10, 1),
(17, 17, 'L', 10, 1),
(18, 18, 'L', 10, 1),
(19, 19, 'L', 10, 1),
(20, 20, 'L', 10, 1),
(21, 21, 'L', 10, 1),
(22, 22, 'L', 10, 1),
(23, 23, 'L', 10, 1),
(24, 24, 'L', 10, 1),
(25, 57, 'S', 10, 1),
(26, 57, 'M', 10, 1),
(27, 57, 'L', 10, 1),
(28, 58, 'S', 10, 1),
(29, 58, 'M', 10, 1),
(30, 58, 'L', 10, 1),
(31, 59, 'S', 10, 1),
(32, 59, 'M', 10, 1),
(33, 59, 'L', 10, 1),
(34, 60, 'S', 10, 1),
(35, 60, 'M', 10, 1),
(36, 60, 'L', 10, 1),
(37, 61, 'S', 10, 1),
(38, 61, 'M', 10, 1),
(39, 61, 'L', 10, 1),
(40, 62, 'S', 10, 1),
(41, 62, 'M', 10, 1),
(42, 62, 'L', 10, 1),
(43, 63, 'S', 10, 1),
(44, 63, 'M', 10, 1),
(45, 63, 'L', 10, 1),
(46, 64, 'S', 10, 1),
(47, 64, 'M', 10, 1),
(48, 64, 'L', 10, 1),
(49, 71, 'S', 10, 1),
(50, 71, 'M', 10, 1),
(51, 71, 'L', 10, 1),
(52, 72, 'S', 10, 1),
(53, 72, 'M', 10, 1),
(54, 72, 'L', 10, 1),
(55, 73, 'S', 10, 1),
(56, 73, 'M', 10, 1),
(57, 73, 'L', 10, 1),
(58, 74, 'S', 10, 1),
(59, 74, 'M', 10, 1),
(60, 74, 'L', 10, 1),
(61, 75, 'S', 10, 1),
(62, 75, 'M', 10, 1),
(63, 75, 'L', 10, 1),
(64, 76, 'S', 10, 1),
(65, 76, 'M', 10, 1),
(66, 76, 'L', 10, 1),
(67, 77, 'S', 10, 1),
(68, 77, 'M', 10, 1),
(69, 77, 'L', 10, 1),
(70, 78, 'S', 10, 1),
(71, 78, 'M', 10, 1),
(72, 78, 'L', 10, 1),
(73, 79, 'S', 10, 1),
(74, 79, 'M', 10, 1),
(75, 79, 'L', 10, 1),
(76, 80, 'S', 10, 1),
(77, 80, 'M', 10, 1),
(78, 80, 'L', 10, 1),
(79, 69, 'S', 10, 1),
(80, 69, 'M', 10, 1),
(81, 69, 'L', 10, 1),
(82, 70, 'S', 10, 1),
(83, 70, 'M', 10, 1),
(84, 70, 'L', 10, 1),
(85, 47, 'S', 10, 1),
(86, 47, 'M', 10, 1),
(87, 47, 'L', 10, 1),
(88, 48, 'S', 10, 1),
(89, 48, 'M', 10, 1),
(90, 48, 'L', 10, 1),
(91, 49, 'S', 10, 1),
(92, 49, 'M', 10, 1),
(93, 49, 'L', 10, 1),
(94, 50, 'S', 10, 1),
(95, 50, 'M', 10, 1),
(96, 50, 'L', 10, 1),
(97, 51, 'S', 10, 1),
(98, 51, 'M', 10, 1),
(99, 51, 'L', 10, 1),
(100, 52, 'S', 10, 1),
(101, 52, 'M', 10, 1),
(102, 52, 'L', 10, 1),
(103, 53, 'S', 10, 1),
(104, 53, 'M', 10, 1),
(105, 53, 'L', 10, 1),
(106, 54, 'S', 10, 1),
(107, 54, 'M', 10, 1),
(108, 54, 'L', 10, 1),
(109, 55, 'S', 10, 1),
(110, 55, 'M', 10, 1),
(111, 55, 'L', 10, 1),
(112, 56, 'S', 10, 1),
(113, 56, 'M', 10, 1),
(114, 56, 'L', 10, 1),
(115, 45, 'S', 10, 1),
(116, 45, 'M', 10, 1),
(117, 45, 'L', 10, 1),
(118, 46, 'S', 10, 1),
(119, 46, 'M', 10, 1),
(120, 46, 'L', 10, 1),
(121, 89, 'S', 10, 1),
(122, 89, 'M', 10, 1),
(123, 89, 'L', 10, 1),
(124, 90, 'S', 10, 1),
(125, 90, 'M', 10, 1),
(126, 90, 'L', 10, 1),
(127, 91, 'S', 10, 1),
(128, 91, 'M', 10, 1),
(129, 91, 'L', 10, 1),
(130, 92, 'S', 10, 1),
(131, 92, 'M', 10, 1),
(132, 92, 'L', 10, 1),
(133, 88, 'S', 10, 1),
(134, 88, 'M', 10, 1),
(135, 88, 'L', 10, 1),
(136, 87, 'S', 10, 1),
(137, 87, 'M', 10, 1),
(138, 87, 'L', 10, 1),
(139, 86, 'S', 10, 1),
(140, 86, 'M', 10, 1),
(141, 86, 'L', 10, 1),
(142, 85, 'S', 10, 1),
(143, 85, 'M', 10, 1),
(144, 85, 'L', 10, 1),
(145, 84, 'S', 10, 1),
(146, 84, 'M', 10, 1),
(147, 84, 'L', 10, 1),
(148, 83, 'S', 10, 1),
(149, 83, 'M', 10, 1),
(150, 83, 'L', 10, 1),
(151, 82, 'S', 10, 1),
(152, 82, 'M', 10, 1),
(153, 82, 'L', 10, 1),
(154, 81, 'S', 10, 1),
(155, 81, 'M', 10, 1),
(156, 81, 'L', 10, 1);

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `dondatlich`
--

CREATE TABLE `dondatlich` (
  `DDL_Ma` int(11) NOT NULL,
  `ND_Ma` int(11) NOT NULL,
  `DDL_TongTien` decimal(12,0) NOT NULL,
  `DDL_MaGiamGia` varchar(50) DEFAULT NULL,
  `DDL_SoTienGiam` decimal(12,2) NOT NULL DEFAULT 0.00,
  `DDL_TienCoc` decimal(12,0) NOT NULL DEFAULT 0,
  `DDL_TrangThai` varchar(20) NOT NULL DEFAULT 'Chờ duyệt',
  `NV_Ma` int(11) DEFAULT NULL,
  `DDL_ThoiDiemXuLy` datetime DEFAULT NULL,
  `DDL_LyDoTuChoi` varchar(255) DEFAULT NULL,
  `DDL_NgayTao` datetime NOT NULL DEFAULT current_timestamp(),
  `DDL_GhiChu` text DEFAULT NULL,
  `DDL_TenNguoiThue` varchar(100) DEFAULT NULL,
  `DDL_SDTNguoiThue` varchar(15) DEFAULT NULL,
  `DDL_CCCD` varchar(12) DEFAULT NULL,
  `DDL_DiaChi` varchar(255) DEFAULT NULL,
  `DDL_ThoiDiemHuy` datetime DEFAULT NULL,
  `DDL_LyDoHuy` varchar(255) DEFAULT NULL,
  `DDL_TrangThaiHoanTien` varchar(30) NOT NULL DEFAULT 'Không',
  `DDL_SoTienHoan` decimal(12,0) DEFAULT NULL,
  `DDL_NganHangHoan` varchar(20) DEFAULT NULL,
  `DDL_SoTKHoan` varchar(30) DEFAULT NULL,
  `DDL_ChuTKHoan` varchar(100) DEFAULT NULL,
  `DDL_ThongTinHoan` varchar(255) DEFAULT NULL,
  `NV_MaHoanTien` int(11) DEFAULT NULL,
  `DDL_ThoiDiemHoanTien` datetime DEFAULT NULL,
  `NV_MaHoanThanh` int(11) DEFAULT NULL,
  `DDL_ThoiDiemHoanThanh` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `dondatlich`
--

INSERT INTO `dondatlich` (`DDL_Ma`, `ND_Ma`, `DDL_TongTien`, `DDL_MaGiamGia`, `DDL_SoTienGiam`, `DDL_TienCoc`, `DDL_TrangThai`, `NV_Ma`, `DDL_ThoiDiemXuLy`, `DDL_LyDoTuChoi`, `DDL_NgayTao`, `DDL_GhiChu`, `DDL_TenNguoiThue`, `DDL_SDTNguoiThue`, `DDL_CCCD`, `DDL_DiaChi`, `DDL_ThoiDiemHuy`, `DDL_LyDoHuy`, `DDL_TrangThaiHoanTien`, `DDL_SoTienHoan`, `DDL_NganHangHoan`, `DDL_SoTKHoan`, `DDL_ChuTKHoan`, `DDL_ThongTinHoan`, `NV_MaHoanTien`, `DDL_ThoiDiemHoanTien`, `NV_MaHoanThanh`, `DDL_ThoiDiemHoanThanh`) VALUES
(1, 4, 380000, NULL, 0.00, 0, 'Hoàn thành', 1, '2026-10-27 17:55:35', NULL, '2026-10-20 12:51:16', 'HIHI', NULL, NULL, NULL, NULL, NULL, NULL, 'Không', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-10-27 18:23:21'),
(2, 4, 350000, NULL, 0.00, 0, 'Hoàn thành', 1, '2026-10-27 18:22:25', NULL, '2026-10-20 12:54:13', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'Không', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-10-27 18:23:18'),
(3, 4, 900000, NULL, 0.00, 0, 'Đã hủy', NULL, NULL, NULL, '2026-10-20 15:31:57', NULL, NULL, NULL, NULL, NULL, '2026-10-20 15:32:07', NULL, 'Không', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(4, 4, 450000, NULL, 0.00, 0, 'Hoàn thành', 1, '2026-10-27 18:22:22', NULL, '2026-10-24 09:50:47', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'Không', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-10-27 18:23:15'),
(5, 4, 450000, NULL, 0.00, 0, 'Đã hủy', NULL, NULL, NULL, '2026-10-24 09:55:14', NULL, NULL, NULL, NULL, NULL, '2026-10-24 09:58:58', NULL, 'Không', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(6, 4, 200000, NULL, 0.00, 0, 'Hoàn thành', 1, '2026-10-27 17:54:40', NULL, '2026-10-26 04:21:21', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'Không', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-10-27 17:55:31'),
(7, 4, 380000, NULL, 0.00, 0, 'Hoàn thành', 1, '2026-10-27 18:22:18', NULL, '2026-10-27 12:16:09', NULL, 'LÊ BĂNG', '0943485421', NULL, 'haha', NULL, NULL, 'Không', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-10-27 18:23:13'),
(8, 4, 2760000, NULL, 0.00, 0, 'Hoàn thành', 1, '2026-10-27 19:33:33', NULL, '2026-10-27 13:10:33', NULL, 'LÊ BĂNG', '0943485421', NULL, 'haha', NULL, NULL, 'Không', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-10-27 23:15:16'),
(9, 4, 450000, NULL, 0.00, 0, 'Đã từ chối', 1, '2026-10-27 23:15:10', 'bận', '2026-10-27 16:43:26', NULL, 'LÊ BĂNG', '0943485421', NULL, 'haha', NULL, NULL, 'Không', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(10, 4, 320000, NULL, 0.00, 0, 'Hoàn thành', 1, '2026-10-27 23:15:19', NULL, '2026-10-27 16:58:10', NULL, 'LÊ BĂNG', '0943485421', NULL, 'haha', NULL, NULL, 'Không', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-06 15:04:13'),
(11, 5, 900000, 'VIBE10', 100000.00, 0, 'Đã hủy', NULL, NULL, NULL, '2026-10-30 23:34:11', 'bdsm', 'Hao Le', '0948215946', NULL, 'ấp trường', '2026-10-30 23:34:24', NULL, 'Không', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(12, 4, 2700000, NULL, 0.00, 0, 'Hoàn thành', 1, '2026-11-02 20:34:05', NULL, '2026-10-31 18:34:08', NULL, 'LÊ BĂNG', '0943485421', NULL, 'haha', NULL, NULL, 'Không', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-06 15:04:08'),
(13, 4, 760000, NULL, 0.00, 0, 'Hoàn thành', 1, '2026-11-02 20:34:02', NULL, '2026-11-02 19:52:12', NULL, 'LÊ BĂNG', '0943485421', NULL, 'haha', NULL, NULL, 'Không', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-06 15:04:06'),
(14, 4, 380000, NULL, 0.00, 0, 'Đã hủy', 1, '2026-11-13 21:49:51', NULL, '2026-11-02 20:10:33', NULL, 'LÊ BĂNG', '0943485421', NULL, 'haha', '2026-11-13 21:49:51', 'thấy ghét', 'Không', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(15, 4, 684000, 'VIBE10', 76000.00, 0, 'Hoàn thành', 1, '2026-11-07 15:25:17', NULL, '2026-11-07 15:24:19', NULL, 'LÊ BĂNG', '0943485421', NULL, 'haha', NULL, NULL, 'Không', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-11-11 15:13:14'),
(16, 4, 380000, NULL, 0.00, 0, 'Hoàn thành', 1, '2026-11-09 15:04:31', NULL, '2026-11-09 13:10:59', NULL, 'LÊ BĂNG', '0943485421', NULL, 'haha', NULL, NULL, 'Không', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-11-11 15:13:08'),
(21, 5, 1215000, 'VIBE10', 135000.00, 0, 'Đã hủy', NULL, NULL, NULL, '2026-11-13 21:46:13', NULL, 'Hao Le', '0948215946', '098765432', 'ấp trường', '2026-11-13 21:46:19', NULL, 'Đã hoàn tiền', 1214001, '970436', '65754745754754', 'hao', 'da', 1, '2026-11-13 22:04:11', NULL, NULL),
(22, 5, 450000, NULL, 0.00, 0, 'Đã từ chối', 1, '2026-11-13 21:51:28', 'yeu ck', '2026-11-13 21:50:59', NULL, 'Hao Le', '0948215946', '234567891', 'ấp trường', NULL, NULL, 'Đã hoàn tiền', 449001, '970436', '65754745754754', 'hao', 'da', 1, '2026-11-13 21:57:59', NULL, NULL),
(23, 5, 8440000, 'VIBE10', 200000.00, 0, 'Đã từ chối', 1, '2026-11-13 22:09:13', 'ghet', '2026-11-13 22:08:31', NULL, 'Hao Le', '0948215946', '234325467', 'ấp trường', NULL, NULL, 'Đã hoàn tiền', 8440000, '970436', '01234567', 'LÊ BĂNG', 'tên', 1, '2026-11-23 14:14:57', NULL, NULL),
(24, 4, 2500000, NULL, 0.00, 625000, 'Hoàn thành', 1, '2026-11-23 13:57:19', NULL, '2026-11-23 13:28:51', NULL, 'LÊ BĂNG', '0943485421', '012345678902', 'haha', NULL, NULL, 'Không', NULL, '970418', '01234567', 'LÊ BĂNG', NULL, NULL, NULL, 1, '2026-12-04 15:33:47'),
(25, 10, 31500000, NULL, 0.00, 7875000, 'Đã hủy', 1, '2026-12-04 15:33:59', NULL, '2026-12-04 13:44:32', NULL, 'NPC', '0827233665', '098765432', 'cầu Quang Trung', '2026-12-04 15:33:59', 'm phiền vãi', 'Đã hoàn tiền', 7875000, '970449', '098765432', 'NPC', NULL, 1, '2026-12-04 15:34:04', NULL, NULL),
(26, 10, 31500000, NULL, 0.00, 7875000, 'Đã hủy', 1, '2026-12-04 15:34:11', NULL, '2026-12-04 15:14:25', 'Phòng chụp: Phòng Concept Hàn Quốc', 'NPC', '0989989999', '098765543', 'cầu Quang Trung', '2026-12-04 15:34:11', '?', 'Đã hoàn tiền', 7875000, '970436', '1232154325325', 'NPC', NULL, 1, '2026-12-04 15:34:22', NULL, NULL),
(27, 10, 26100000, NULL, 0.00, 6525000, 'Đã từ chối', 1, '2026-12-04 15:33:29', 'm đến sau', '2026-12-04 15:20:37', 'Phòng chụp: Phòng Ánh Sáng Tự Nhiên', 'NPC', '0989989999', '098756432', 'cầu Quang Trung', NULL, NULL, 'Đã hoàn tiền', 6525000, '970426', '1232154325325', 'NPC', NULL, 1, '2026-12-04 15:33:33', NULL, NULL),
(28, 5, 220000, NULL, 0.00, 55000, 'Hoàn thành', 1, '2026-12-04 23:08:47', NULL, '2026-12-04 21:49:59', 'Phòng chụp: Phòng Concept Hàn Quốc', 'Hao Le', '0948215999', '098765432', 'ấp trường', NULL, NULL, 'Không', NULL, '970443', '65754745754754', 'Hao Le', NULL, NULL, NULL, 1, '2026-12-06 14:24:15'),
(29, 10, 688500, 'VIBE10', 76500.00, 172125, 'Hoàn thành', 1, '2026-12-06 14:24:00', NULL, '2026-12-06 14:23:38', 'trễi 1 phút là tôi ko nhận', 'NPC', '0989989999', '096206012217', 'cầu Quang Trung', NULL, NULL, 'Không', NULL, '970436', '1232154325325', 'NPC', NULL, NULL, NULL, 1, '2026-12-06 15:03:48'),
(30, 10, 1540000, NULL, 0.00, 385000, 'Hoàn thành', 1, '2026-12-06 14:42:42', NULL, '2026-12-06 14:42:23', NULL, 'NPC', '0989989999', '096206012217', 'cầu quang trung', NULL, NULL, 'Không', NULL, '970426', '1232154325325', 'NPC', NULL, NULL, NULL, 1, '2026-12-06 15:03:46'),
(31, 19, 350000, NULL, 0.00, 87500, 'Hoàn thành', 1, '2026-12-06 14:49:57', NULL, '2026-12-06 14:45:47', NULL, 'Hao Hao', '0989989999', '096206012217', 'cầu quang trung', NULL, NULL, 'Không', NULL, '970418', '1232154325325', 'Hao Hao', NULL, NULL, NULL, 1, '2026-12-06 15:03:44'),
(32, 19, 1820000, NULL, 0.00, 455000, 'Hoàn thành', 1, '2026-12-06 14:49:55', NULL, '2026-12-06 14:48:46', NULL, 'Hao Hao', '0989989999', '096206012217', 'cầu quang trung', NULL, NULL, 'Không', NULL, '970436', '1232154325325', 'Hao Hao', NULL, NULL, NULL, 1, '2026-12-06 15:03:51'),
(33, 4, 1793000, NULL, 0.00, 448250, 'Hoàn thành', 1, '2026-12-06 15:03:37', NULL, '2026-12-06 14:53:38', NULL, 'LÊ BĂNG', '0989989999', '096206012217', 'cầu quang trung', NULL, NULL, 'Không', NULL, '970436', '1232154325325', 'LÊ BĂNG', NULL, NULL, NULL, 1, '2026-12-06 15:03:54'),
(34, 20, 1975000, NULL, 0.00, 493750, 'Đã duyệt', 1, '2026-12-06 15:03:35', NULL, '2026-12-06 15:03:20', NULL, 'Anh Thu', '0989989999', '096206012217', 'cầu quang trung', NULL, NULL, 'Không', NULL, '970415', '1232154325325', 'Anh Thu', NULL, NULL, NULL, NULL, NULL),
(35, 10, 450000, NULL, 0.00, 112500, 'Đã duyệt', 1, '2026-12-06 15:07:54', NULL, '2026-12-06 15:07:17', NULL, 'NPC', '0989989999', '096206012217', 'cầu quang trung', NULL, NULL, 'Không', NULL, '970415', '1232154325325', 'NPC', NULL, NULL, NULL, NULL, NULL);

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `giohang`
--

CREATE TABLE `giohang` (
  `GH_Ma` int(11) NOT NULL,
  `ND_Ma` int(11) NOT NULL,
  `DV_Ma` int(11) NOT NULL,
  `GH_SoLuong` int(11) NOT NULL DEFAULT 1,
  `GH_KichCo` varchar(20) DEFAULT NULL,
  `GH_BatDau` datetime NOT NULL,
  `GH_KetThuc` datetime NOT NULL,
  `GH_NgayTao` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_vietnamese_ci;

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `hinhanh`
--

CREATE TABLE `hinhanh` (
  `HA_Ma` int(11) NOT NULL,
  `DV_Ma` int(11) NOT NULL,
  `HA_DuongDan` varchar(255) NOT NULL,
  `HA_NgayTao` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `lichthue`
--

CREATE TABLE `lichthue` (
  `LT_Ma` int(11) NOT NULL,
  `DV_Ma` int(11) NOT NULL,
  `LT_BatDau` datetime NOT NULL,
  `LT_KetThuc` datetime NOT NULL,
  `LT_TrangThai` varchar(20) NOT NULL DEFAULT 'trống',
  `LT_HetHanGiu` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_vietnamese_ci;

--
-- Đang đổ dữ liệu cho bảng `lichthue`
--

INSERT INTO `lichthue` (`LT_Ma`, `DV_Ma`, `LT_BatDau`, `LT_KetThuc`, `LT_TrangThai`, `LT_HetHanGiu`) VALUES
(57, 9, '2026-10-21 08:00:00', '2026-10-21 20:00:00', 'trống', NULL),
(58, 9, '2026-10-22 08:00:00', '2026-10-22 20:00:00', 'trống', NULL),
(59, 9, '2026-10-23 08:00:00', '2026-10-23 20:00:00', 'trống', NULL),
(60, 9, '2026-10-24 08:00:00', '2026-10-24 20:00:00', 'trống', NULL),
(61, 9, '2026-10-25 08:00:00', '2026-10-25 20:00:00', 'trống', NULL),
(62, 9, '2026-10-26 08:00:00', '2026-10-26 20:00:00', 'trống', NULL),
(63, 9, '2026-10-27 08:00:00', '2026-10-27 20:00:00', 'trống', NULL),
(64, 10, '2026-10-21 08:00:00', '2026-10-21 20:00:00', 'trống', NULL),
(65, 10, '2026-10-22 08:00:00', '2026-10-22 20:00:00', 'trống', NULL),
(66, 10, '2026-10-23 08:00:00', '2026-10-23 20:00:00', 'trống', NULL),
(67, 10, '2026-10-24 08:00:00', '2026-10-24 20:00:00', 'trống', NULL),
(68, 10, '2026-10-25 08:00:00', '2026-10-25 20:00:00', 'trống', NULL),
(69, 10, '2026-10-26 08:00:00', '2026-10-26 20:00:00', 'trống', NULL),
(70, 10, '2026-10-27 08:00:00', '2026-10-27 20:00:00', 'trống', NULL),
(71, 11, '2026-10-21 08:00:00', '2026-10-21 20:00:00', 'trống', NULL),
(72, 11, '2026-10-22 08:00:00', '2026-10-22 20:00:00', 'trống', NULL),
(73, 11, '2026-10-23 08:00:00', '2026-10-23 20:00:00', 'trống', NULL),
(74, 11, '2026-10-24 08:00:00', '2026-10-24 20:00:00', 'trống', NULL),
(75, 11, '2026-10-25 08:00:00', '2026-10-25 20:00:00', 'trống', NULL),
(76, 11, '2026-10-26 08:00:00', '2026-10-26 20:00:00', 'trống', NULL),
(77, 11, '2026-10-27 08:00:00', '2026-10-27 20:00:00', 'trống', NULL),
(78, 12, '2026-10-21 08:00:00', '2026-10-21 20:00:00', 'trống', NULL),
(79, 12, '2026-10-22 08:00:00', '2026-10-22 20:00:00', 'trống', NULL),
(80, 12, '2026-10-23 08:00:00', '2026-10-23 20:00:00', 'trống', NULL),
(81, 12, '2026-10-24 08:00:00', '2026-10-24 20:00:00', 'trống', NULL),
(82, 12, '2026-10-25 08:00:00', '2026-10-25 20:00:00', 'trống', NULL),
(83, 12, '2026-10-26 08:00:00', '2026-10-26 20:00:00', 'trống', NULL),
(84, 12, '2026-10-27 08:00:00', '2026-10-27 20:00:00', 'trống', NULL),
(85, 13, '2026-10-21 08:00:00', '2026-10-21 20:00:00', 'trống', NULL),
(86, 13, '2026-10-22 08:00:00', '2026-10-22 20:00:00', 'trống', NULL),
(87, 13, '2026-10-23 08:00:00', '2026-10-23 20:00:00', 'trống', NULL),
(88, 13, '2026-10-24 08:00:00', '2026-10-24 20:00:00', 'trống', NULL),
(89, 13, '2026-10-25 08:00:00', '2026-10-25 20:00:00', 'trống', NULL),
(90, 13, '2026-10-26 08:00:00', '2026-10-26 20:00:00', 'trống', NULL),
(91, 13, '2026-10-27 08:00:00', '2026-10-27 20:00:00', 'trống', NULL),
(92, 14, '2026-10-21 08:00:00', '2026-10-21 20:00:00', 'trống', NULL),
(93, 14, '2026-10-22 08:00:00', '2026-10-22 20:00:00', 'trống', NULL),
(94, 14, '2026-10-23 08:00:00', '2026-10-23 20:00:00', 'trống', NULL),
(95, 14, '2026-10-24 08:00:00', '2026-10-24 20:00:00', 'trống', NULL),
(96, 14, '2026-10-25 08:00:00', '2026-10-25 20:00:00', 'trống', NULL),
(97, 14, '2026-10-26 08:00:00', '2026-10-26 20:00:00', 'trống', NULL),
(98, 14, '2026-10-27 08:00:00', '2026-10-27 20:00:00', 'trống', NULL),
(99, 15, '2026-10-21 08:00:00', '2026-10-21 20:00:00', 'trống', NULL),
(100, 15, '2026-10-22 08:00:00', '2026-10-22 20:00:00', 'trống', NULL),
(101, 15, '2026-10-23 08:00:00', '2026-10-23 20:00:00', 'trống', NULL),
(102, 15, '2026-10-24 08:00:00', '2026-10-24 20:00:00', 'trống', NULL),
(103, 15, '2026-10-25 08:00:00', '2026-10-25 20:00:00', 'trống', NULL),
(104, 15, '2026-10-26 08:00:00', '2026-10-26 20:00:00', 'trống', NULL),
(105, 15, '2026-10-27 08:00:00', '2026-10-27 20:00:00', 'trống', NULL),
(106, 16, '2026-10-21 08:00:00', '2026-10-21 20:00:00', 'trống', NULL),
(107, 16, '2026-10-22 08:00:00', '2026-10-22 20:00:00', 'trống', NULL),
(108, 16, '2026-10-23 08:00:00', '2026-10-23 20:00:00', 'trống', NULL),
(109, 16, '2026-10-24 08:00:00', '2026-10-24 20:00:00', 'trống', NULL),
(110, 16, '2026-10-25 08:00:00', '2026-10-25 20:00:00', 'trống', NULL),
(111, 16, '2026-10-26 08:00:00', '2026-10-26 20:00:00', 'trống', NULL),
(112, 16, '2026-10-27 08:00:00', '2026-10-27 20:00:00', 'trống', NULL),
(113, 1, '2026-10-21 08:00:00', '2026-10-21 20:00:00', 'trống', NULL),
(114, 1, '2026-10-22 08:00:00', '2026-10-22 20:00:00', 'trống', NULL),
(115, 1, '2026-10-23 08:00:00', '2026-10-23 20:00:00', 'trống', NULL),
(116, 1, '2026-10-24 08:00:00', '2026-10-24 20:00:00', 'trống', NULL),
(117, 1, '2026-10-25 08:00:00', '2026-10-25 20:00:00', 'trống', NULL),
(118, 1, '2026-10-26 08:00:00', '2026-10-26 20:00:00', 'trống', NULL),
(119, 1, '2026-10-27 08:00:00', '2026-10-27 20:00:00', 'trống', NULL),
(120, 2, '2026-10-21 08:00:00', '2026-10-21 20:00:00', 'trống', NULL),
(121, 2, '2026-10-22 08:00:00', '2026-10-22 20:00:00', 'trống', NULL),
(122, 2, '2026-10-23 08:00:00', '2026-10-23 20:00:00', 'trống', NULL),
(123, 2, '2026-10-24 08:00:00', '2026-10-24 20:00:00', 'trống', NULL),
(124, 2, '2026-10-25 08:00:00', '2026-10-25 20:00:00', 'trống', NULL),
(125, 2, '2026-10-26 08:00:00', '2026-10-26 20:00:00', 'trống', NULL),
(126, 2, '2026-10-27 08:00:00', '2026-10-27 20:00:00', 'trống', NULL),
(127, 3, '2026-10-21 08:00:00', '2026-10-21 20:00:00', 'trống', NULL),
(128, 3, '2026-10-22 08:00:00', '2026-10-22 20:00:00', 'trống', NULL),
(129, 3, '2026-10-23 08:00:00', '2026-10-23 20:00:00', 'trống', NULL),
(130, 3, '2026-10-24 08:00:00', '2026-10-24 20:00:00', 'trống', NULL),
(131, 3, '2026-10-25 08:00:00', '2026-10-25 20:00:00', 'trống', NULL),
(132, 3, '2026-10-26 08:00:00', '2026-10-26 20:00:00', 'trống', NULL),
(133, 3, '2026-10-27 08:00:00', '2026-10-27 20:00:00', 'trống', NULL),
(134, 4, '2026-10-21 08:00:00', '2026-10-21 20:00:00', 'trống', NULL),
(135, 4, '2026-10-22 08:00:00', '2026-10-22 20:00:00', 'trống', NULL),
(136, 4, '2026-10-23 08:00:00', '2026-10-23 20:00:00', 'trống', NULL),
(137, 4, '2026-10-24 08:00:00', '2026-10-24 20:00:00', 'trống', NULL),
(138, 4, '2026-10-25 08:00:00', '2026-10-25 20:00:00', 'trống', NULL),
(139, 4, '2026-10-26 08:00:00', '2026-10-26 20:00:00', 'trống', NULL),
(140, 4, '2026-10-27 08:00:00', '2026-10-27 20:00:00', 'trống', NULL),
(141, 5, '2026-10-21 08:00:00', '2026-10-21 20:00:00', 'trống', NULL),
(142, 5, '2026-10-22 08:00:00', '2026-10-22 20:00:00', 'trống', NULL),
(143, 5, '2026-10-23 08:00:00', '2026-10-23 20:00:00', 'trống', NULL),
(144, 5, '2026-10-24 08:00:00', '2026-10-24 20:00:00', 'trống', NULL),
(145, 5, '2026-10-25 08:00:00', '2026-10-25 20:00:00', 'trống', NULL),
(146, 5, '2026-10-26 08:00:00', '2026-10-26 20:00:00', 'trống', NULL),
(147, 5, '2026-10-27 08:00:00', '2026-10-27 20:00:00', 'trống', NULL),
(148, 6, '2026-10-21 08:00:00', '2026-10-21 20:00:00', 'trống', NULL),
(149, 6, '2026-10-22 08:00:00', '2026-10-22 20:00:00', 'trống', NULL),
(150, 6, '2026-10-23 08:00:00', '2026-10-23 20:00:00', 'trống', NULL),
(151, 6, '2026-10-24 08:00:00', '2026-10-24 20:00:00', 'trống', NULL),
(152, 6, '2026-10-25 08:00:00', '2026-10-25 20:00:00', 'trống', NULL),
(153, 6, '2026-10-26 08:00:00', '2026-10-26 20:00:00', 'trống', NULL),
(154, 6, '2026-10-27 08:00:00', '2026-10-27 20:00:00', 'trống', NULL),
(155, 7, '2026-10-21 08:00:00', '2026-10-21 20:00:00', 'trống', NULL),
(156, 7, '2026-10-22 08:00:00', '2026-10-22 20:00:00', 'trống', NULL),
(157, 7, '2026-10-23 08:00:00', '2026-10-23 20:00:00', 'trống', NULL),
(158, 7, '2026-10-24 08:00:00', '2026-10-24 20:00:00', 'trống', NULL),
(159, 7, '2026-10-25 08:00:00', '2026-10-25 20:00:00', 'trống', NULL),
(160, 7, '2026-10-26 08:00:00', '2026-10-26 20:00:00', 'trống', NULL),
(161, 7, '2026-10-27 08:00:00', '2026-10-27 20:00:00', 'trống', NULL),
(162, 8, '2026-10-21 08:00:00', '2026-10-21 20:00:00', 'trống', NULL),
(163, 8, '2026-10-22 08:00:00', '2026-10-22 20:00:00', 'trống', NULL),
(164, 8, '2026-10-23 08:00:00', '2026-10-23 20:00:00', 'trống', NULL),
(165, 8, '2026-10-24 08:00:00', '2026-10-24 20:00:00', 'trống', NULL),
(166, 8, '2026-10-25 08:00:00', '2026-10-25 20:00:00', 'trống', NULL),
(167, 8, '2026-10-26 08:00:00', '2026-10-26 20:00:00', 'trống', NULL),
(168, 8, '2026-10-27 08:00:00', '2026-10-27 20:00:00', 'trống', NULL),
(169, 17, '2026-10-21 08:00:00', '2026-10-21 20:00:00', 'trống', NULL),
(170, 17, '2026-10-22 08:00:00', '2026-10-22 20:00:00', 'trống', NULL),
(171, 17, '2026-10-23 08:00:00', '2026-10-23 20:00:00', 'trống', NULL),
(172, 17, '2026-10-24 08:00:00', '2026-10-24 20:00:00', 'trống', NULL),
(173, 17, '2026-10-25 08:00:00', '2026-10-25 20:00:00', 'trống', NULL),
(174, 17, '2026-10-26 08:00:00', '2026-10-26 20:00:00', 'trống', NULL),
(175, 17, '2026-10-27 08:00:00', '2026-10-27 20:00:00', 'trống', NULL),
(176, 18, '2026-10-21 08:00:00', '2026-10-21 20:00:00', 'trống', NULL),
(177, 18, '2026-10-22 08:00:00', '2026-10-22 20:00:00', 'trống', NULL),
(178, 18, '2026-10-23 08:00:00', '2026-10-23 20:00:00', 'trống', NULL),
(179, 18, '2026-10-24 08:00:00', '2026-10-24 20:00:00', 'trống', NULL),
(180, 18, '2026-10-25 08:00:00', '2026-10-25 20:00:00', 'trống', NULL),
(181, 18, '2026-10-26 08:00:00', '2026-10-26 20:00:00', 'trống', NULL),
(182, 18, '2026-10-27 08:00:00', '2026-10-27 20:00:00', 'trống', NULL),
(183, 19, '2026-10-21 08:00:00', '2026-10-21 20:00:00', 'trống', NULL),
(184, 19, '2026-10-22 08:00:00', '2026-10-22 20:00:00', 'trống', NULL),
(185, 19, '2026-10-23 08:00:00', '2026-10-23 20:00:00', 'trống', NULL),
(186, 19, '2026-10-24 08:00:00', '2026-10-24 20:00:00', 'trống', NULL),
(187, 19, '2026-10-25 08:00:00', '2026-10-25 20:00:00', 'trống', NULL),
(188, 19, '2026-10-26 08:00:00', '2026-10-26 20:00:00', 'trống', NULL),
(189, 19, '2026-10-27 08:00:00', '2026-10-27 20:00:00', 'trống', NULL),
(190, 20, '2026-10-21 08:00:00', '2026-10-21 20:00:00', 'trống', NULL),
(191, 20, '2026-10-22 08:00:00', '2026-10-22 20:00:00', 'trống', NULL),
(192, 20, '2026-10-23 08:00:00', '2026-10-23 20:00:00', 'trống', NULL),
(193, 20, '2026-10-24 08:00:00', '2026-10-24 20:00:00', 'trống', NULL),
(194, 20, '2026-10-25 08:00:00', '2026-10-25 20:00:00', 'trống', NULL),
(195, 20, '2026-10-26 08:00:00', '2026-10-26 20:00:00', 'trống', NULL),
(196, 20, '2026-10-27 08:00:00', '2026-10-27 20:00:00', 'trống', NULL),
(197, 21, '2026-10-21 08:00:00', '2026-10-21 20:00:00', 'trống', NULL),
(198, 21, '2026-10-22 08:00:00', '2026-10-22 20:00:00', 'trống', NULL),
(199, 21, '2026-10-23 08:00:00', '2026-10-23 20:00:00', 'trống', NULL),
(200, 21, '2026-10-24 08:00:00', '2026-10-24 20:00:00', 'trống', NULL),
(201, 21, '2026-10-25 08:00:00', '2026-10-25 20:00:00', 'trống', NULL),
(202, 21, '2026-10-26 08:00:00', '2026-10-26 20:00:00', 'trống', NULL),
(203, 21, '2026-10-27 08:00:00', '2026-10-27 20:00:00', 'trống', NULL),
(204, 22, '2026-10-21 08:00:00', '2026-10-21 20:00:00', 'trống', NULL),
(205, 22, '2026-10-22 08:00:00', '2026-10-22 20:00:00', 'trống', NULL),
(206, 22, '2026-10-23 08:00:00', '2026-10-23 20:00:00', 'trống', NULL),
(207, 22, '2026-10-24 08:00:00', '2026-10-24 20:00:00', 'trống', NULL),
(208, 22, '2026-10-25 08:00:00', '2026-10-25 20:00:00', 'trống', NULL),
(209, 22, '2026-10-26 08:00:00', '2026-10-26 20:00:00', 'trống', NULL),
(210, 22, '2026-10-27 08:00:00', '2026-10-27 20:00:00', 'trống', NULL),
(211, 23, '2026-10-21 08:00:00', '2026-10-21 20:00:00', 'trống', NULL),
(212, 23, '2026-10-22 08:00:00', '2026-10-22 20:00:00', 'trống', NULL),
(213, 23, '2026-10-23 08:00:00', '2026-10-23 20:00:00', 'trống', NULL),
(214, 23, '2026-10-24 08:00:00', '2026-10-24 20:00:00', 'trống', NULL),
(215, 23, '2026-10-25 08:00:00', '2026-10-25 20:00:00', 'trống', NULL),
(216, 23, '2026-10-26 08:00:00', '2026-10-26 20:00:00', 'trống', NULL),
(217, 23, '2026-10-27 08:00:00', '2026-10-27 20:00:00', 'trống', NULL),
(218, 24, '2026-10-21 08:00:00', '2026-10-21 20:00:00', 'trống', NULL),
(219, 24, '2026-10-22 08:00:00', '2026-10-22 20:00:00', 'trống', NULL),
(220, 24, '2026-10-23 08:00:00', '2026-10-23 20:00:00', 'trống', NULL),
(221, 24, '2026-10-24 08:00:00', '2026-10-24 20:00:00', 'trống', NULL),
(222, 24, '2026-10-25 08:00:00', '2026-10-25 20:00:00', 'trống', NULL),
(223, 24, '2026-10-26 08:00:00', '2026-10-26 20:00:00', 'trống', NULL),
(224, 24, '2026-10-27 08:00:00', '2026-10-27 20:00:00', 'trống', NULL),
(225, 2, '2026-11-24 15:41:00', '2026-11-30 15:41:00', 'khóa', NULL);

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `loai_nguoi_dung`
--

CREATE TABLE `loai_nguoi_dung` (
  `LND_Ma` int(11) NOT NULL,
  `LND_Ten` varchar(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `loai_nguoi_dung`
--

INSERT INTO `loai_nguoi_dung` (`LND_Ma`, `LND_Ten`) VALUES
(1, 'admin'),
(3, 'khachhang'),
(2, 'nhanvien');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `ma_giam_gia`
--

CREATE TABLE `ma_giam_gia` (
  `MG_Ma` int(11) NOT NULL,
  `MG_Code` varchar(50) NOT NULL,
  `MG_MoTa` varchar(255) DEFAULT NULL,
  `MG_Loai` enum('percent','fixed') NOT NULL DEFAULT 'percent',
  `MG_GiaTri` decimal(12,2) NOT NULL COMMENT 'Percent: 0-100, Fixed: VND',
  `MG_DonToiThieu` decimal(12,2) NOT NULL DEFAULT 0.00,
  `MG_GiamToiDa` decimal(12,2) DEFAULT NULL COMMENT 'Chỉ áp dụng cho percent',
  `MG_SoLuong` int(11) NOT NULL DEFAULT 0 COMMENT '0 = không giới hạn',
  `MG_DaDung` int(11) NOT NULL DEFAULT 0,
  `MG_NgayBatDau` datetime NOT NULL DEFAULT current_timestamp(),
  `MG_NgayKetThuc` datetime DEFAULT NULL,
  `MG_DangHoatDong` tinyint(1) NOT NULL DEFAULT 1,
  `MG_NgayTao` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `ma_giam_gia`
--

INSERT INTO `ma_giam_gia` (`MG_Ma`, `MG_Code`, `MG_MoTa`, `MG_Loai`, `MG_GiaTri`, `MG_DonToiThieu`, `MG_GiamToiDa`, `MG_SoLuong`, `MG_DaDung`, `MG_NgayBatDau`, `MG_NgayKetThuc`, `MG_DangHoatDong`, `MG_NgayTao`) VALUES
(1, 'VIBE10', 'Giảm 10% cho đơn từ 500.000đ', 'percent', 10.00, 500000.00, 200000.00, 100, 3, '2025-01-01 00:00:00', '2030-12-31 23:59:59', 1, '2026-10-30 21:59:58'),
(2, 'WELCOME50', 'Giảm 50.000đ cho đơn từ 300.000đ', 'fixed', 50000.00, 300000.00, NULL, 50, 0, '2025-01-01 00:00:00', NULL, 1, '2026-10-30 21:59:58'),
(3, 'HAO20', 'giảm 20% cho đơn trên 1.000.000VND', 'percent', 20.00, 1000000.00, NULL, 1, 0, '2026-12-05 15:11:00', '2026-12-15 15:11:00', 1, '2026-12-06 15:11:53'),
(4, 'THU50', 'giảm 50% cho đơn từ 10tr trở lên tối đa giảm 1tr', 'percent', 50.00, 10000000.00, 1000000.00, 1, 0, '2026-12-05 15:14:00', '2026-12-15 15:14:00', 1, '2026-12-06 15:14:51');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `nguoidung`
--

CREATE TABLE `nguoidung` (
  `ND_Ma` int(11) NOT NULL,
  `ND_Ten` varchar(100) NOT NULL,
  `ND_GioiTinh` varchar(10) DEFAULT NULL,
  `ND_NgaySinh` date DEFAULT NULL,
  `ND_SDT` varchar(15) DEFAULT NULL,
  `ND_Email` varchar(100) NOT NULL,
  `ND_MatKhau` varchar(255) NOT NULL,
  `ND_Anh` varchar(255) DEFAULT NULL,
  `ND_TrangThai` tinyint(1) NOT NULL DEFAULT 1,
  `ND_NgayTao` datetime NOT NULL DEFAULT current_timestamp(),
  `LND_Ma` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `nguoidung`
--

INSERT INTO `nguoidung` (`ND_Ma`, `ND_Ten`, `ND_GioiTinh`, `ND_NgaySinh`, `ND_SDT`, `ND_Email`, `ND_MatKhau`, `ND_Anh`, `ND_TrangThai`, `ND_NgayTao`, `LND_Ma`) VALUES
(1, 'Quản trị viên', NULL, NULL, NULL, 'admin@studio.local', '$2y$10$ty.f5jb3Y4PH3M2GgsBrDOFQz/cxEHhxLCA48kvQAg0MrrREkfSu.', NULL, 1, '2026-10-20 11:46:32', 1),
(2, 'Nhân viên mẫu', NULL, NULL, '0943485421', 'nhanvien@studio.local', '$2y$10$oNrCu9BRHOMCQUVpwZd1BOtZrIrs/Z.7e4kHubUI2Z/0.E6MkNhg.', 'avatar_66c16c58754f48a5.png', 1, '2026-10-20 11:46:32', 2),
(3, 'Khách hàng mẫu', NULL, NULL, NULL, 'khach@studio.local', '$2y$10$5C2Z/Fn58f9I5SbMn44gfObkoUCmRcDatdG7N.x4wHw/i.SVsyr3K', NULL, 1, '2026-10-20 11:46:32', 3),
(4, 'LÊ BĂNG', 'Nữ', '2006-06-23', NULL, 'bang@123.com', '$2y$10$nEuKh4u8uo81vXmmJmtY/.c0C2kmHwHdL/eTPEPyt579ztR3Ej0NO', 'avatar_7519e92c46db2b44.png', 1, '2026-10-20 12:11:10', 3),
(5, 'Hao Le', NULL, NULL, NULL, 'haob2404855@student.ctu.edu.vn', '$2y$10$pZplQkvhyn8xnF5g7LSAhuDvt8aAu67jyR06HZZuM5g3U4tVPGG/W', NULL, 1, '2026-10-30 21:55:05', 3),
(6, 'Thu Anh', NULL, NULL, NULL, 'truongphamanhthu2022ht@gmail.com', '$2y$10$iJjmOZX/8wGWC26dnTnjION/7ATW7b5cnvDtctjTJT9bIRPY4affq', NULL, 1, '2026-11-02 07:19:20', 3),
(10, 'Boysitinh', 'Nam', NULL, '0827233665', 'phat0919@gmail.com', '$2y$10$D8N2FL1q3o9T5KX28U0/rOxnN7d17lkpzXh7baMl8VRCaTAMZgh3C', 'avatar_e98c89ec6c1fd02f.png', 1, '2026-12-04 13:25:23', 3),
(11, 'Lê Hữu Hào', NULL, NULL, '0989989999', 'thochup1@studio.local', '$2y$10$kef.EAtMaa4KI3iIK.r9HOd15hBzJQjwWxveNIzzib8ik5ku4VUuu', NULL, 1, '2026-12-04 13:41:30', 2),
(13, 'Trương Phạm Anh Thư', 'Nam', NULL, '0989989999', 'ThuPC@studio.local', '$2y$10$VTmdKB8r5za0r8E.o9dNtOd0zkHyQQXunH2k/ewhybGtIXbEonY8K', 'avatar_95cf96a4af2366ee.png', 1, '2026-12-04 14:38:00', 2),
(14, 'Lê Khánh Băng', NULL, NULL, '0989989999', 'bbb@studio.local', '$2y$10$USRRqk6LfIqIij1lTgFF7.ggYxzNlG5sFCpy773IS7hkyUCjTw.Bm', NULL, 1, '2026-12-04 14:38:36', 2),
(15, 'Nguyen Tan Phat', NULL, NULL, '0989989999', 'NTP@studio.local', '$2y$10$fWXWNsKQEN6uugtqFysYDexKYRHAmfHi0jO2jKwQX3pLM7iUbXGI.', NULL, 1, '2026-12-04 14:52:26', 2),
(16, 'Nguyễn Huỳnh Bảo Khánh', NULL, NULL, '0989989999', 'nhbk@studio.local', '$2y$10$/Q9lXbV6.8SA7Dw9ErMnweIXrPpAsQWRipaehJzJmR6t7s/hKr9n2', NULL, 1, '2026-12-04 14:57:07', 2),
(17, 'Phùng Cao Yến Trang', NULL, NULL, '0989989999', 'PTYT@studio.local', '$2y$10$ubrPMW4Mx9X6QH19Eats1ev9VuZFUX0J2Pi9P5Td/KfiZJxGClkuG', NULL, 1, '2026-12-04 14:57:34', 2),
(18, 'Bảo Khánh Nguyễn Huỳnh', NULL, NULL, NULL, 'nhbk@student.ctu.edu.vn', '$2y$10$JPkSc4ckYPDkbcBVMoKpmetRdBBEYE/lT00emcS77da/Mcpln1vze', NULL, 1, '2026-12-04 23:07:40', 3),
(19, 'Hao Hao', 'Nam', NULL, NULL, 'hao@gmail.com', '$2y$10$seqlIH2Xf.DGxKPUvJ0Ycekx3N0m84uZTSzzBrwrep4Qy0DVx9yJ6', 'avatar_367963549398bcf7.png', 1, '2026-12-06 14:44:41', 3),
(20, 'Anh Thu', 'Nữ', NULL, NULL, 'thu@gmail.com', '$2y$10$MgCkcNWldgnJDXjK551PeOBkTv/acBrzzxWjuaZGpEskbMxWR.gRO', 'avatar_aa84458fbd45f7c6.png', 1, '2026-12-06 14:59:00', 3);

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `nhanvien`
--

CREATE TABLE `nhanvien` (
  `NV_Ma` int(11) NOT NULL,
  `ND_Ma` int(11) NOT NULL,
  `NV_MaNhanVien` varchar(20) NOT NULL,
  `NV_ChucVu` varchar(50) DEFAULT NULL,
  `NV_NgayVaoLam` date DEFAULT NULL,
  `NV_TrangThai` tinyint(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `nhanvien`
--

INSERT INTO `nhanvien` (`NV_Ma`, `ND_Ma`, `NV_MaNhanVien`, `NV_ChucVu`, `NV_NgayVaoLam`, `NV_TrangThai`) VALUES
(1, 2, 'NV001', 'Nhân viên studio', '2026-10-20', 1),
(2, 11, 'TC001', 'Thợ chụp', '2026-12-04', 1),
(4, 13, 'TC004', 'Thợ chụp', '2026-12-04', 1),
(5, 14, 'TC003', 'Thợ chụp', '2026-12-04', 1),
(6, 15, 'TC005', 'Thợ chụp', '2026-12-04', 1),
(7, 16, 'TC006', 'Thợ chụp', '2026-12-04', 1),
(8, 17, 'TC007', 'Thợ chụp', '2026-12-04', 1);

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `phancong_tho_chup`
--

CREATE TABLE `phancong_tho_chup` (
  `PTC_Ma` int(11) NOT NULL,
  `DV_Ma` int(11) NOT NULL,
  `NV_Ma` int(11) NOT NULL,
  `PTC_NgayGan` datetime NOT NULL DEFAULT current_timestamp(),
  `PTC_DangHoatDong` tinyint(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `phancong_tho_chup`
--

INSERT INTO `phancong_tho_chup` (`PTC_Ma`, `DV_Ma`, `NV_Ma`, `PTC_NgayGan`, `PTC_DangHoatDong`) VALUES
(3, 95, 2, '2026-12-04 14:59:10', 1),
(4, 95, 7, '2026-12-04 14:59:10', 1),
(8, 93, 7, '2026-12-04 15:13:50', 1),
(9, 100, 7, '2026-12-04 21:10:05', 1),
(10, 57, 5, '2026-12-05 08:35:13', 1),
(11, 58, 2, '2026-12-05 08:35:28', 1),
(12, 59, 7, '2026-12-05 08:35:41', 1),
(13, 60, 6, '2026-12-05 08:35:56', 1),
(15, 61, 8, '2026-12-05 08:36:24', 1),
(16, 62, 4, '2026-12-05 08:36:40', 1),
(17, 63, 7, '2026-12-05 08:36:57', 1),
(18, 64, 4, '2026-12-05 08:37:11', 1),
(19, 81, 8, '2026-12-05 08:37:23', 1),
(20, 82, 5, '2026-12-05 08:37:41', 1),
(21, 83, 2, '2026-12-05 08:38:01', 1),
(23, 84, 6, '2026-12-05 08:38:20', 1),
(24, 85, 8, '2026-12-05 08:38:32', 1),
(25, 86, 5, '2026-12-05 08:38:51', 1),
(26, 87, 4, '2026-12-05 08:39:02', 1),
(27, 88, 7, '2026-12-05 08:39:11', 1),
(28, 37, 2, '2026-12-05 08:39:27', 1),
(29, 38, 6, '2026-12-05 08:39:38', 1),
(30, 39, 7, '2026-12-05 08:39:49', 1),
(32, 40, 4, '2026-12-05 08:40:15', 1),
(33, 41, 2, '2026-12-05 08:40:45', 1),
(34, 42, 2, '2026-12-05 08:41:34', 1),
(35, 43, 5, '2026-12-05 08:42:04', 1),
(36, 44, 8, '2026-12-05 08:42:17', 1);

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `phongchup`
--

CREATE TABLE `phongchup` (
  `DV_Ma` int(11) NOT NULL,
  `PC_SucChua` int(11) NOT NULL,
  `PC_TrangThai` varchar(20) NOT NULL DEFAULT 'Hoạt động'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `phongchup`
--

INSERT INTO `phongchup` (`DV_Ma`, `PC_SucChua`, `PC_TrangThai`) VALUES
(9, 6, 'Hoạt động'),
(10, 6, 'Hoạt động'),
(11, 6, 'Hoạt động'),
(12, 6, 'Hoạt động'),
(13, 6, 'Hoạt động'),
(14, 6, 'Hoạt động'),
(15, 6, 'Hoạt động'),
(16, 6, 'Hoạt động');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `phukien`
--

CREATE TABLE `phukien` (
  `DV_Ma` int(11) NOT NULL,
  `PK_Loai` varchar(100) DEFAULT NULL,
  `PK_TinhTrang` varchar(30) NOT NULL DEFAULT 'Tốt'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `phukien`
--

INSERT INTO `phukien` (`DV_Ma`, `PK_Loai`, `PK_TinhTrang`) VALUES
(25, 'Chân đèn studio', 'Tốt'),
(26, 'Chân đèn studio', 'Tốt'),
(27, 'Chân đèn studio', 'Tốt'),
(28, 'Chân đèn studio', 'Tốt'),
(29, 'Chân máy ảnh', 'Tốt'),
(30, 'Chân máy ảnh', 'Tốt'),
(31, 'Tấm hắt sáng', 'Đang bảo trì'),
(32, 'Tấm hắt sáng', 'Tốt'),
(33, 'Len máy ảnh', 'Tốt'),
(34, 'Len máy ảnh', 'Tốt'),
(35, 'Len máy ảnh', 'Tốt'),
(36, 'Len máy ảnh', 'Tốt');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `thanhtoan`
--

CREATE TABLE `thanhtoan` (
  `TT_Ma` int(11) NOT NULL,
  `DDL_Ma` int(11) NOT NULL,
  `TT_Loai` varchar(20) NOT NULL,
  `TT_SoTien` decimal(12,0) NOT NULL,
  `TT_PhuongThuc` varchar(30) NOT NULL,
  `TT_MaThamChieu` varchar(100) DEFAULT NULL,
  `TT_TrangThai` varchar(20) NOT NULL DEFAULT 'Chờ',
  `TT_ThoiDiem` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `thanhtoan`
--

INSERT INTO `thanhtoan` (`TT_Ma`, `DDL_Ma`, `TT_Loai`, `TT_SoTien`, `TT_PhuongThuc`, `TT_MaThamChieu`, `TT_TrangThai`, `TT_ThoiDiem`) VALUES
(1, 1, 'Thanh toán đủ', 380000, 'Chuyển khoản QR giả lập', 'QR-261020125116-1', 'Thành công', '2026-10-20 12:51:16'),
(2, 2, 'Thanh toán đủ', 350000, 'Tiền mặt', NULL, 'Thành công', '2026-10-20 12:54:13'),
(3, 3, 'Thanh toán đủ', 900000, 'Chuyển khoản QR giả lập', 'QR-261020153157-3', 'Thành công', '2026-10-20 15:31:57'),
(4, 4, 'Thanh toán đủ', 450000, 'Tiền mặt', NULL, 'Thành công', '2026-10-24 09:50:47'),
(5, 5, 'Thanh toán đủ', 450000, 'Tiền mặt', NULL, 'Chờ', '2026-10-24 09:55:14'),
(6, 6, 'Thanh toán đủ', 200000, 'Chuyển khoản QR giả lập', 'QR-261026042121-6', 'Thành công', '2026-10-26 04:21:21'),
(7, 7, 'Thanh toán đủ', 380000, 'Tiền mặt', NULL, 'Thành công', '2026-10-27 12:16:09'),
(8, 8, 'Thanh toán đủ', 2760000, 'Tiền mặt', NULL, 'Thành công', '2026-10-27 13:10:33'),
(9, 9, 'Thanh toán đủ', 450000, 'Chuyển khoản QR giả lập', 'QR-261027164326-9', 'Thành công', '2026-10-27 16:43:26'),
(10, 10, 'Thanh toán đủ', 320000, 'Chuyển khoản QR giả lập', 'QR-261027165810-10', 'Thành công', '2026-10-27 16:58:10'),
(11, 11, 'Thanh toán đủ', 900000, 'Tiền mặt', NULL, 'Chờ', '2026-10-30 23:34:11'),
(12, 12, 'Thanh toán đủ', 2700000, 'Tiền mặt', NULL, 'Thành công', '2026-10-31 18:34:08'),
(13, 13, 'Thanh toán đủ', 760000, 'Tiền mặt', NULL, 'Thành công', '2026-11-02 19:52:12'),
(14, 14, 'Thanh toán đủ', 380000, 'Tiền mặt', NULL, 'Chờ', '2026-11-02 20:10:33'),
(15, 15, 'Thanh toán đủ', 684000, 'Tiền mặt', NULL, 'Thành công', '2026-11-07 15:24:19'),
(16, 16, 'Thanh toán đủ', 380000, 'Tiền mặt', NULL, 'Thành công', '2026-11-09 13:10:59'),
(21, 21, 'Thanh toán đủ', 1215000, 'Chuyển khoản QR giả lập', 'QR-261113214613-21', 'Thành công', '2026-11-13 21:46:13'),
(22, 22, 'Thanh toán đủ', 450000, 'Chuyển khoản QR giả lập', 'QR-261113215059-22', 'Thành công', '2026-11-13 21:50:59'),
(23, 22, 'Hoàn tiền', 449001, 'Chuyển khoản', 'RF-22-261113215759', 'Thành công', '2026-11-13 21:57:59'),
(24, 21, 'Hoàn tiền', 1214001, 'Chuyển khoản', 'RF-21-261113220411', 'Thành công', '2026-11-13 22:04:11'),
(25, 23, 'Thanh toán đủ', 8440000, 'Chuyển khoản QR giả lập', 'QR-261113220831-23', 'Thành công', '2026-11-13 22:08:31'),
(26, 24, 'Đặt cọc', 625000, 'Tiền mặt', 'QR-261123132851-24', 'Thành công', '2026-11-23 13:28:51'),
(27, 23, 'Hoàn tiền', 8440000, 'Chuyển khoản', 'RF-23-261123141457', 'Thành công', '2026-11-23 14:14:57'),
(28, 25, 'Đặt cọc', 7875000, 'Tiền mặt', 'QR-261204134432-25', 'Thành công', '2026-12-04 13:44:32'),
(29, 26, 'Đặt cọc', 7875000, 'Tiền mặt', 'QR-261204151425-26', 'Thành công', '2026-12-04 15:14:25'),
(30, 27, 'Đặt cọc', 6525000, 'Tiền mặt', 'QR-261204152037-27', 'Thành công', '2026-12-04 15:20:37'),
(31, 27, 'Hoàn tiền', 6525000, 'Chuyển khoản', 'RF-27-261204153333', 'Thành công', '2026-12-04 15:33:33'),
(32, 25, 'Hoàn tiền', 7875000, 'Chuyển khoản', 'RF-25-261204153404', 'Thành công', '2026-12-04 15:34:04'),
(33, 26, 'Hoàn tiền', 7875000, 'Chuyển khoản', 'RF-26-261204153422', 'Thành công', '2026-12-04 15:34:22'),
(34, 28, 'Đặt cọc', 55000, 'Tiền mặt', 'QR-261204214959-28', 'Thành công', '2026-12-04 21:49:59'),
(35, 29, 'Đặt cọc', 172125, 'Tiền mặt', 'QR-261206142338-29', 'Thành công', '2026-12-06 14:23:38'),
(36, 30, 'Đặt cọc', 385000, 'Tiền mặt', 'QR-261206144223-30', 'Thành công', '2026-12-06 14:42:23'),
(37, 31, 'Đặt cọc', 87500, 'Tiền mặt', 'QR-261206144547-31', 'Thành công', '2026-12-06 14:45:47'),
(38, 32, 'Đặt cọc', 455000, 'Tiền mặt', 'QR-261206144846-32', 'Thành công', '2026-12-06 14:48:46'),
(39, 33, 'Đặt cọc', 448250, 'Tiền mặt', 'QR-261206145338-33', 'Thành công', '2026-12-06 14:53:38'),
(40, 34, 'Đặt cọc', 493750, 'Tiền mặt', 'QR-261206150320-34', 'Thành công', '2026-12-06 15:03:20'),
(41, 35, 'Đặt cọc', 112500, 'Tiền mặt', 'QR-261206150717-35', 'Thành công', '2026-12-06 15:07:17');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `thietbi`
--

CREATE TABLE `thietbi` (
  `DV_Ma` int(11) NOT NULL,
  `TB_Loai` varchar(50) DEFAULT NULL,
  `TB_TinhTrang` varchar(30) NOT NULL DEFAULT 'Tốt'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `thietbi`
--

INSERT INTO `thietbi` (`DV_Ma`, `TB_Loai`, `TB_TinhTrang`) VALUES
(1, 'Máy ảnh', 'Tốt'),
(2, 'Máy ảnh', 'Tốt'),
(3, 'Máy ảnh', 'Tốt'),
(4, 'Máy ảnh', 'Tốt'),
(5, 'Máy ảnh', 'Tốt'),
(6, 'Máy ảnh', 'Tốt'),
(7, 'Máy ảnh', 'Tốt'),
(8, 'Máy ảnh', 'Tốt');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `trangphuc`
--

CREATE TABLE `trangphuc` (
  `DV_Ma` int(11) NOT NULL,
  `TP_KichCo` varchar(20) DEFAULT NULL,
  `TP_TinhTrang` varchar(30) NOT NULL DEFAULT 'Tốt'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `trangphuc`
--

INSERT INTO `trangphuc` (`DV_Ma`, `TP_KichCo`, `TP_TinhTrang`) VALUES
(17, 'S, M, L', 'Tốt'),
(18, 'S, M, L', 'Tốt'),
(19, 'S, M, L', 'Tốt'),
(20, 'S, M, L', 'Tốt'),
(21, 'S, M, L', 'Tốt'),
(22, 'S, M, L', 'Tốt'),
(23, 'S, M, L', 'Tốt'),
(24, 'S, M, L', 'Tốt'),
(45, 'S, M, L', 'Tốt'),
(46, 'S, M, L', 'Tốt'),
(47, 'S, M, L', 'Tốt'),
(48, 'S, M, L', 'Tốt'),
(49, 'S, M, L', 'Tốt'),
(50, 'S, M, L', 'Tốt'),
(51, 'S, M, L', 'Tốt'),
(52, 'S, M, L', 'Tốt'),
(53, 'S, M, L', 'Tốt'),
(54, 'S, M, L', 'Tốt'),
(55, 'S, M, L', 'Tốt'),
(56, 'S, M, L', 'Tốt'),
(57, 'S, M, L', 'Tốt'),
(58, 'S, M, L', 'Tốt'),
(59, 'S, M, L', 'Tốt'),
(60, 'S, M, L', 'Tốt'),
(61, 'S, M, L', 'Tốt'),
(62, 'S, M, L', 'Tốt'),
(63, 'S, M, L', 'Tốt'),
(64, 'S, M, L', 'Tốt'),
(69, 'S, M, L', 'Tốt'),
(70, 'S, M, L', 'Tốt'),
(71, 'S, M, L', 'Tốt'),
(72, 'S, M, L', 'Tốt'),
(73, 'S, M, L', 'Tốt'),
(74, 'S, M, L', 'Tốt'),
(75, 'S, M, L', 'Tốt'),
(76, 'S, M, L', 'Tốt'),
(77, 'S, M, L', 'Tốt'),
(78, 'S, M, L', 'Tốt'),
(79, 'S, M, L', 'Tốt'),
(80, 'S, M, L', 'Tốt'),
(81, 'S, M, L', 'Tốt'),
(82, 'S, M, L', 'Tốt'),
(83, 'S, M, L', 'Tốt'),
(84, 'S, M, L', 'Tốt'),
(85, 'S, M, L', 'Tốt'),
(86, 'S, M, L', 'Tốt'),
(87, 'S, M, L', 'Tốt'),
(88, 'S, M, L', 'Tốt'),
(89, 'S, M, L', 'Tốt'),
(90, 'S, M, L', 'Tốt'),
(91, 'S, M, L', 'Tốt'),
(92, 'S, M, L', 'Tốt');

--
-- Chỉ mục cho các bảng đã đổ
--

--
-- Chỉ mục cho bảng `baocao_huhong`
--
ALTER TABLE `baocao_huhong`
  ADD PRIMARY KEY (`BCHH_Ma`),
  ADD KEY `ix_bchh_trangthai_ngay` (`BCHH_TrangThai`,`BCHH_NgayBao`),
  ADD KEY `ix_bchh_dv` (`DV_Ma`),
  ADD KEY `fk_bchh_nv` (`NV_Ma`);

--
-- Chỉ mục cho bảng `cau_hinh`
--
ALTER TABLE `cau_hinh`
  ADD PRIMARY KEY (`CH_Khoa`);

--
-- Chỉ mục cho bảng `chat_hoi_thoai`
--
ALTER TABLE `chat_hoi_thoai`
  ADD PRIMARY KEY (`CHT_Ma`),
  ADD KEY `idx_cht_nguoidung` (`ND_Ma`),
  ADD KEY `idx_cht_nhanvien` (`NV_Ma`),
  ADD KEY `idx_cht_trangthai` (`CHT_TrangThai`,`CHT_NgayCapNhat`);

--
-- Chỉ mục cho bảng `chat_tin_nhan`
--
ALTER TABLE `chat_tin_nhan`
  ADD PRIMARY KEY (`CTN_Ma`),
  ADD KEY `idx_ctn_hoithoai` (`CHT_Ma`,`CTN_Ma`),
  ADD KEY `idx_ctn_nguoidung` (`ND_Ma`),
  ADD KEY `idx_ctn_nhanvien` (`NV_Ma`);

--
-- Chỉ mục cho bảng `chitietdon`
--
ALTER TABLE `chitietdon`
  ADD PRIMARY KEY (`CTD_Ma`),
  ADD KEY `ix_ctd_trung_lich` (`DV_Ma`,`CTD_BatDau`,`CTD_KetThuc`),
  ADD KEY `fk_ctd_ddl` (`DDL_Ma`);

--
-- Chỉ mục cho bảng `chitietdon_bophan`
--
ALTER TABLE `chitietdon_bophan`
  ADD PRIMARY KEY (`CTD_Ma`,`CTDBP_Ten`);

--
-- Chỉ mục cho bảng `dangnhap_thatbai`
--
ALTER TABLE `dangnhap_thatbai`
  ADD PRIMARY KEY (`DNTB_Ma`),
  ADD KEY `idx_email_tg` (`DNTB_Email`,`DNTB_ThoiGian`),
  ADD KEY `idx_ip_tg` (`DNTB_IP`,`DNTB_ThoiGian`);

--
-- Chỉ mục cho bảng `danhgia`
--
ALTER TABLE `danhgia`
  ADD PRIMARY KEY (`DG_Ma`),
  ADD UNIQUE KEY `uq_dg_don_dv` (`DDL_Ma`,`DV_Ma`),
  ADD KEY `fk_dg_nd` (`ND_Ma`),
  ADD KEY `fk_dg_dv` (`DV_Ma`);

--
-- Chỉ mục cho bảng `dichvu`
--
ALTER TABLE `dichvu`
  ADD PRIMARY KEY (`DV_Ma`),
  ADD KEY `ix_dv_loai` (`DV_Loai`,`DV_DangBan`);

--
-- Chỉ mục cho bảng `dichvu_kichco`
--
ALTER TABLE `dichvu_kichco`
  ADD PRIMARY KEY (`DVK_Ma`),
  ADD UNIQUE KEY `uq_dv_kichco` (`DV_Ma`,`DVK_Ten`),
  ADD KEY `ix_dvk_dv` (`DV_Ma`);

--
-- Chỉ mục cho bảng `dondatlich`
--
ALTER TABLE `dondatlich`
  ADD PRIMARY KEY (`DDL_Ma`),
  ADD KEY `ix_ddl_nd` (`ND_Ma`),
  ADD KEY `ix_ddl_trangthai` (`DDL_TrangThai`),
  ADD KEY `fk_ddl_nv` (`NV_Ma`),
  ADD KEY `fk_ddl_nv_ht` (`NV_MaHoanThanh`),
  ADD KEY `ix_ddl_hoantien` (`DDL_TrangThaiHoanTien`),
  ADD KEY `ix_ddl_nvhoantien` (`NV_MaHoanTien`);

--
-- Chỉ mục cho bảng `giohang`
--
ALTER TABLE `giohang`
  ADD PRIMARY KEY (`GH_Ma`),
  ADD KEY `ix_gh_nd` (`ND_Ma`),
  ADD KEY `fk_gh_dv` (`DV_Ma`);

--
-- Chỉ mục cho bảng `hinhanh`
--
ALTER TABLE `hinhanh`
  ADD PRIMARY KEY (`HA_Ma`),
  ADD KEY `fk_ha_dv` (`DV_Ma`);

--
-- Chỉ mục cho bảng `lichthue`
--
ALTER TABLE `lichthue`
  ADD PRIMARY KEY (`LT_Ma`),
  ADD UNIQUE KEY `uq_lt_dv_batdau` (`DV_Ma`,`LT_BatDau`);

--
-- Chỉ mục cho bảng `loai_nguoi_dung`
--
ALTER TABLE `loai_nguoi_dung`
  ADD PRIMARY KEY (`LND_Ma`),
  ADD UNIQUE KEY `uq_lnd_ten` (`LND_Ten`);

--
-- Chỉ mục cho bảng `ma_giam_gia`
--
ALTER TABLE `ma_giam_gia`
  ADD PRIMARY KEY (`MG_Ma`),
  ADD UNIQUE KEY `MG_Code` (`MG_Code`),
  ADD KEY `idx_code` (`MG_Code`);

--
-- Chỉ mục cho bảng `nguoidung`
--
ALTER TABLE `nguoidung`
  ADD PRIMARY KEY (`ND_Ma`),
  ADD UNIQUE KEY `uq_nd_email` (`ND_Email`),
  ADD KEY `fk_nd_lnd` (`LND_Ma`);

--
-- Chỉ mục cho bảng `nhanvien`
--
ALTER TABLE `nhanvien`
  ADD PRIMARY KEY (`NV_Ma`),
  ADD UNIQUE KEY `uq_nv_nd` (`ND_Ma`),
  ADD UNIQUE KEY `uq_nv_ma` (`NV_MaNhanVien`);

--
-- Chỉ mục cho bảng `phancong_tho_chup`
--
ALTER TABLE `phancong_tho_chup`
  ADD PRIMARY KEY (`PTC_Ma`),
  ADD UNIQUE KEY `uq_ptc_dichvu_tho` (`DV_Ma`,`NV_Ma`),
  ADD KEY `fk_ptc_nhanvien` (`NV_Ma`);

--
-- Chỉ mục cho bảng `phongchup`
--
ALTER TABLE `phongchup`
  ADD PRIMARY KEY (`DV_Ma`);

--
-- Chỉ mục cho bảng `phukien`
--
ALTER TABLE `phukien`
  ADD PRIMARY KEY (`DV_Ma`);

--
-- Chỉ mục cho bảng `thanhtoan`
--
ALTER TABLE `thanhtoan`
  ADD PRIMARY KEY (`TT_Ma`),
  ADD KEY `fk_tt_ddl` (`DDL_Ma`);

--
-- Chỉ mục cho bảng `thietbi`
--
ALTER TABLE `thietbi`
  ADD PRIMARY KEY (`DV_Ma`);

--
-- Chỉ mục cho bảng `trangphuc`
--
ALTER TABLE `trangphuc`
  ADD PRIMARY KEY (`DV_Ma`);

--
-- AUTO_INCREMENT cho các bảng đã đổ
--

--
-- AUTO_INCREMENT cho bảng `baocao_huhong`
--
ALTER TABLE `baocao_huhong`
  MODIFY `BCHH_Ma` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT cho bảng `chat_hoi_thoai`
--
ALTER TABLE `chat_hoi_thoai`
  MODIFY `CHT_Ma` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=21;

--
-- AUTO_INCREMENT cho bảng `chat_tin_nhan`
--
ALTER TABLE `chat_tin_nhan`
  MODIFY `CTN_Ma` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=137;

--
-- AUTO_INCREMENT cho bảng `chitietdon`
--
ALTER TABLE `chitietdon`
  MODIFY `CTD_Ma` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=53;

--
-- AUTO_INCREMENT cho bảng `dangnhap_thatbai`
--
ALTER TABLE `dangnhap_thatbai`
  MODIFY `DNTB_Ma` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=28;

--
-- AUTO_INCREMENT cho bảng `danhgia`
--
ALTER TABLE `danhgia`
  MODIFY `DG_Ma` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=22;

--
-- AUTO_INCREMENT cho bảng `dichvu`
--
ALTER TABLE `dichvu`
  MODIFY `DV_Ma` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=101;

--
-- AUTO_INCREMENT cho bảng `dichvu_kichco`
--
ALTER TABLE `dichvu_kichco`
  MODIFY `DVK_Ma` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=157;

--
-- AUTO_INCREMENT cho bảng `dondatlich`
--
ALTER TABLE `dondatlich`
  MODIFY `DDL_Ma` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=36;

--
-- AUTO_INCREMENT cho bảng `giohang`
--
ALTER TABLE `giohang`
  MODIFY `GH_Ma` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT cho bảng `hinhanh`
--
ALTER TABLE `hinhanh`
  MODIFY `HA_Ma` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT cho bảng `lichthue`
--
ALTER TABLE `lichthue`
  MODIFY `LT_Ma` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=226;

--
-- AUTO_INCREMENT cho bảng `loai_nguoi_dung`
--
ALTER TABLE `loai_nguoi_dung`
  MODIFY `LND_Ma` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT cho bảng `ma_giam_gia`
--
ALTER TABLE `ma_giam_gia`
  MODIFY `MG_Ma` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT cho bảng `nguoidung`
--
ALTER TABLE `nguoidung`
  MODIFY `ND_Ma` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=21;

--
-- AUTO_INCREMENT cho bảng `nhanvien`
--
ALTER TABLE `nhanvien`
  MODIFY `NV_Ma` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT cho bảng `phancong_tho_chup`
--
ALTER TABLE `phancong_tho_chup`
  MODIFY `PTC_Ma` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=37;

--
-- AUTO_INCREMENT cho bảng `thanhtoan`
--
ALTER TABLE `thanhtoan`
  MODIFY `TT_Ma` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=42;

--
-- Các ràng buộc cho các bảng đã đổ
--

--
-- Các ràng buộc cho bảng `baocao_huhong`
--
ALTER TABLE `baocao_huhong`
  ADD CONSTRAINT `fk_bchh_dv` FOREIGN KEY (`DV_Ma`) REFERENCES `dichvu` (`DV_Ma`),
  ADD CONSTRAINT `fk_bchh_nv` FOREIGN KEY (`NV_Ma`) REFERENCES `nhanvien` (`NV_Ma`);

--
-- Các ràng buộc cho bảng `chat_hoi_thoai`
--
ALTER TABLE `chat_hoi_thoai`
  ADD CONSTRAINT `fk_cht_nguoidung` FOREIGN KEY (`ND_Ma`) REFERENCES `nguoidung` (`ND_Ma`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_cht_nhanvien` FOREIGN KEY (`NV_Ma`) REFERENCES `nhanvien` (`NV_Ma`) ON DELETE SET NULL;

--
-- Các ràng buộc cho bảng `chat_tin_nhan`
--
ALTER TABLE `chat_tin_nhan`
  ADD CONSTRAINT `fk_ctn_hoithoai` FOREIGN KEY (`CHT_Ma`) REFERENCES `chat_hoi_thoai` (`CHT_Ma`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_ctn_nguoidung` FOREIGN KEY (`ND_Ma`) REFERENCES `nguoidung` (`ND_Ma`) ON DELETE SET NULL,
  ADD CONSTRAINT `fk_ctn_nhanvien` FOREIGN KEY (`NV_Ma`) REFERENCES `nhanvien` (`NV_Ma`) ON DELETE SET NULL;

--
-- Các ràng buộc cho bảng `chitietdon`
--
ALTER TABLE `chitietdon`
  ADD CONSTRAINT `fk_ctd_ddl` FOREIGN KEY (`DDL_Ma`) REFERENCES `dondatlich` (`DDL_Ma`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_ctd_dv` FOREIGN KEY (`DV_Ma`) REFERENCES `dichvu` (`DV_Ma`);

--
-- Các ràng buộc cho bảng `chitietdon_bophan`
--
ALTER TABLE `chitietdon_bophan`
  ADD CONSTRAINT `fk_ctdbp_ctd` FOREIGN KEY (`CTD_Ma`) REFERENCES `chitietdon` (`CTD_Ma`) ON DELETE CASCADE;

--
-- Các ràng buộc cho bảng `danhgia`
--
ALTER TABLE `danhgia`
  ADD CONSTRAINT `fk_dg_ddl` FOREIGN KEY (`DDL_Ma`) REFERENCES `dondatlich` (`DDL_Ma`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_dg_dv` FOREIGN KEY (`DV_Ma`) REFERENCES `dichvu` (`DV_Ma`),
  ADD CONSTRAINT `fk_dg_nd` FOREIGN KEY (`ND_Ma`) REFERENCES `nguoidung` (`ND_Ma`);

--
-- Các ràng buộc cho bảng `dichvu_kichco`
--
ALTER TABLE `dichvu_kichco`
  ADD CONSTRAINT `fk_dvk_dv` FOREIGN KEY (`DV_Ma`) REFERENCES `dichvu` (`DV_Ma`) ON DELETE CASCADE;

--
-- Các ràng buộc cho bảng `dondatlich`
--
ALTER TABLE `dondatlich`
  ADD CONSTRAINT `fk_ddl_nd` FOREIGN KEY (`ND_Ma`) REFERENCES `nguoidung` (`ND_Ma`),
  ADD CONSTRAINT `fk_ddl_nv` FOREIGN KEY (`NV_Ma`) REFERENCES `nhanvien` (`NV_Ma`),
  ADD CONSTRAINT `fk_ddl_nv_hoantien` FOREIGN KEY (`NV_MaHoanTien`) REFERENCES `nhanvien` (`NV_Ma`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_ddl_nv_ht` FOREIGN KEY (`NV_MaHoanThanh`) REFERENCES `nhanvien` (`NV_Ma`);

--
-- Các ràng buộc cho bảng `giohang`
--
ALTER TABLE `giohang`
  ADD CONSTRAINT `fk_gh_dv` FOREIGN KEY (`DV_Ma`) REFERENCES `dichvu` (`DV_Ma`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_gh_nd` FOREIGN KEY (`ND_Ma`) REFERENCES `nguoidung` (`ND_Ma`) ON DELETE CASCADE;

--
-- Các ràng buộc cho bảng `hinhanh`
--
ALTER TABLE `hinhanh`
  ADD CONSTRAINT `fk_ha_dv` FOREIGN KEY (`DV_Ma`) REFERENCES `dichvu` (`DV_Ma`) ON DELETE CASCADE;

--
-- Các ràng buộc cho bảng `lichthue`
--
ALTER TABLE `lichthue`
  ADD CONSTRAINT `fk_lt_dv` FOREIGN KEY (`DV_Ma`) REFERENCES `dichvu` (`DV_Ma`) ON DELETE CASCADE;

--
-- Các ràng buộc cho bảng `nguoidung`
--
ALTER TABLE `nguoidung`
  ADD CONSTRAINT `fk_nd_lnd` FOREIGN KEY (`LND_Ma`) REFERENCES `loai_nguoi_dung` (`LND_Ma`);

--
-- Các ràng buộc cho bảng `nhanvien`
--
ALTER TABLE `nhanvien`
  ADD CONSTRAINT `fk_nv_nd` FOREIGN KEY (`ND_Ma`) REFERENCES `nguoidung` (`ND_Ma`);

--
-- Các ràng buộc cho bảng `phancong_tho_chup`
--
ALTER TABLE `phancong_tho_chup`
  ADD CONSTRAINT `fk_ptc_dichvu` FOREIGN KEY (`DV_Ma`) REFERENCES `dichvu` (`DV_Ma`),
  ADD CONSTRAINT `fk_ptc_nhanvien` FOREIGN KEY (`NV_Ma`) REFERENCES `nhanvien` (`NV_Ma`);

--
-- Các ràng buộc cho bảng `phongchup`
--
ALTER TABLE `phongchup`
  ADD CONSTRAINT `fk_pc_dv` FOREIGN KEY (`DV_Ma`) REFERENCES `dichvu` (`DV_Ma`) ON DELETE CASCADE;

--
-- Các ràng buộc cho bảng `phukien`
--
ALTER TABLE `phukien`
  ADD CONSTRAINT `fk_pk_dv` FOREIGN KEY (`DV_Ma`) REFERENCES `dichvu` (`DV_Ma`) ON DELETE CASCADE;

--
-- Các ràng buộc cho bảng `thanhtoan`
--
ALTER TABLE `thanhtoan`
  ADD CONSTRAINT `fk_tt_ddl` FOREIGN KEY (`DDL_Ma`) REFERENCES `dondatlich` (`DDL_Ma`) ON DELETE CASCADE;

--
-- Các ràng buộc cho bảng `thietbi`
--
ALTER TABLE `thietbi`
  ADD CONSTRAINT `fk_tb_dv` FOREIGN KEY (`DV_Ma`) REFERENCES `dichvu` (`DV_Ma`) ON DELETE CASCADE;

--
-- Các ràng buộc cho bảng `trangphuc`
--
ALTER TABLE `trangphuc`
  ADD CONSTRAINT `fk_tp_dv` FOREIGN KEY (`DV_Ma`) REFERENCES `dichvu` (`DV_Ma`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
