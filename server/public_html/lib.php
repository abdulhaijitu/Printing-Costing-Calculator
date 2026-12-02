<?php
// Shared helpers for the pcc.ctweb.app payment + license backend.
// Secrets live in ../private/config.php (outside public_html).
declare(strict_types=1);

const PCC_PREFIX = 'PCC1-';
const BDPAY_CREATE = 'https://payment.bdpayment.online/api/payment/create';
const BDPAY_VERIFY = 'https://payment.bdpayment.online/api/payment/verify';

function cfg(): array {
    static $c = null;
    if ($c === null) {
        $f = dirname(__DIR__) . '/private/config.php';
        if (!is_file($f)) {
            http_response_code(500);
            exit('Server not configured.');
        }
        $c = require $f;
    }
    return $c;
}

function base_url(): string {
    return rtrim(cfg()['BASE_URL'], '/');
}

/** Device IDs look like 7K3F-Q9ZA (no 0/O/1/I). */
function normalise_device(string $s): string {
    return strtoupper(preg_replace('/\s+/', '', trim($s)));
}
function valid_device(string $id): bool {
    return (bool) preg_match('/^[A-HJ-NP-Z2-9]{4}-[A-HJ-NP-Z2-9]{4}$/', $id);
}

function b64url(string $bin): string {
    return rtrim(strtr(base64_encode($bin), '+/', '-_'), '=');
}

/** Issues a key exactly like tool/license.dart: sign("pcc-v1|DEVICE|YYYYMMDD"). */
function issue_key(string $deviceId, string $yyyymmdd): string {
    $seed = base64_decode(cfg()['LICENSE_SEED_B64'], true);
    if ($seed === false || strlen($seed) !== SODIUM_CRYPTO_SIGN_SEEDBYTES) {
        throw new RuntimeException('Bad LICENSE_SEED_B64');
    }
    $kp = sodium_crypto_sign_seed_keypair($seed);
    $sk = sodium_crypto_sign_secretkey($kp);
    $sig = sodium_crypto_sign_detached("pcc-v1|$deviceId|$yyyymmdd", $sk);
    return PCC_PREFIX . b64url($yyyymmdd . $sig);
}

function expiry_for_days(int $days): string {
    return (new DateTimeImmutable('now', new DateTimeZone('Asia/Dhaka')))
        ->modify("+$days days")->format('Ymd');
}

function plans(): array { return cfg()['PLANS']; }

function plan(string $id): ?array {
    $p = plans();
    return $p[$id] ?? null;
}

/** POST JSON to BD Pay with the brand key. Returns decoded array or null. */
function bdpay(string $url, array $body): ?array {
    $ch = curl_init($url);
    curl_setopt_array($ch, [
        CURLOPT_POST => true,
        CURLOPT_POSTFIELDS => json_encode($body, JSON_UNESCAPED_SLASHES),
        CURLOPT_HTTPHEADER => [
            'Content-Type: application/json',
            'Accept: application/json',
            'API-KEY: ' . cfg()['BDPAY_API_KEY'],
        ],
        CURLOPT_RETURNTRANSFER => true,
        CURLOPT_TIMEOUT => 25,
    ]);
    $raw = curl_exec($ch);
    $code = curl_getinfo($ch, CURLINFO_RESPONSE_CODE);
    curl_close($ch);
    if ($raw === false) return null;
    $j = json_decode((string) $raw, true);
    if (!is_array($j)) {
        error_log("bdpay non-json ($code): " . substr((string) $raw, 0, 300));
        return null;
    }
    return $j;
}

/** Append-only JSON-lines store in ../private/licenses.jsonl, with locking. */
function store_path(): string { return dirname(__DIR__) . '/private/licenses.jsonl'; }

function store_find(string $txn): ?array {
    $p = store_path();
    if (!is_file($p)) return null;
    $fh = fopen($p, 'r');
    flock($fh, LOCK_SH);
    $found = null;
    while (($line = fgets($fh)) !== false) {
        $r = json_decode($line, true);
        if (is_array($r) && ($r['txn'] ?? '') === $txn) { $found = $r; }
    }
    flock($fh, LOCK_UN);
    fclose($fh);
    return $found;
}

