<?php
// Non-secret self-check: /health.php
declare(strict_types=1);
header('Content-Type: text/plain; charset=utf-8');
$priv = dirname(__DIR__) . '/private';
echo 'php      : ' . PHP_VERSION . "\n";
echo 'sodium   : ' . (function_exists('sodium_crypto_sign_detached') ? 'yes' : 'NO') . "\n";
echo 'curl     : ' . (function_exists('curl_init') ? 'yes' : 'NO') . "\n";
echo 'private/ : ' . (is_dir($priv) ? 'exists' : 'MISSING') . ', writable ' . (is_writable($priv) ? 'yes' : 'NO') . "\n";
echo 'config   : ' . (is_file("$priv/config.php") ? 'present' : 'MISSING') . "\n";
if (is_file("$priv/config.php")) {
    $c = require "$priv/config.php";
    echo 'api key  : ' . (!empty($c['BDPAY_API_KEY']) && $c['BDPAY_API_KEY'] !== 'PUT-YOUR-BRAND-KEY-HERE' ? 'set' : 'NOT SET') . "\n";
    echo 'seed     : ' . (strlen((string) base64_decode($c['LICENSE_SEED_B64'] ?? '', true)) === 32 ? 'ok' : 'BAD') . "\n";
    echo 'plans    : ' . implode(', ', array_map(fn($k, $p) => "$k=৳{$p['price']}/{$p['days']}d", array_keys($c['PLANS']), $c['PLANS'])) . "\n";
}
// Signing self-test, only for throwaway device ids like TEST-AB12 (never a real phone).
$d = strtoupper((string) ($_GET['selftest'] ?? ''));
if (preg_match('/^TEST-[A-HJ-NP-Z2-9]{4}$/', $d)) {
    require __DIR__ . '/lib.php';
    echo "selftest : $d -> " . issue_key($d, '20300101') . "\n";
}
