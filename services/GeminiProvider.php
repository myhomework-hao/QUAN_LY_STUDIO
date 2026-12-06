<?php
/**
 * services/GeminiProvider.php
 * Google Gemini:
 *  - Endpoint chuẩn: /v1beta/models/{model}:generateContent
 *  - Tương thích endpoint /interactions cũ nếu config/ai.local.php đang dùng.
 */

require_once __DIR__ . '/AIProviderBase.php';

class GeminiProvider extends AIProviderBase
{
    public function goi(array $messages, array $tuyChon = []): array
    {
        if (!$this->san_sang()) {
            return ['ok' => false, 'loai_loi' => 'config', 'status' => 0, 'thong_bao' => 'Gemini chưa có API Key hoặc model.'];
        }

        $url = trim((string) ($this->cauHinh['api_url'] ?? ''));
        $laInteractions = $url !== '' && str_contains($url, '/interactions');

        $headers = ['x-goog-api-key: ' . (string) $this->cauHinh['api_key']];
        $sinh = $this->tham_so_sinh($tuyChon);

        if ($laInteractions) {
            // Giữ tương thích cấu hình cũ: gộp lịch sử thành văn bản đầu vào.
            $body = [
                'model' => (string) $this->cauHinh['model'],
                'input' => $this->gop_van_ban($messages),
                'generation_config' => [
                    'max_output_tokens' => $sinh['max_tokens'],
                    'temperature' => $sinh['temperature'],
                ],
            ];
        } else {
            $heThong = [];
            $noiDung = [];
            foreach ($messages as $tin) {
                $vaiTro = (string) ($tin['role'] ?? 'user');
                $chu = (string) ($tin['content'] ?? '');
                if ($chu === '') {
                    continue;
                }
                if ($vaiTro === 'system') {
                    $heThong[] = $chu;
                    continue;
                }
                $noiDung[] = [
                    'role' => $vaiTro === 'assistant' ? 'model' : 'user',
                    'parts' => [['text' => $chu]],
                ];
            }

            if ($url === '') {
                $model = rawurlencode((string) $this->cauHinh['model']);
                $url = 'https://generativelanguage.googleapis.com/v1beta/models/' . $model . ':generateContent';
            }

            $body = [
                'contents' => $noiDung,
                'generationConfig' => [
                    'temperature' => $sinh['temperature'],
                    'maxOutputTokens' => $sinh['max_tokens'],
                    'topP' => 0.9,
                ],
            ];
            if ($heThong) {
                $body['systemInstruction'] = ['parts' => [['text' => implode("\n\n", $heThong)]]];
            }
        }

        $kq = $this->gui_json($url, $headers, $body, $tuyChon);
        if (!$kq['ok']) {
            return $kq;
        }

        $json = $kq['json'];
        $text = '';

        if (isset($json['output_text']) && is_string($json['output_text'])) {
            $text = $json['output_text'];
        }

        foreach (($json['candidates'][0]['content']['parts'] ?? []) as $part) {
            if (isset($part['text']) && is_string($part['text'])) {
                $text .= $part['text'];
            }
        }

        if ($text === '') {
            foreach (($json['steps'] ?? []) as $step) {
                foreach (($step['content'] ?? []) as $content) {
                    if (($content['type'] ?? '') === 'text' && isset($content['text'])) {
                        $text .= (string) $content['text'];
                    }
                }
            }
        }

        $text = trim($text);
        if ($text === '') {
            return ['ok' => false, 'loai_loi' => 'empty', 'status' => $kq['status'], 'thong_bao' => 'Gemini trả về câu trả lời rỗng.'];
        }

        return ['ok' => true, 'text' => $text, 'provider' => 'gemini'];
    }

    /** Gộp system + lịch sử + câu hỏi thành một khối văn bản cho endpoint cũ. */
    private function gop_van_ban(array $messages): string
    {
        $dong = [];
        foreach ($messages as $tin) {
            $vaiTro = (string) ($tin['role'] ?? 'user');
            $nhan = $vaiTro === 'system' ? 'HƯỚNG DẪN' : ($vaiTro === 'assistant' ? 'TRỢ LÝ' : 'KHÁCH');
            $dong[] = $nhan . ': ' . (string) ($tin['content'] ?? '');
        }
        return implode("\n\n", $dong);
    }
}
