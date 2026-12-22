<?php
/**
 * Docker healthcheck: test the Apache document root and real static resources.
 * No database writes or external network requests.
 */
$root = dirname(__DIR__) . '/public';
$paths = [
    '/assets/css/nova.css',
    '/assets/css/admin.css',
    '/assets/js/product.js',
    '/assets/js/admin-product.js',
    '/assets/img/logo-black.png',
    '/assets/img/product-unavailable.png',
];
$context = stream_context_create(['http' => ['timeout' => 2, 'follow_location' => 0]]);
foreach ($paths as $path) {
    $expected = @file_get_contents($root . $path);
    $actual = @file_get_contents('http://127.0.0.1' . $path, false, $context);
    if ($expected === false || $expected === '' || $actual !== $expected) {
        fwrite(STDERR, "Web asset not served correctly: {$path}\n");
        exit(1);
    }
}
echo "NOVA web assets ready.\n";
