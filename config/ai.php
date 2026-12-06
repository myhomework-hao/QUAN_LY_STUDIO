<?php
/**
 * config/ai.php
 * Cấu hình trung tâm cho trợ lý AI của VIBE STUDIO.
 *
 * KHÔNG đặt API Key thật trong file này (file được commit lên git).
 * Thứ tự lấy khóa:
 *   1. Biến môi trường (GROQ_API_KEY, GEMINI_API_KEY, OPENROUTER_API_KEY).
 *   2. File bí mật config/ai.local.php (đã nằm trong .gitignore).
 *
 * File này chỉ TRẢ VỀ mảng cấu hình, không gọi mạng, không in khóa ra ngoài.
 */

$localPath = __DIR__ . '/ai.local.php';
$local = [];
if (is_file($localPath)) {
    $tam = require $localPath;
    if (is_array($tam)) {
        $local = $tam;
    }
}

// Đọc biến môi trường, có hỗ trợ $_ENV/$_SERVER khi getenv() bị tắt.
$env = static function (string $khoa, $mac_dinh = null) {
    $gia_tri = getenv($khoa);
    if ($gia_tri === false || $gia_tri === '') {
        $gia_tri = $_ENV[$khoa] ?? $_SERVER[$khoa] ?? null;
    }
    return ($gia_tri === null || $gia_tri === '') ? $mac_dinh : $gia_tri;
};

// Lấy giá trị lồng nhau trong file cấu hình bí mật.
$lay = static function (array $duong_dan, $mac_dinh = null) use ($local) {
    $hien_tai = $local;
    foreach ($duong_dan as $khoa) {
        if (!is_array($hien_tai) || !array_key_exists($khoa, $hien_tai)) {
            return $mac_dinh;
        }
        $hien_tai = $hien_tai[$khoa];
    }
    return ($hien_tai === '' || $hien_tai === null) ? $mac_dinh : $hien_tai;
};

// Tương thích file ai.local.php kiểu cũ: ['api_key'=>..., 'model'=>..., 'api_url'=>...]
$geminiKeyCu = trim((string) $lay(['api_key'], ''));
$geminiModelCu = trim((string) $lay(['model'], ''));
$geminiUrlCu = trim((string) $lay(['api_url'], ''));

$providers = [
    'groq' => [
        'ma' => 'groq',
        'ten' => 'Groq',
        'api_key' => trim((string) $env('GROQ_API_KEY', $lay(['groq', 'api_key'], ''))),
        'model' => trim((string) $env('GROQ_MODEL', $lay(['groq', 'model'], 'openai/gpt-oss-120b'))),
        'api_url' => trim((string) $env('GROQ_API_URL', $lay(['groq', 'api_url'], 'https://api.groq.com/openai/v1/chat/completions'))),
    ],
    'gemini' => [
        'ma' => 'gemini',
        'ten' => 'Google Gemini',
        'api_key' => trim((string) $env('GEMINI_API_KEY', $lay(['gemini', 'api_key'], $geminiKeyCu))),
        'model' => trim((string) $env('GEMINI_MODEL', $lay(['gemini', 'model'], $geminiModelCu !== '' ? $geminiModelCu : 'gemini-3.5-flash-lite'))),
        // Để trống = dùng endpoint chuẩn generateContent. Giữ tương thích endpoint /interactions cũ.
        'api_url' => trim((string) $env('GEMINI_API_URL', $lay(['gemini', 'api_url'], $geminiUrlCu))),
    ],
    'openrouter' => [
        'ma' => 'openrouter',
        'ten' => 'OpenRouter',
        'api_key' => trim((string) $env('OPENROUTER_API_KEY', $lay(['openrouter', 'api_key'], ''))),
        'model' => trim((string) $env('OPENROUTER_MODEL', $lay(['openrouter', 'model'], 'meta-llama/llama-3.3-70b-instruct:free'))),
        'api_url' => trim((string) $env('OPENROUTER_API_URL', $lay(['openrouter', 'api_url'], 'https://openrouter.ai/api/v1/chat/completions'))),
        'site_url' => (string) $env('OPENROUTER_SITE_URL', $lay(['openrouter', 'site_url'], 'http://localhost/QUAN_LY_STUDIO/')),
        'site_name' => (string) $env('OPENROUTER_SITE_NAME', $lay(['openrouter', 'site_name'], 'VIBE STUDIO')),
    ],
];

// "auto" = thử theo thứ tự tự động, bỏ qua nhà cung cấp chưa có khóa.
$primary = trim((string) $env('AI_PRIMARY', $lay(['primary'], 'auto')));
$fallbackRaw = $env('AI_FALLBACKS', $lay(['fallbacks'], ['gemini', 'groq', 'openrouter']));
if (is_string($fallbackRaw)) {
    $fallback = array_values(array_filter(array_map('trim', explode(',', $fallbackRaw))));
} elseif (is_array($fallbackRaw)) {
    $fallback = array_values(array_filter(array_map('trim', $fallbackRaw)));
} else {
    $fallback = ['gemini', 'groq', 'openrouter'];
}

return [
    // 'auto' hoặc 'groq' | 'gemini' | 'openrouter'
    'primary' => $primary !== '' ? $primary : 'auto',
    'fallbacks' => $fallback,
    // Thứ tự thử khi primary = auto (chỉ provider có khóa mới được gọi).
    'auto_order' => ['gemini', 'groq', 'openrouter'],
    // Số provider tối đa gọi cho một câu hỏi (không gọi song song).
    'max_attempts' => max(1, (int) $env('AI_MAX_ATTEMPTS', 2)),
    'timeout' => max(5, (int) $env('AI_TIMEOUT', 18)),
    'connect_timeout' => max(2, (int) $env('AI_CONNECT_TIMEOUT', 5)),
    'temperature' => (float) $env('AI_TEMPERATURE', 0.55),
    'max_tokens' => max(200, (int) $env('AI_MAX_TOKENS', 700)),
    // Giới hạn ngữ cảnh gửi lên AI (số tin nhắn cũ + số ký tự mỗi tin).
    'history_limit' => max(2, (int) $env('AI_HISTORY_LIMIT', 10)),
    'history_message_chars' => max(200, (int) $env('AI_HISTORY_MESSAGE_CHARS', 1000)),
    'message_max_chars' => max(200, (int) $env('AI_MESSAGE_MAX_CHARS', 2000)),
    // Giới hạn số lần gọi AI của một khách trong 1 phút (đếm trong CSDL).
    'rate_limit_per_minute' => max(1, (int) $env('AI_RATE_LIMIT', 12)),
    'providers' => $providers,
    'system_prompt_file' => __DIR__ . '/../includes/ai_system_prompt.php',
];
