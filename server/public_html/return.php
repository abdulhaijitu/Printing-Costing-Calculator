<?php
// BD Pay sends the customer back here: ?transactionId=...&status=completed|pending|failed
declare(strict_types=1);
require __DIR__ . '/lib.php';

$txn = (string) ($_GET['transactionId'] ?? $_GET['transaction_id'] ?? '');
$r = settle($txn);

echo page_head('লাইসেন্স কী — Printing Costing Calculator');
if ($r['ok']) {
    $key = $r['key'];
    $exp = $r['expires'];
    $expNice = substr($exp, 6, 2) . '/' . substr($exp, 4, 2) . '/' . substr($exp, 0, 4);
    echo '<h1>পেমেন্ট সফল ✓</h1>';
    echo '<p>ডিভাইস <strong>' . h($r['device']) . '</strong> · মেয়াদ <strong>' . h($expNice) . '</strong></p>';
    echo '<p>আপনার লাইসেন্স কী:</p><div class="key" id="k">' . h($key) . '</div>';
    echo '<p><button class="btn" onclick="navigator.clipboard.writeText(document.getElementById(\'k\').textContent).then(()=>this.textContent=\'কপি হয়েছে ✓\')">কী কপি করুন</button> ';
    echo '<a class="btn" style="background:#188038" href="pcc://activate?key=' . rawurlencode($key) . '">অ্যাপে বসান</a></p>';
    echo '<p class="meta">অ্যাপে "প্রো-তে আপগ্রেড" পেজে কী বসিয়ে "চালু করুন" ট্যাপ করুন। এই পেজের লিংকটা সেভ রাখুন; পরে খুললেও একই কী দেখাবে।</p>';
} else {
    $st = (string) ($r['status'] ?? 'unknown');
    echo '<h1>পেমেন্ট এখনও নিশ্চিত হয়নি</h1>';
    if ($st === 'PENDING') {
        echo '<p>আপনার পেমেন্ট <strong>pending</strong> অবস্থায় আছে। কয়েক মিনিট পর এই পেজটা রিফ্রেশ করুন।</p>';
    } elseif ($st === 'underpaid') {
        echo '<p class="err">পরিমাণ কম পাওয়া গেছে (৳' . h((string) $r['paid']) . ', দরকার ৳' . h((string) $r['due']) . ')। আমাদের জানান।</p>';
    } elseif ($st === 'bad_txn') {
        echo '<p class="err">Transaction ID পাওয়া যায়নি।</p>';
    } else {
        echo '<p class="err">অবস্থা: ' . h($st) . '। সমস্যা হলে Transaction ID সহ আমাদের জানান।</p>';
    }
    if ($txn !== '') echo '<p class="meta">Transaction ID: <code>' . h($txn) . '</code></p>';
    echo '<p><a class="btn" href="">আবার চেক করুন</a></p>';
}
echo '<p class="meta"><a href="buy.php">ফিরে যান</a> · <a href="./">Home</a></p></body></html>';
