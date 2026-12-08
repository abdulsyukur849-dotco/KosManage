<?php

header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization');

function sendJson(int $status, array $data): void
{
    http_response_code($status);

    echo json_encode(
        $data,
        JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE
    );

    exit;
}

function isValidDate(string $date): bool
{
    $result = DateTime::createFromFormat('!Y-m-d', $date);

    return $result && $result->format('Y-m-d') === $date;
}

function isValidAmount(mixed $amount): bool
{
    return is_numeric($amount)
        && is_finite((float)$amount)
        && (float)$amount > 0;
}

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}

$pdo = null;

try {

    // Koneksi database
    $pdo = require __DIR__ . '/../config/database.php';

    $method = $_SERVER['REQUEST_METHOD'];

    // Membaca JSON
    $input = json_decode(file_get_contents('php://input'), true);

    // =====================================
    // GET: MENAMPILKAN DATA PEMBAYARAN
    // =====================================

    if ($method === 'GET') {

        $ownerId = filter_var(
            $_GET['owner_id'] ?? null,
            FILTER_VALIDATE_INT
        );

        if (!$ownerId || $ownerId < 1) {
            sendJson(422, [
                'success' => false,
                'message' => 'Parameter owner_id wajib diisi.'
            ]);
        }

        $sql = "
            SELECT
                p.id,
                p.owner_id,
                p.tenant_id,
                t.full_name,
                r.room_number,
                p.billing_month,
                p.amount,
                p.due_date,
                p.paid_at,
                p.payment_method,
                p.status,
                p.note,
                p.created_at
            FROM payments p
            INNER JOIN tenants t ON p.tenant_id = t.id
            INNER JOIN rooms r ON t.room_id = r.id
            WHERE p.owner_id = :owner_id
        ";

        $params = [
            ':owner_id' => $ownerId
        ];

        // Filter berdasarkan penghuni jika diperlukan
        if (isset($_GET['tenant_id'])) {

            $tenantId = filter_var(
                $_GET['tenant_id'],
                FILTER_VALIDATE_INT
            );

            if (!$tenantId || $tenantId < 1) {
                sendJson(422, [
                    'success' => false,
                    'message' => 'Parameter tenant_id tidak valid.'
                ]);
            }

            $sql .= " AND p.tenant_id = :tenant_id";

            $params[':tenant_id'] = $tenantId;
        }

        $sql .= " ORDER BY p.billing_month DESC, p.id DESC";

        $stmt = $pdo->prepare($sql);
        $stmt->execute($params);

        $payments = $stmt->fetchAll(PDO::FETCH_ASSOC);

        sendJson(200, [
            'success' => true,
            'message' => 'Data pembayaran berhasil diambil.',
            'total' => count($payments),
            'data' => $payments
        ]);
    }

    // =====================================
    // POST: MENAMBAHKAN PEMBAYARAN
    // =====================================

    elseif ($method === 'POST') {

        if (!is_array($input)) {
            sendJson(400, [
                'success' => false,
                'message' => 'Format JSON tidak valid.'
            ]);
        }

        $ownerId = filter_var(
            $input['owner_id'] ?? null,
            FILTER_VALIDATE_INT
        );

        $tenantId = filter_var(
            $input['tenant_id'] ?? null,
            FILTER_VALIDATE_INT
        );

        $billingMonth = $input['billing_month'] ?? '';
        $amount = $input['amount'] ?? null;
        $dueDate = $input['due_date'] ?? '';
        $paymentMethod = $input['payment_method'] ?? null;
        $status = $input['status'] ?? 'belum_bayar';
        $note = trim($input['note'] ?? '');

        if (
            !$ownerId || $ownerId < 1 ||
            !$tenantId || $tenantId < 1 ||
            !is_string($billingMonth) ||
            !isValidDate($billingMonth) ||
            !isValidAmount($amount) ||
            !is_string($dueDate) ||
            !isValidDate($dueDate)
        ) {
            sendJson(422, [
                'success' => false,
                'message' => 'Data pembayaran tidak valid.'
            ]);
        }

        $allowedMethods = [
            'tunai',
            'transfer',
            'lainnya'
        ];

        $allowedStatuses = [
            'belum_bayar',
            'lunas',
            'terlambat'
        ];

        if (
            $paymentMethod !== null &&
            !in_array($paymentMethod, $allowedMethods, true)
        ) {
            sendJson(422, [
                'success' => false,
                'message' => 'Metode pembayaran tidak valid.'
            ]);
        }

        if (!in_array($status, $allowedStatuses, true)) {
            sendJson(422, [
                'success' => false,
                'message' => 'Status pembayaran tidak valid.'
            ]);
        }

        if ($status === 'lunas' && $paymentMethod === null) {
            sendJson(422, [
                'success' => false,
                'message' => 'Metode pembayaran wajib diisi jika lunas.'
            ]);
        }

        $paidAt = $status === 'lunas'
            ? date('Y-m-d H:i:s')
            : null;

        if ($status !== 'lunas') {
            $paymentMethod = null;
        }

        // Memastikan penghuni milik owner
        $stmt = $pdo->prepare(
            'SELECT id FROM tenants
             WHERE id = :tenant_id
             AND owner_id = :owner_id'
        );

        $stmt->execute([
            ':tenant_id' => $tenantId,
            ':owner_id' => $ownerId
        ]);

        if (!$stmt->fetch()) {
            sendJson(404, [
                'success' => false,
                'message' => 'Penghuni tidak ditemukan.'
            ]);
        }

        // Menambahkan pembayaran
        $stmt = $pdo->prepare(
            "INSERT INTO payments
            (
                owner_id,
                tenant_id,
                billing_month,
                amount,
                due_date,
                paid_at,
                payment_method,
                status,
                note
            )
            VALUES
            (
                :owner_id,
                :tenant_id,
                :billing_month,
                :amount,
                :due_date,
                :paid_at,
                :payment_method,
                :status,
                :note
            )"
        );

        $stmt->execute([
            ':owner_id' => $ownerId,
            ':tenant_id' => $tenantId,
            ':billing_month' => $billingMonth,
            ':amount' => $amount,
            ':due_date' => $dueDate,
            ':paid_at' => $paidAt,
            ':payment_method' => $paymentMethod,
            ':status' => $status,
            ':note' => $note ?: null
        ]);

        $paymentId = $pdo->lastInsertId();

        sendJson(201, [
            'success' => true,
            'message' => 'Pembayaran berhasil ditambahkan.',
            'data' => [
                'id' => $paymentId,
                'tenant_id' => $tenantId,
                'billing_month' => $billingMonth,
                'amount' => $amount,
                'status' => $status
            ]
        ]);
    }

    // =====================================
    // PUT: MENGUBAH DATA PEMBAYARAN
    // =====================================

    elseif ($method === 'PUT') {

        if (!is_array($input)) {
            sendJson(400, [
                'success' => false,
                'message' => 'Format JSON tidak valid.'
            ]);
        }

        $id = filter_var(
            $_GET['id'] ?? null,
            FILTER_VALIDATE_INT
        );

        $ownerId = filter_var(
            $input['owner_id'] ?? null,
            FILTER_VALIDATE_INT
        );

        $tenantId = filter_var(
            $input['tenant_id'] ?? null,
            FILTER_VALIDATE_INT
        );

        $billingMonth = $input['billing_month'] ?? '';
        $amount = $input['amount'] ?? null;
        $dueDate = $input['due_date'] ?? '';
        $paymentMethod = $input['payment_method'] ?? null;
        $status = $input['status'] ?? '';
        $note = trim($input['note'] ?? '');

        if (
            !$id || $id < 1 ||
            !$ownerId || $ownerId < 1 ||
            !$tenantId || $tenantId < 1 ||
            !is_string($billingMonth) ||
            !isValidDate($billingMonth) ||
            !isValidAmount($amount) ||
            !is_string($dueDate) ||
            !isValidDate($dueDate)
        ) {
            sendJson(422, [
                'success' => false,
                'message' => 'Data pembayaran tidak valid.'
            ]);
        }

        $allowedMethods = [
            'tunai',
            'transfer',
            'lainnya'
        ];

        $allowedStatuses = [
            'belum_bayar',
            'lunas',
            'terlambat'
        ];

        if (!in_array($status, $allowedStatuses, true)) {
            sendJson(422, [
                'success' => false,
                'message' => 'Status pembayaran tidak valid.'
            ]);
        }

        if (
            $paymentMethod !== null &&
            !in_array($paymentMethod, $allowedMethods, true)
        ) {
            sendJson(422, [
                'success' => false,
                'message' => 'Metode pembayaran tidak valid.'
            ]);
        }

        if ($status === 'lunas' && $paymentMethod === null) {
            sendJson(422, [
                'success' => false,
                'message' => 'Metode pembayaran wajib diisi jika lunas.'
            ]);
        }

        if ($status !== 'lunas') {
            $paymentMethod = null;
            $paidAt = null;
        } else {
            $paidAt = date('Y-m-d H:i:s');
        }

        // Memastikan pembayaran milik owner
        $stmt = $pdo->prepare(
            'SELECT id FROM payments
             WHERE id = :id
             AND owner_id = :owner_id'
        );

        $stmt->execute([
            ':id' => $id,
            ':owner_id' => $ownerId
        ]);

        if (!$stmt->fetch()) {
            sendJson(404, [
                'success' => false,
                'message' => 'Data pembayaran tidak ditemukan.'
            ]);
        }

        // Memastikan penghuni milik owner
        $stmt = $pdo->prepare(
            'SELECT id FROM tenants
             WHERE id = :tenant_id
             AND owner_id = :owner_id'
        );

        $stmt->execute([
            ':tenant_id' => $tenantId,
            ':owner_id' => $ownerId
        ]);

        if (!$stmt->fetch()) {
            sendJson(404, [
                'success' => false,
                'message' => 'Penghuni tidak ditemukan.'
            ]);
        }

        $stmt = $pdo->prepare(
            "UPDATE payments
             SET tenant_id = :tenant_id,
                 billing_month = :billing_month,
                 amount = :amount,
                 due_date = :due_date,
                 paid_at = :paid_at,
                 payment_method = :payment_method,
                 status = :status,
                 note = :note
             WHERE id = :id
             AND owner_id = :owner_id"
        );

        $stmt->execute([
            ':tenant_id' => $tenantId,
            ':billing_month' => $billingMonth,
            ':amount' => $amount,
            ':due_date' => $dueDate,
            ':paid_at' => $paidAt,
            ':payment_method' => $paymentMethod,
            ':status' => $status,
            ':note' => $note ?: null,
            ':id' => $id,
            ':owner_id' => $ownerId
        ]);

        sendJson(200, [
            'success' => true,
            'message' => 'Data pembayaran berhasil diperbarui.'
        ]);
    }

    // =====================================
    // DELETE: MENGHAPUS PEMBAYARAN
    // =====================================

    elseif ($method === 'DELETE') {

        $id = filter_var(
            $_GET['id'] ?? null,
            FILTER_VALIDATE_INT
        );

        $ownerId = filter_var(
            $_GET['owner_id'] ?? null,
            FILTER_VALIDATE_INT
        );

        if (!$id || !$ownerId) {
            sendJson(422, [
                'success' => false,
                'message' => 'Parameter id dan owner_id wajib diisi.'
            ]);
        }

        $stmt = $pdo->prepare(
            'DELETE FROM payments
             WHERE id = :id
             AND owner_id = :owner_id'
        );

        $stmt->execute([
            ':id' => $id,
            ':owner_id' => $ownerId
        ]);

        if ($stmt->rowCount() === 0) {
            sendJson(404, [
                'success' => false,
                'message' => 'Data pembayaran tidak ditemukan.'
            ]);
        }

        sendJson(200, [
            'success' => true,
            'message' => 'Data pembayaran berhasil dihapus.'
        ]);
    }

    else {

        sendJson(405, [
            'success' => false,
            'message' => 'Metode HTTP tidak didukung.'
        ]);
    }

} catch (PDOException $e) {

    error_log($e->getMessage());

    if ((string) $e->getCode() === '23000') {
        sendJson(409, [
            'success' => false,
            'message' => 'Tagihan periode tersebut sudah ada atau terdapat konflik relasi database.'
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
