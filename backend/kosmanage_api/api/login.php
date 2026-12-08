<?php
declare(strict_types=1);

header('Content-Type: application/json; charset=UTF-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization');

function sendJson(int $status, array $data): void
{
    http_response_code($status);
    echo json_encode($data, JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE);
    exit;
}

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    sendJson(405, [
        'success' => false,
        'message' => 'Metode HTTP tidak didukung. Gunakan POST.'
    ]);
}

try {
    $pdo = require __DIR__ . '/../config/database.php';

    $rawBody = file_get_contents('php://input');
    if ($rawBody === false || trim($rawBody) === '') {
        sendJson(400, [
            'success' => false,
            'message' => 'Body JSON wajib diisi.'
        ]);
    }

    $input = json_decode($rawBody, true);
    if (json_last_error() !== JSON_ERROR_NONE || !is_array($input)) {
        sendJson(400, [
            'success' => false,
            'message' => 'Format JSON tidak valid.'
        ]);
    }

    $inputEmail = trim((string) ($input['email'] ?? ''));
    $inputPassword = (string) ($input['password'] ?? '');

    if ($inputEmail === '' || filter_var($inputEmail, FILTER_VALIDATE_EMAIL) === false) {
        sendJson(422, [
            'success' => false,
            'message' => 'Alamat email tidak valid.'
        ]);
    }

    if (trim($inputPassword) === '') {
        sendJson(422, [
            'success' => false,
            'message' => 'Kata sandi wajib diisi.'
        ]);
    }

    $stmt = $pdo->prepare(
        'SELECT id, name, email, password_hash, created_at
         FROM users
         WHERE LOWER(email) = LOWER(:email)
         LIMIT 1'
    );
    $stmt->execute([':email' => $inputEmail]);
    $user = $stmt->fetch(PDO::FETCH_ASSOC);

    if (!$user || !password_verify($inputPassword, (string) $user['password_hash'])) {
        sendJson(401, [
            'success' => false,
            'message' => 'Email atau kata sandi salah.'
        ]);
    }

    $token = bin2hex(random_bytes(24));

    sendJson(200, [
        'success' => true,
        'message' => 'Login berhasil.',
        'data' => [
            'id' => (int) $user['id'],
            'owner_id' => (int) $user['id'],
            'name' => $user['name'],
            'email' => $user['email'],
            'created_at' => $user['created_at'],
            'token' => $token
        ]
    ]);
} catch (PDOException $e) {
    error_log($e->getMessage());
    sendJson(500, [
        'success' => false,
        'message' => 'Terjadi kesalahan pada database.'
    ]);
} catch (Throwable $e) {
    error_log($e->getMessage());
    sendJson(500, [
        'success' => false,
        'message' => 'Terjadi kesalahan pada server.'
    ]);
}
