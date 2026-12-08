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

    $inputName = trim((string) ($input['name'] ?? ''));
    $inputEmail = strtolower(trim((string) ($input['email'] ?? '')));
    $inputPassword = (string) ($input['password'] ?? '');

    if ($inputName === '' || mb_strlen($inputName, 'UTF-8') > 100) {
        sendJson(422, [
            'success' => false,
            'message' => 'Nama lengkap wajib diisi dan maksimal 100 karakter.'
        ]);
    }

    if ($inputEmail === '' ||
        mb_strlen($inputEmail, 'UTF-8') > 150 ||
        filter_var($inputEmail, FILTER_VALIDATE_EMAIL) === false) {
        sendJson(422, [
            'success' => false,
            'message' => 'Alamat email tidak valid.'
        ]);
    }

    if (strlen(trim($inputPassword)) < 6) {
        sendJson(422, [
            'success' => false,
            'message' => 'Kata sandi minimal 6 karakter.'
        ]);
    }

    // Pastikan email belum terdaftar
    $check = $pdo->prepare(
        'SELECT id FROM users WHERE LOWER(email) = LOWER(:email) LIMIT 1'
    );
    $check->execute([':email' => $inputEmail]);

    if ($check->fetch(PDO::FETCH_ASSOC)) {
        sendJson(409, [
            'success' => false,
            'message' => 'Email sudah terdaftar. Silakan gunakan email lain atau masuk.'
        ]);
    }

    $hashedPassword = password_hash($inputPassword, PASSWORD_BCRYPT);

    $stmt = $pdo->prepare(
        'INSERT INTO users (name, email, password_hash)
         VALUES (:name, :email, :password_hash)'
    );
    $stmt->execute([
        ':name' => $inputName,
        ':email' => $inputEmail,
        ':password_hash' => $hashedPassword
    ]);

    $userId = (int) $pdo->lastInsertId();
    $token = bin2hex(random_bytes(24));

    sendJson(201, [
        'success' => true,
        'message' => 'Akun berhasil dibuat.',
        'data' => [
            'id' => $userId,
            'owner_id' => $userId,
            'name' => $inputName,
            'email' => $inputEmail,
            'token' => $token
        ]
    ]);
} catch (PDOException $e) {
    error_log($e->getMessage());

    if ((string) $e->getCode() === '23000') {
        sendJson(409, [
            'success' => false,
            'message' => 'Email sudah terdaftar. Silakan gunakan email lain.'
        ]);
    }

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
