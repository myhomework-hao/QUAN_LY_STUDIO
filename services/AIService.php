<?php
/**
 * services/AIService.php
 * Điều phối provider: gọi AI chính, lỗi thì mới gọi AI dự phòng (tuần tự).
 * Không gọi song song, không giữ transaction CSDL trong lúc gọi mạng.
 */

require_once __DIR__ . '/GroqProvider.php';
require_once __DIR__ . '/GeminiProvider.php';
require_once __DIR__ . '/OpenRouterProvider.php';

class AIService
{
    private array $cauHinh;
    /** @var array<string, AIProviderInterface> */
    private array $providers = [];
    private array $loi = [];

    public function __construct(?array $cauHinh = null)
    {
        if ($cauHinh === null) {
            $cauHinh = require __DIR__ . '/../config/ai.php';
        }
        $this->cauHinh = is_array($cauHinh) ? $cauHinh : [];

        $ds = $this->cauHinh['providers'] ?? [];
        if (isset($ds['groq'])) {
            $this->providers['groq'] = new GroqProvider($ds['groq']);
        }
        if (isset($ds['gemini'])) {
            $this->providers['gemini'] = new GeminiProvider($ds['gemini']);
        }
        if (isset($ds['openrouter'])) {
            $this->providers['openrouter'] = new OpenRouterProvider($ds['openrouter']);
        }
    }

    public static function tu_cau_hinh(?array $cauHinh = null): self
    {
        return new self($cauHinh);
    }

    /** Danh sách provider đã có đủ khóa, theo thứ tự sẽ thử. */
    public function danh_sach_kha_dung(): array
    {
        $ket_qua = [];
        foreach ($this->thu_tu() as $ma) {
            if (isset($this->providers[$ma]) && $this->providers[$ma]->san_sang()) {
                $ket_qua[] = $ma;
            }
        }
        return $ket_qua;
    }

    public function co_provider(): bool
    {
        return $this->danh_sach_kha_dung() !== [];
    }

    private function thu_tu(): array
    {
        $primary = (string) ($this->cauHinh['primary'] ?? 'auto');
        $auto = $this->cauHinh['auto_order'] ?? ['groq', 'gemini', 'openrouter'];

        $thu_tu = [];
        if ($primary !== '' && $primary !== 'auto') {
            $thu_tu[] = $primary;
        } else {
            foreach ($auto as $ma) {
                $thu_tu[] = (string) $ma;
            }
        }

        foreach (($this->cauHinh['fallbacks'] ?? []) as $ma) {
            $thu_tu[] = (string) $ma;
        }

        // Giữ thứ tự xuất hiện, bỏ trùng.
        return array_values(array_unique($thu_tu));
    }

    /**
     * Trả lời một lượt hội thoại.
     * @return array{ok:bool,text?:string,provider?:string,loai_loi?:string,thong_bao?:string,da_thu?:array}
     */
    public function tra_loi(array $messages, array $tuyChon = []): array
    {
        $khaDung = $this->danh_sach_kha_dung();
        if (!$khaDung) {
            return [
                'ok' => false,
                'loai_loi' => 'chua_cau_hinh',
                'thong_bao' => 'Chưa cấu hình API Key cho nhà cung cấp AI nào.',
                'da_thu' => [],
            ];
        }

        $toiDa = max(1, (int) ($this->cauHinh['max_attempts'] ?? 2));
        $daThu = [];
        $this->loi = [];

        foreach (array_slice($khaDung, 0, $toiDa) as $ma) {
            $daThu[] = $ma;
            $tuyChonGoi = [
                'timeout' => (int) ($this->cauHinh['timeout'] ?? 18),
                'connect_timeout' => (int) ($this->cauHinh['connect_timeout'] ?? 5),
                'temperature' => (float) ($tuyChon['temperature'] ?? $this->cauHinh['temperature'] ?? 0.55),
                'max_tokens' => (int) ($tuyChon['max_tokens'] ?? $this->cauHinh['max_tokens'] ?? 700),
            ];

            $kq = $this->providers[$ma]->goi($messages, $tuyChonGoi);

            if (!empty($kq['ok'])) {
                return [
                    'ok' => true,
                    'text' => (string) $kq['text'],
                    'provider' => $ma,
                    'da_thu' => $daThu,
                ];
            }

            $this->loi[$ma] = $kq;
            error_log('AI provider ' . $ma . ' loi: ' . ($kq['loai_loi'] ?? '?') . ' - ' . ($kq['thong_bao'] ?? ''));
        }

        $cuoi = end($this->loi);
        return [
            'ok' => false,
            'loai_loi' => (string) ($cuoi['loai_loi'] ?? 'unknown'),
            'thong_bao' => (string) ($cuoi['thong_bao'] ?? 'Tất cả nhà cung cấp AI đều lỗi.'),
            'da_thu' => $daThu,
        ];
    }

    public function loi_gan_nhat(): array
    {
        return $this->loi;
    }

    public function cau_hinh(): array
    {
        return $this->cauHinh;
    }
}
