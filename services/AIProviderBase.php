<?php
/**
 * services/AIProviderBase.php
 * Phần dùng chung: đọc cấu hình, gửi JSON bằng cURL, chuẩn hóa lỗi.
 * Không chứa API Key trong log hay thông báo trả về.
 */

require_once __DIR__ . '/AIProviderInterface.php';

abstract class AIProviderBase implements AIProviderInterface
{
    protected array $cauHinh;

    public function __construct(array $cauHinh)
    {
        $this->cauHinh = $cauHinh;
    }

    public function ma(): string
    {
        return (string) ($this->cauHinh['ma'] ?? '');
    }

    public function san_sang(): bool
    {
        $khoa = trim((string) ($this->cauHinh['api_key'] ?? ''));
        $model = trim((string) ($this->cauHinh['model'] ?? ''));

        if ($khoa === '' || $model === '') {
            return false;
        }

        // Bỏ qua khóa mẫu còn để nguyên trong file cấu hình (tránh gọi mạng bằng khóa giả).
        $khoaThuong = strtolower($khoa);
        foreach (['dan_khoa', 'vao_day', 'your_', 'changeme', 'placeholder', 'xxx'] as $moi) {
            if (str_contains($khoaThuong, $moi)) {
                return false;
            }
        }

        return true;
    }

    /**
     * Gửi POST JSON. Trả về mảng thống nhất, không ném exception ra ngoài.
     */
    protected function gui_json(string $url, array $headers, array $body, array $tuyChon = []): array
    {
        if (!function_exists('curl_init')) {
            return ['ok' => false, 'loai_loi' => 'curl', 'status' => 0, 'thong_bao' => 'Máy chủ chưa bật cURL.'];
        }

        $timeout = (int) ($tuyChon['timeout'] ?? 18);
        $connectTimeout = (int) ($tuyChon['connect_timeout'] ?? 5);

        $ch = curl_init($url);
        if ($ch === false) {
            return ['ok' => false, 'loai_loi' => 'curl', 'status' => 0, 'thong_bao' => 'Không khởi tạo được cURL.'];
        }

        $headers[] = 'Content-Type: application/json';
        $headers[] = 'Accept: application/json';

        curl_setopt_array($ch, [
            CURLOPT_RETURNTRANSFER => true,
            CURLOPT_POST => true,
            CURLOPT_HTTPHEADER => $headers,
            CURLOPT_POSTFIELDS => json_encode($body, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES),
            CURLOPT_CONNECTTIMEOUT => $connectTimeout,
            CURLOPT_TIMEOUT => $timeout,
            CURLOPT_SSL_VERIFYPEER => true,
            CURLOPT_SSL_VERIFYHOST => 2,
        ]);

        $raw = curl_exec($ch);
        $status = (int) curl_getinfo($ch, CURLINFO_HTTP_CODE);
        $errNo = (int) curl_errno($ch);
        $error = (string) curl_error($ch);
        curl_close($ch);

        if ($errNo === CURLE_OPERATION_TIMEDOUT) {
            return ['ok' => false, 'loai_loi' => 'timeout', 'status' => $status, 'thong_bao' => 'Nhà cung cấp AI phản hồi quá lâu.'];
        }

        if ($raw === false || $errNo !== 0) {
            return ['ok' => false, 'loai_loi' => 'network', 'status' => $status, 'thong_bao' => 'Không kết nối được nhà cung cấp AI.'];
        }

        $json = json_decode((string) $raw, true);
        if ($status < 200 || $status >= 300) {
            $chiTiet = is_array($json) ? $this->trich_loi_api($json) : '';
            return [
                'ok' => false,
                'loai_loi' => $status === 429 ? '429' : ($status >= 500 ? '5xx' : 'http'),
                'status' => $status,
                'thong_bao' => 'Nhà cung cấp AI trả về HTTP ' . $status . ($chiTiet !== '' ? ': ' . $chiTiet : ''),
                'raw' => mb_substr((string) $raw, 0, 800, 'UTF-8'),
            ];
        }

        if (!is_array($json)) {
            return ['ok' => false, 'loai_loi' => 'json', 'status' => $status, 'thong_bao' => 'Phản hồi AI không phải JSON hợp lệ.'];
        }

        return ['ok' => true, 'status' => $status, 'json' => $json];
    }

    /** Rút thông điệp lỗi ngắn gọn từ JSON của nhà cung cấp (không chứa khóa). */
    protected function trich_loi_api(array $json): string
    {
        $ung_vien = [
            $json['error']['message'] ?? null,
            $json['message'] ?? null,
            $json['error'] ?? null,
        ];
        foreach ($ung_vien as $gia_tri) {
            if (is_string($gia_tri) && trim($gia_tri) !== '') {
                return mb_substr(trim($gia_tri), 0, 300, 'UTF-8');
            }
        }
        return '';
    }

    /** Chuẩn hóa nhiệt độ và số token đầu ra. */
    protected function tham_so_sinh(array $tuyChon): array
    {
        return [
            'temperature' => isset($tuyChon['temperature']) ? (float) $tuyChon['temperature'] : 0.55,
            'max_tokens' => isset($tuyChon['max_tokens']) ? (int) $tuyChon['max_tokens'] : 700,
        ];
    }
}
