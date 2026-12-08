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

function validateComplaintData(array $data): array
{
    $ownerId = filter_var(
        $data['owner_id'] ?? null,
        FILTER_VALIDATE_INT
    );

    $tenantId = filter_var(
        $data['tenant_id'] ?? null,
        FILTER_VALIDATE_INT
    );

    if ($ownerId === false || $ownerId === null || $ownerId <= 0) {
        sendJson(422, [
            'success' => false,
            'message' => 'Parameter owner_id wajib diisi.'
        ]);
    }

    if ($tenantId === false || $tenantId === null || $tenantId <= 0) {
        sendJson(422, [
            'success' => false,
            'message' => 'Parameter tenant_id wajib diisi.'
        ]);
    }

    $title = $data['title'] ?? '';
    $description = $data['description'] ?? '';
    $status = $data['status'] ?? 'menunggu';

    if (!is_string($title) || trim($title) === ''
        || mb_strlen($title, 'UTF-8') > 150) {
        sendJson(422, [
            'success' => false,
            'message' => 'Judul wajib diisi dan maksimal 150 karakter.'
        ]);
    }

    if (!is_string($description) || trim($description) === '') {
        sendJson(422, [
            'success' => false,
            'message' => 'Deskripsi keluhan wajib diisi.'
        ]);
    }

    $allowedStatuses = ['menunggu', 'diproses', 'selesai'];

    if (!is_string($status) || !in_array($status, $allowedStatuses, true)) {
        sendJson(422, [
            'success' => false,
            'message' => 'Status harus menunggu, diproses, atau selesai.'
        ]);
    }

    return [
        'owner_id' => $ownerId,
        'tenant_id' => $tenantId,
        'title' => trim($title),
        'description' => trim($description),
        'status' => $status
    ];
}

function ensureTenantBelongsToOwner(
    PDO $pdo,
    int $tenantId,
    int $ownerId
): void {
    $stmt = $pdo->prepare("
        SELECT id
        FROM tenants
        WHERE id = :tenant_id
          AND owner_id = :owner_id
        LIMIT 1
    ");

    $stmt->execute([
        'tenant_id' => $tenantId,
        'owner_id' => $ownerId
    ]);

    if (!$stmt->fetch(PDO::FETCH_ASSOC)) {
        sendJson(404, [
            'success' => false,
            'message' => 'Penghuni tidak ditemukan.'
        ]);
    }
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

    // GET: Menampilkan daftar keluhan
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
                c.id,
                c.tenant_id,
                c.title,
                c.description,
                c.status,
                c.created_at
            FROM complaints c
            INNER JOIN tenants t ON t.id = c.tenant_id
            WHERE t.owner_id = :owner_id
            ORDER BY c.created_at DESC, c.id DESC
        ");

        $stmt->execute(['owner_id' => $ownerId]);
        $complaints = $stmt->fetchAll(PDO::FETCH_ASSOC);

        sendJson(200, [
            'success' => true,
            'message' => 'Data keluhan berhasil diambil.',
            'data' => $complaints
        ]);
    }

    // POST: Menambahkan keluhan
    elseif ($method === 'POST') {
        $data = validateComplaintData(readJsonBody());

        ensureTenantBelongsToOwner(
            $pdo,
            $data['tenant_id'],
            $data['owner_id']
        );

        $stmt = $pdo->prepare("
            INSERT INTO complaints (
                tenant_id,
                title,
                description,
                status
            ) VALUES (
                :tenant_id,
                :title,
                :description,
                :status
            )
        ");

        $stmt->execute([
            'tenant_id' => $data['tenant_id'],
            'title' => $data['title'],
            'description' => $data['description'],
            'status' => $data['status']
        ]);

        $complaintId = (int) $pdo->lastInsertId();

        sendJson(201, [
            'success' => true,
            'message' => 'Keluhan berhasil ditambahkan.',
            'data' => [
                'id' => $complaintId,
                'tenant_id' => $data['tenant_id'],
                'title' => $data['title'],
                'description' => $data['description'],
                'status' => $data['status']
            ]
        ]);
    }

    // PUT: Memperbarui keluhan
    elseif ($method === 'PUT') {
        $id = filter_var(
            $_GET['id'] ?? null,
            FILTER_VALIDATE_INT
        );

        if ($id === false || $id === null || $id <= 0) {
            sendJson(422, [
                'success' => false,
                'message' => 'ID keluhan wajib diisi.'
            ]);
        }

        $data = validateComplaintData(readJsonBody());

        // Pastikan keluhan milik owner yang bersangkutan
        $check = $pdo->prepare("
            SELECT c.id
            FROM complaints c
            INNER JOIN tenants t ON t.id = c.tenant_id
            WHERE c.id = :id
              AND t.owner_id = :owner_id
            LIMIT 1
        ");

        $check->execute([
            'id' => $id,
            'owner_id' => $data['owner_id']
        ]);

        if (!$check->fetch(PDO::FETCH_ASSOC)) {
            sendJson(404, [
                'success' => false,
                'message' => 'Data keluhan tidak ditemukan.'
            ]);
        }

        ensureTenantBelongsToOwner(
            $pdo,
            $data['tenant_id'],
            $data['owner_id']
        );

        $stmt = $pdo->prepare("
            UPDATE complaints
            SET
                tenant_id = :tenant_id,
                title = :title,
                description = :description,
                status = :status
            WHERE id = :id
        ");

        $stmt->execute([
            'tenant_id' => $data['tenant_id'],
            'title' => $data['title'],
            'description' => $data['description'],
            'status' => $data['status'],
            'id' => $id
        ]);

        sendJson(200, [
            'success' => true,
            'message' => 'Data keluhan berhasil diperbarui.'
        ]);
    }

    // DELETE: Menghapus keluhan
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
            DELETE c
            FROM complaints c
            INNER JOIN tenants t ON t.id = c.tenant_id
            WHERE c.id = :id
              AND t.owner_id = :owner_id
        ");

        $stmt->execute([
            'id' => $id,
            'owner_id' => $ownerId
        ]);

        if ($stmt->rowCount() === 0) {
            sendJson(404, [
                'success' => false,
                'message' => 'Data keluhan tidak ditemukan.'
            ]);
        }

        sendJson(200, [
            'success' => true,
            'message' => 'Data keluhan berhasil dihapus.'
        ]);
    }

    else {
        sendJson(405, [
            'success' => false,
            'message' => 'Method tidak diizinkan.'
        ]);
    }

} catch (PDOException $e) {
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
