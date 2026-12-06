<?php
/**
 * config/ai.local.example.php
 * Mẫu file cấu hình bí mật. Sao chép thành config/ai.local.php rồi điền khóa thật.
 * KHÔNG commit config/ai.local.php lên git.
 *
 * Có thể đặt khóa trong biến môi trường thay cho file này:
 *   GROQ_API_KEY, GEMINI_API_KEY, OPENROUTER_API_KEY
 */
return [
    // Thứ tự thử: 'groq' | 'gemini' | 'openrouter' | 'auto'
    'primary' => 'auto',
    'fallbacks' => ['gemini', 'groq', 'openrouter'],

    'groq' => [
        'api_key' => 'DAN_KHOA_GROQ_VAO_DAY',
        'model' => 'openai/gpt-oss-120b',
    ],

    'gemini' => [
        'api_key' => 'DAN_KHOA_GEMINI_VAO_DAY',
        'model' => 'gemini-3.5-flash-lite',
    ],

    'openrouter' => [
        'api_key' => 'DAN_KHOA_OPENROUTER_VAO_DAY',
        'model' => 'meta-llama/llama-3.3-70b-instruct:free',
    ],
];
