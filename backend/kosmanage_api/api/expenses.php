<?php
declare(strict_types=1);

header('Content-Type: application/json; charset=UTF-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization');

function sendJson(int $status, array $data): void
{
    http_response_code($status);
    echo json_encode($data, JSON_UNESCAPED_UNICODE);
    exit;
}

function readJsonBody(): array
{
    $rawBody = file_get_contents('php://input');

    if ($rawBody === false || trim($rawBody) === '') {
        sendJson(400, [
            'success' => false,
            'message' => 'Body JSON wajib diisi.'
        ]);
    }

    $data = json_decode($rawBody, true);

    if (json_last_error() !== JSON_ERROR_NONE || !is_array($data)) {
        sendJson(400, [
            'success' => false,
            'message' => 'Format JSON tidak valid.'
        ]);
    }

    return $data;
}

function isValidDate(string $date): bool
{
    $parsedDate = DateTime::createFromFormat('!Y-m-d', $date);
    $errors = DateTime::getLastErrors();

    return $parsedDate !== false
        && ($errors === false || (
            $errors['warning_count'] === 0 &&
            $errors['error_count'] === 0
        ))
        && $parsedDate->format('Y-m-d') === $date;
}

function isValidAmount(mixed $amount): bool
{
    if (!is_string($amount) && !is_int($amount) && !is_float($amount)) {
        return false;
    }

    $value = trim((string) $amount);

    return preg_match('/^(?:0|[1-9]\d{0,9})(?:\.\d{1,2})?$/', $value) === 1
        && (float) $value > 0;
}

function validateExpenseData(array $data): array
{
    $ownerId = filter_var(
        $data['owner_id'] ?? null,
        FILTER_VALIDATE_INT
    );

    if ($ownerId === false || $ownerId === null || $ownerId <= 0) {
        sendJson(422, [
            'success' => false,
            'message' => 'Parameter owner_id wajib diisi dengan benar.'
        ]);
    }

    $category = $data['category'] ?? '';
    $description = $data['description'] ?? '';
    $amount = $data['amount'] ?? null;
    $expenseDate = $data['expense_date'] ?? '';

    if (!is_string($category) || trim($category) === ''
        || strlen($category) > 100) {
        sendJson(422, [
            'success' => false,
            'message' => 'Kategori wajib diisi dan maksimal 100 karakter.'
        ]);
    }

    if (!is_string($description) || trim($description) === '') {
        sendJson(422, [
            'success' => false,
            'message' => 'Deskripsi pengeluaran wajib diisi.'
        ]);
    }

    if (!isValidAmount($amount)) {
        sendJson(422, [
            'success' => false,
            'message' => 'Jumlah pengeluaran tidak valid.'
        ]);
    }

    if (!is_string($expenseDate) || !isValidDate($expenseDate)) {
        sendJson(422, [
            'success' => false,
            'message' => 'Format tanggal harus YYYY-MM-DD.'
        ]);
    }

    return [
        'owner_id' => $ownerId,
        'category' => trim($category),
        'description' => trim($description),
        'amount' => $amount,
        'expense_date' => $expenseDate
    ];
}

// Menangani preflight CORS
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}

$pdo = null;