function store_append(array $row): void {
    $fh = fopen(store_path(), 'a');
    flock($fh, LOCK_EX);
    fwrite($fh, json_encode($row, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES) . "\n");
    flock($fh, LOCK_UN);
    fclose($fh);
}

/**
 * Verifies a BD Pay transaction and, if paid, issues (or re-returns) the key.
 * Returns ['ok'=>bool, 'status'=>..., 'key'=>?, 'device'=>?, 'expires'=>?, 'msg'=>?]
 */
function settle(string $txn): array {
    $txn = trim($txn);
    if ($txn === '' || strlen($txn) > 64) return ['ok' => false, 'status' => 'bad_txn'];

    if ($prev = store_find($txn)) {
        return ['ok' => true, 'status' => 'COMPLETED', 'key' => $prev['key'],
                'device' => $prev['device'], 'expires' => $prev['expires'], 'reused' => true];
    }

    $v = bdpay(BDPAY_VERIFY, ['transaction_id' => $txn]);
    if ($v === null) return ['ok' => false, 'status' => 'gateway_error'];
    $status = strtoupper((string) ($v['status'] ?? ''));
    if ($status !== 'COMPLETED') {
        return ['ok' => false, 'status' => $status ?: 'unknown', 'raw' => $v];
    }

    $meta = $v['metadata'] ?? [];
    if (is_string($meta)) $meta = json_decode($meta, true) ?: [];
    $device = normalise_device((string) ($meta['device'] ?? ''));
    $planId = (string) ($meta['plan'] ?? '');
    $pl = plan($planId);
    if (!valid_device($device) || $pl === null) {
        return ['ok' => false, 'status' => 'bad_metadata', 'raw' => $v];
    }
    $paid = (float) ($v['amount'] ?? 0);
    if ($paid + 0.001 < (float) $pl['price']) {
        return ['ok' => false, 'status' => 'underpaid', 'paid' => $paid, 'due' => $pl['price']];
    }

    $exp = expiry_for_days((int) $pl['days']);
    $key = issue_key($device, $exp);
    store_append([
        'issued' => date('c'), 'txn' => $txn, 'device' => $device, 'plan' => $planId,
        'amount' => $paid, 'method' => $v['payment_method'] ?? null,
        'expires' => $exp, 'key' => $key,
    ]);
    return ['ok' => true, 'status' => 'COMPLETED', 'key' => $key, 'device' => $device, 'expires' => $exp];
}

function h(string $s): string { return htmlspecialchars($s, ENT_QUOTES, 'UTF-8'); }

function page_head(string $title): string {
    return '<!DOCTYPE html><html lang="bn"><head><meta charset="utf-8">'
        . '<meta name="viewport" content="width=device-width, initial-scale=1">'
        . '<title>' . h($title) . '</title><style>'
        . 'body{font-family:-apple-system,"Segoe UI",Roboto,"Noto Sans Bengali",sans-serif;max-width:560px;margin:2rem auto;padding:0 1.25rem;line-height:1.7;color:#222}'
        . 'h1{font-size:1.4rem}.btn{display:inline-block;background:#1a73e8;color:#fff;text-decoration:none;padding:.8rem 1.4rem;border-radius:8px;font-weight:600;border:0;font-size:1rem;cursor:pointer}'
        . '.key{font-family:ui-monospace,Consolas,monospace;font-size:.95rem;background:#f3f3f3;padding:.8rem;border-radius:8px;word-break:break-all;user-select:all}'
        . '.meta{color:#555;font-size:.9rem}.err{background:#fde8e8;border:1px solid #f5b5b5;padding:.8rem;border-radius:8px}'
        . 'input,select{font-size:1rem;padding:.6rem;border:1px solid #bbb;border-radius:6px;width:100%;box-sizing:border-box;margin:.3rem 0 .9rem}'
        . '</style></head><body>';
}
