<?php
/**
 * services/AIProviderInterface.php
 * Hợp đồng chung cho mọi nhà cung cấp AI.
 * Nhờ interface này, đổi Groq/Gemini/OpenRouter chỉ cần cấu hình, không sửa chat_api.
 */

interface AIProviderInterface
{
    /** Mã provider: groq | gemini | openrouter */
    public function ma(): string;

    /** Có đủ khóa cấu hình để gọi hay không. */
    public function san_sang(): bool;

    /**
     * Gọi mô hình với danh sách tin nhắn chuẩn:
     * [['role' => 'system'|'user'|'assistant', 'content' => '...'], ...]
     *
     * Trả về:
     *  - ['ok' => true,  'text' => '...', 'provider' => 'groq']
     *  - ['ok' => false, 'loai_loi' => 'timeout'|'http'|'json'|'empty', 'status' => 429, 'thong_bao' => '...']
     */
    public function goi(array $messages, array $tuyChon = []): array;
}