try {
    $pdo = require __DIR__ . '/../config/database.php';

    if (!($pdo instanceof PDO)) {
        sendJson(500, [
            'success' => false,
            'message' => 'Koneksi database tidak valid.'
        ]);
    }

    $method = $_SERVER['REQUEST_METHOD'];

    // GET: Menampilkan daftar pengeluaran
    if ($method === 'GET') {
        $ownerId = filter_var(
            $_GET['owner_id'] ?? null,
            FILTER_VALIDATE_INT
        );

        if ($ownerId === false || $ownerId === null || $ownerId <= 0) {
            sendJson(422, [
                'success' => false,
                'message' => 'Parameter owner_id wajib diisi.'
            ]);
        }

        $stmt = $pdo->prepare("
            SELECT
                id,
                owner_id,
                category,
                description,
                amount,
                expense_date,
                created_at
            FROM expenses
            WHERE owner_id = :owner_id
            ORDER BY expense_date DESC, id DESC
        ");

        $stmt->execute(['owner_id' => $ownerId]);
        $expenses = $stmt->fetchAll(PDO::FETCH_ASSOC);

        sendJson(200, [
            'success' => true,
            'message' => 'Data pengeluaran berhasil diambil.',
            'data' => $expenses
        ]);
    }

    // POST: Menambahkan pengeluaran
    elseif ($method === 'POST') {
        $data = validateExpenseData(readJsonBody());

        $stmt = $pdo->prepare("
            INSERT INTO expenses (
                owner_id,
                category,
                description,
                amount,
                expense_date
            ) VALUES (
                :owner_id,
                :category,
                :description,
                :amount,
                :expense_date
            )
        ");

        $stmt->execute($data);

        $expenseId = (int) $pdo->lastInsertId();

        sendJson(201, [
            'success' => true,
            'message' => 'Pengeluaran berhasil ditambahkan.',
            'data' => [
                'id' => $expenseId,
                'owner_id' => $data['owner_id'],
                'category' => $data['category'],
                'description' => $data['description'],
                'amount' => $data['amount'],
                'expense_date' => $data['expense_date']
            ]
        ]);
    }

    // PUT: Memperbarui pengeluaran
    elseif ($method === 'PUT') {
        $id = filter_var(
            $_GET['id'] ?? null,
            FILTER_VALIDATE_INT
        );

        if ($id === false || $id === null || $id <= 0) {
            sendJson(422, [
                'success' => false,
                'message' => 'ID pengeluaran wajib diisi.'
            ]);
        }

        $data = validateExpenseData(readJsonBody());

        // Pastikan pengeluaran milik owner yang bersangkutan
        $check = $pdo->prepare("
            SELECT id
            FROM expenses
            WHERE id = :id AND owner_id = :owner_id
        ");

        $check->execute([
            'id' => $id,
            'owner_id' => $data['owner_id']
        ]);

        if (!$check->fetch(PDO::FETCH_ASSOC)) {
            sendJson(404, [
                'success' => false,
                'message' => 'Data pengeluaran tidak ditemukan.'
            ]);
        }

        $stmt = $pdo->prepare("
            UPDATE expenses
            SET
                category = :category,
                description = :description,
                amount = :amount,
                expense_date = :expense_date
            WHERE id = :id AND owner_id = :owner_id
        ");

        $stmt->execute([
            'category' => $data['category'],
            'description' => $data['description'],
            'amount' => $data['amount'],
            'expense_date' => $data['expense_date'],
            'id' => $id,
            'owner_id' => $data['owner_id']
        ]);

        sendJson(200, [
            'success' => true,
            'message' => 'Data pengeluaran berhasil diperbarui.'
        ]);
    }

    // DELETE: Menghapus pengeluaran
    elseif ($method === 'DELETE') {
        $id = filter_var(
            $_GET['id'] ?? null,
            FILTER_VALIDATE_INT
        );

        $ownerId = filter_var(
            $_GET['owner_id'] ?? null,
            FILTER_VALIDATE_INT
        );

        if ($id === false || $id === null || $id <= 0
            || $ownerId === false || $ownerId === null || $ownerId <= 0) {
            sendJson(422, [
                'success' => false,
                'message' => 'Parameter id dan owner_id wajib diisi.'
            ]);
        }

        $stmt = $pdo->prepare("
            DELETE FROM expenses
            WHERE id = :id AND owner_id = :owner_id
        ");

        $stmt->execute([
            'id' => $id,
            'owner_id' => $ownerId
        ]);

        if ($stmt->rowCount() === 0) {
            sendJson(404, [
                'success' => false,
                'message' => 'Data pengeluaran tidak ditemukan.'
            ]);
        }

        sendJson(200, [
            'success' => true,
            'message' => 'Data pengeluaran berhasil dihapus.'
        ]);
    }

    else {
        sendJson(405, [
            'success' => false,
            'message' => 'Method tidak diizinkan.'
        ]);
    }

} catch (PDOException $e) {
    if ((string) $e->getCode() === '23000') {
        sendJson(409, [
            'success' => false,
            'message' => 'Terjadi konflik data pada database.'
        ]);
    }

    sendJson(500, [
        'success' => false,
        'message' => 'Terjadi kesalahan pada database.'
    ]);

} catch (Throwable $e) {
    sendJson(500, [
        'success' => false,
        'message' => 'Terjadi kesalahan pada server.'
    ]);
}
