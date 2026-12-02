<?php
// Start a Pro purchase. The app opens: /buy.php?device=7K3F-Q9ZA
// Humans can also open /buy.php and type their Device ID.
declare(strict_types=1);
require __DIR__ . '/lib.php';

$device = normalise_device((string) ($_REQUEST['device'] ?? ''));
$planId = (string) ($_REQUEST['plan'] ?? array_key_first(plans()));
$pl = plan($planId);
$err = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST' || ($device !== '' && isset($_GET['go']))) {
    if (!valid_device($device)) {
        $err = 'ডিভাইস আইডি ঠিক নয়। অ্যাপের "প্রো-তে আপগ্রেড" পেজ থেকে হুবহু কপি করুন (যেমন 7K3F-Q9ZA)।';
    } elseif ($pl === null) {
        $err = 'প্ল্যান পাওয়া যায়নি।';
    } else {
        $r = bdpay(BDPAY_CREATE, [
            'amount' => $pl['price'],
            'success_url' => base_url() . '/return.php',
            'cancel_url' => base_url() . '/cancel.php',
            'webhook_url' => base_url() . '/webhook.php',
            'cus_name' => 'Device ' . $device,
            'metadata' => ['device' => $device, 'plan' => $planId],
        ]);
        if ($r && (int) ($r['status'] ?? 0) === 1 && !empty($r['payment_url'])) {
            header('Location: ' . $r['payment_url'], true, 302);
            exit;
        }
        error_log('bdpay create failed: ' . json_encode($r));
        $err = 'পেমেন্ট লিংক তৈরি করা যায়নি। একটু পরে আবার চেষ্টা করুন বা আমাদের জানান।';
    }
}

echo page_head('Pro কিনুন — Printing Costing Calculator');
echo '<h1>Printing Costing Calculator — Pro</h1>';
if ($err) echo '<p class="err">' . h($err) . '</p>';
echo '<form method="post">';
echo '<label>আপনার ডিভাইস আইডি<input name="device" value="' . h($device) . '" placeholder="7K3F-Q9ZA" autocapitalize="characters" autocomplete="off" required></label>';
echo '<p class="meta" style="margin:-.5rem 0 1rem">অ্যাপের ওপরে ডান পাশের 👑 আইকনে ট্যাপ করুন → <b>প্রো-তে আপগ্রেড</b> পেজে ৮ অক্ষরের ডিভাইস আইডি দেখাবে (যেমন 7K3F-Q9ZA)। অ্যাপ থেকে <b>প্রো কিনুন</b> চাপলে আইডি নিজে থেকেই বসে যায়।</p>';
echo '<label>প্ল্যান<select name="plan">';
foreach (plans() as $id => $p) {
    $sel = $id === $planId ? ' selected' : '';
    echo '<option value="' . h($id) . '"' . $sel . '>' . h($p['label']) . ' — ৳' . h((string) $p['price']) . '</option>';
}
echo '</select></label>';
echo '<button class="btn" type="submit">পেমেন্ট করুন (bKash / Nagad)</button>';
echo '</form>';
echo '<p class="meta">পেমেন্টের পর এই পেজে ফিরে এলে আপনার লাইসেন্স কী দেখানো হবে। কী শুধু ওই ফোনেই কাজ করবে।</p>';
echo '<p class="meta"><a href="./">← Home</a> · <a href="privacy.html">Privacy Policy</a></p></body></html>';
