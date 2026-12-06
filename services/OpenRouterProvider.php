<?php
/**
 * services/OpenRouterProvider.php
 * OpenRouter dùng API tương thích OpenAI; model miễn phí cấu hình trong config/ai.php.
 */

require_once __DIR__ . '/AIProviderBase.php';

class OpenRouterProvider extends AIProviderBase
{
    public function goi(array $messages, array $tuyChon = []): array
    {
        if (!$this->san_sang()) {
            return ['ok' => false, 'loai_loi' => 'config', 'status' => 0, 'thong_bao' => 'OpenRouter chưa có API Key hoặc model.'];
        }

        $url = (string) ($this->cauHinh['api_url'] ?? 'https://openrouter.ai/api/v1/chat/completions');
        $sinh = $this->tham_so_sinh($tuyChon);

        $headers = [
            'Authorization: Bearer ' . (string) $this->cauHinh['api_key'],
            'HTTP-Referer: ' . (string) ($this->cauHinh['site_url'] ?? 'http://localhost/'),
            'X-Title: ' . (string) ($this->cauHinh['site_name'] ?? 'VIBE STUDIO'),
        ];

        $body = [
            'model' => (string) $this->cauHinh['model'],
            'messages' => $messages,
            'temperature' => $sinh['temperature'],
            'max_tokens' => $sinh['max_tokens'],
            'stream' => false,
        ];

        $kq = $this->gui_json($url, $headers, $body, $tuyChon);
        if (!$kq['ok']) {
            return $kq;
        }

        $text = $kq['json']['choices'][0]['message']['content'] ?? '';
        $text = is_string($text) ? trim($text) : '';
        if ($text === '') {
            return ['ok' => false, 'loai_loi' => 'empty', 'status' => $kq['status'], 'thong_bao' => 'OpenRouter trả về câu trả lời rỗng.'];
        }

        return ['ok' => true, 'text' => $text, 'provider' => 'openrouter'];
    }
}
