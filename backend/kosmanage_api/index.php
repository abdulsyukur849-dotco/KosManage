
<?php

header('Content-Type: application/json; charset=utf-8');

try {

    $pdo = require __DIR__ . '/config/database.php';

    $stmt = $pdo->query('SELECT DATABASE() AS database_name');
    $result = $stmt->fetch();

    http_response_code(200);

    echo json_encode([
        'success' => true,
        'message' => 'Koneksi database berhasil!',
        'data' => $result
    ], JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE);

} catch (Throwable $e) {

    http_response_code(500);

    echo json_encode([
        'success' => false,
        'message' => $e->getMessage()
    ], JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE);

}
