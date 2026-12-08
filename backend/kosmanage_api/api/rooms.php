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

// Menangani preflight request
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}

try {

    // Koneksi database
    $pdo = require __DIR__ . '/../config/database.php';

    $method = $_SERVER['REQUEST_METHOD'];

    // Membaca JSON dari request body
    $input = json_decode(file_get_contents('php://input'), true);

    // CREATE: Menambahkan kamar
    if ($method === 'POST') {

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

        $roomNumber = trim($input['room_number'] ?? '');
        $price = $input['monthly_price'] ?? null;
        $facilities = trim($input['facilities'] ?? '');
        $status = $input['status'] ?? 'kosong';

        if (!$ownerId || $ownerId < 1 ||
            $roomNumber === '' ||
            !is_numeric($price) ||
            (float)$price <= 0) {

            sendJson(422, [
                'success' => false,
                'message' => 'Data pemilik, nomor kamar, atau harga tidak valid.'
            ]);
        }

        if (strlen($roomNumber) > 20 ||
            !in_array($status, ['kosong', 'terisi', 'perbaikan'])) {

            sendJson(422, [
                'success' => false,
                'message' => 'Nomor kamar atau status tidak valid.'
            ]);
        }

        $stmt = $pdo->prepare(
            'INSERT INTO rooms
            (owner_id, room_number, monthly_price, facilities, status)
            VALUES (:owner_id, :room_number, :price, :facilities, :status)'
        );

        $stmt->execute([
            ':owner_id' => $ownerId,
            ':room_number' => $roomNumber,
            ':price' => $price,
            ':facilities' => $facilities ?: null,
            ':status' => $status
        ]);

        sendJson(201, [
            'success' => true,
            'message' => 'Kamar berhasil ditambahkan.',
            'data' => [
                'id' => $pdo->lastInsertId(),
                'room_number' => $roomNumber
            ]
        ]);
    }

    // READ: Mengambil daftar kamar
    elseif ($method === 'GET') {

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

        $stmt = $pdo->prepare(
            'SELECT id, room_number, monthly_price,
                    facilities, status, created_at
             FROM rooms
             WHERE owner_id = :owner_id
             ORDER BY id DESC'
        );

        $stmt->execute([':owner_id' => $ownerId]);

        $rooms = $stmt->fetchAll();

        sendJson(200, [
            'success' => true,
            'message' => 'Data kamar berhasil diambil.',
            'total' => count($rooms),
            'data' => $rooms
        ]);
    }

    // UPDATE: Mengubah data kamar
    elseif ($method === 'PUT') {

        if (!is_array($input)) {
            sendJson(400, [
                'success' => false,
                'message' => 'Format JSON tidak valid.'
            ]);
        }

        $id = filter_var($_GET['id'] ?? null, FILTER_VALIDATE_INT);
        $ownerId = filter_var(
            $input['owner_id'] ?? null,
            FILTER_VALIDATE_INT
        );

        $roomNumber = trim($input['room_number'] ?? '');
        $price = $input['monthly_price'] ?? null;
        $facilities = trim($input['facilities'] ?? '');
        $status = $input['status'] ?? '';

        if (!$id || !$ownerId ||
            $roomNumber === '' ||
            !is_numeric($price) ||
            (float)$price <= 0 ||
            strlen($roomNumber) > 20 ||
            !in_array($status, ['kosong', 'terisi', 'perbaikan'])) {

            sendJson(422, [
                'success' => false,
                'message' => 'Data perubahan kamar tidak valid.'
            ]);
        }

        $stmt = $pdo->prepare(
            'UPDATE rooms
             SET room_number = :room_number,
                 monthly_price = :price,
                 facilities = :facilities,
                 status = :status
             WHERE id = :id AND owner_id = :owner_id'
        );

        $stmt->execute([
            ':room_number' => $roomNumber,
            ':price' => $price,
            ':facilities' => $facilities ?: null,
            ':status' => $status,
            ':id' => $id,
            ':owner_id' => $ownerId
        ]);

        if ($stmt->rowCount() === 0) {
            $check = $pdo->prepare(
                'SELECT id FROM rooms
                 WHERE id = :id AND owner_id = :owner_id'
            );

            $check->execute([
                ':id' => $id,
                ':owner_id' => $ownerId
            ]);

            if (!$check->fetch()) {
                sendJson(404, [
                    'success' => false,
                    'message' => 'Kamar tidak ditemukan.'
                ]);
            }
        }

        sendJson(200, [
            'success' => true,
            'message' => 'Data kamar berhasil diperbarui.'
        ]);
    }

    // DELETE: Menghapus kamar
    elseif ($method === 'DELETE') {

        $id = filter_var($_GET['id'] ?? null, FILTER_VALIDATE_INT);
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

        $pdo->beginTransaction();

        $checkRoom = $pdo->prepare(
            'SELECT id FROM rooms
             WHERE id = :id AND owner_id = :owner_id
             FOR UPDATE'
        );
        $checkRoom->execute([
            ':id' => $id,
            ':owner_id' => $ownerId
        ]);

        if (!$checkRoom->fetch()) {
            $pdo->rollBack();
            sendJson(404, [
                'success' => false,
                'message' => 'Kamar tidak ditemukan.'
            ]);
        }

        // Pastikan tidak ada penghuni aktif di kamar ini
        $checkActive = $pdo->prepare(
            "SELECT id FROM tenants
             WHERE room_id = :room_id AND owner_id = :owner_id AND status = 'aktif'
             LIMIT 1"
        );
        $checkActive->execute([
            ':room_id' => $id,
            ':owner_id' => $ownerId
        ]);

        if ($checkActive->fetch()) {
            $pdo->rollBack();
            sendJson(409, [
                'success' => false,
                'message' => 'Kamar masih ditempati penghuni aktif. Kosongkan kamar terlebih dahulu.'
            ]);
        }

        // Bersihkan riwayat penghuni keluar (beserta keluhan & pembayarannya)
        // yang masih terhubung ke kamar ini agar tidak terblokir foreign key
        $oldTenantsStmt = $pdo->prepare(
            'SELECT id FROM tenants WHERE room_id = :room_id AND owner_id = :owner_id'
        );
        $oldTenantsStmt->execute([
            ':room_id' => $id,
            ':owner_id' => $ownerId
        ]);
        $oldTenantIds = $oldTenantsStmt->fetchAll(PDO::FETCH_COLUMN);

        foreach ($oldTenantIds as $oldTenantId) {
            $delComplaints = $pdo->prepare(
                'DELETE FROM complaints WHERE tenant_id = :tenant_id'
            );
            $delComplaints->execute([':tenant_id' => $oldTenantId]);

            $delPayments = $pdo->prepare(
                'DELETE FROM payments WHERE tenant_id = :tenant_id AND owner_id = :owner_id'
            );
            $delPayments->execute([
                ':tenant_id' => $oldTenantId,
                ':owner_id' => $ownerId
            ]);
        }

        if (!empty($oldTenantIds)) {
            $delTenants = $pdo->prepare(
                'DELETE FROM tenants WHERE room_id = :room_id AND owner_id = :owner_id'
            );
            $delTenants->execute([
                ':room_id' => $id,
                ':owner_id' => $ownerId
            ]);
        }

        $stmt = $pdo->prepare(
            'DELETE FROM rooms
             WHERE id = :id AND owner_id = :owner_id'
        );

        $stmt->execute([
            ':id' => $id,
            ':owner_id' => $ownerId
        ]);

        $pdo->commit();

        sendJson(200, [
            'success' => true,
            'message' => 'Kamar berhasil dihapus.'
        ]);
    }

    else {
        sendJson(405, [
            'success' => false,
            'message' => 'Metode HTTP tidak didukung.'
        ]);
    }

} catch (PDOException $e) {

    if (isset($pdo) && $pdo instanceof PDO && $pdo->inTransaction()) {
        $pdo->rollBack();
    }

    error_log($e->getMessage());

    if ($e->getCode() === '23000') {
        sendJson(409, [
            'success' => false,
            'message' => 'Data duplikat atau terdapat relasi database yang menghalangi operasi.'
        ]);
    }

    sendJson(500, [
        'success' => false,
        'message' => 'Terjadi kesalahan pada database.'
    ]);

} catch (Throwable $e) {

    if (isset($pdo) && $pdo instanceof PDO && $pdo->inTransaction()) {
        $pdo->rollBack();
    }

    error_log($e->getMessage());

    sendJson(500, [
        'success' => false,
        'message' => 'Terjadi kesalahan pada server.'
    ]);
}
