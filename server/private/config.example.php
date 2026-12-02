<?php
// Copy to /home/user/web/pcc.ctweb.app/private/config.php and fill in.
// This folder is OUTSIDE public_html, so the web server never serves it.
return [
    'BASE_URL' => 'https://pcc.ctweb.app',

    // BD Pay brand API key: Dashboard -> Brands.
    'BDPAY_API_KEY' => 'PUT-YOUR-BRAND-KEY-HERE',

    // Ed25519 seed, base64. Same value as tool/license_private.key on your PC.
    'LICENSE_SEED_B64' => 'PUT-SEED-HERE',

    // What customers can buy. Prices in BDT, duration in days.
    'PLANS' => [
        'year' => ['label' => 'Pro — ১ বছর', 'price' => 500, 'days' => 365],
    ],
];
