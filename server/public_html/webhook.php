<?php
// BD Pay webhook (form-encoded, unsigned). We never trust it directly:
// settle() re-verifies with the gateway before issuing anything.
declare(strict_types=1);
require __DIR__ . '/lib.php';

$txn = (string) ($_POST['transactionId'] ?? $_POST['transaction_id'] ?? '');
if ($txn === '') { http_response_code(400); exit('missing transactionId'); }
$r = settle($txn);
error_log('webhook ' . $txn . ' -> ' . ($r['status'] ?? '?'));
echo 'OK';
