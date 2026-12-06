<?php
/**
 * services/GroqProvider.php
 * Groq dùng API tương thích OpenAI: /openai/v1/chat/completions.
 */

require_once __DIR__ . '/AIProviderBase.php';

class GroqProvider extends AIProviderBase
{
    public function goi(array $messages, array $tuyChon = []): array
    {
        if (!$this->san_sang()) {
            return ['ok' => false, 'loai_loi' => 'config', 'status' => 0, 'thong_bao' => 'Groq chưa có API Key hoặc model.'];
        }

        $url = (string) ($this->cauHinh['api_url'] ?? 'https://api.groq.com/openai/v1/chat/completions');
        $model = (string) ($this->cauHinh['model'] ?? 'openai/gpt-oss-120b');
        $sinh = $this->tham_so_sinh($tuyChon);

        $body = [
            'model' => $model,
            'messages' => $messages,
            'temperature' => $sinh['temperature'],
            'max_tokens' => $sinh['max_tokens'],
            'top_p' => 0.9,
            'stream' => false,
        ];

        $kq = $this->gui_json(
            $url,
            ['Authorization: Bearer ' . (string) $this->cauHinh['api_key']],
            $body,
            $tuyChon
        );

        if (!$kq['ok']) {
            return $kq;
        }

        $text = $kq['json']['choices'][0]['message']['content'] ?? '';
        $text = is_string($text) ? trim($text) : '';
        if ($text === '') {
            return ['ok' => false, 'loai_loi' => 'empty', 'status' => $kq['status'], 'thong_bao' => 'Groq trả về câu trả lời rỗng.'];
        }

        return ['ok' => true, 'text' => $text, 'provider' => 'groq'];
    }
}
