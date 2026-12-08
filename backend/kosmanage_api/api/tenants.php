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

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}

// Inisialisasi koneksi database
$pdo = null;

try {

    // Koneksi database
    $pdo = require __DIR__ . '/../config/database.php';

    $method = $_SERVER['REQUEST_METHOD'];

    // Membaca JSON request
    $input = json_decode(file_get_contents('php://input'), true);

    // =====================================
    // GET: MENAMPILKAN DATA PENGHUNI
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

        $stmt = $pdo->prepare(
            "SELECT
                t.id,
                t.full_name,
                t.phone,
                t.address,
                t.start_date,
                t.end_date,
                t.status,
                t.created_at,
                r.id AS room_id,
                r.room_number,
                r.monthly_price
             FROM tenants t
             INNER JOIN rooms r ON t.room_id = r.id
             WHERE t.owner_id = :owner_id
             ORDER BY t.id DESC"
        );

        $stmt->execute([
            ':owner_id' => $ownerId
        ]);

        $tenants = $stmt->fetchAll();

        sendJson(200, [
            'success' => true,
            'message' => 'Data penghuni berhasil diambil.',
            'total' => count($tenants),
            'data' => $tenants
        ]);
    }

    // =====================================
    // POST: MENAMBAHKAN PENGHUNI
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

        $roomId = filter_var(
            $input['room_id'] ?? null,
            FILTER_VALIDATE_INT
        );

        $fullName = trim($input['full_name'] ?? '');
        $phone = trim($input['phone'] ?? '');
        $address = trim($input['address'] ?? '');

        $startDate = $input['start_date'] ?? '';
        $endDate = $input['end_date'] ?? null;

        if ($endDate === '') {
            $endDate = null;
        }

        // Business Rule: Penghuni baru wajib mencatat pembayaran awal masuk kos
        $initialPaymentMethod = $input['initial_payment_method'] ?? 'tunai';
        $initialPaymentAmount = $input['initial_payment_amount'] ?? null;
        $initialPaymentNote = trim((string) ($input['initial_payment_note'] ?? ''));

        if ($initialPaymentMethod === '' || $initialPaymentMethod === null) {
            $initialPaymentMethod = 'tunai';
        }

        if ($initialPaymentNote === '') {
            $initialPaymentNote = 'Pembayaran awal masuk kos';
        }

        $allowedPaymentMethods = ['tunai', 'transfer', 'lainnya'];

        if (!is_string($initialPaymentMethod) ||
            !in_array($initialPaymentMethod, $allowedPaymentMethods, true)) {
            sendJson(422, [
                'success' => false,
                'message' => 'Metode pembayaran awal harus tunai, transfer, atau lainnya.'
            ]);
        }

        if ($initialPaymentAmount !== null &&
            $initialPaymentAmount !== '' &&
            (!is_numeric($initialPaymentAmount) ||
             !is_finite((float) $initialPaymentAmount) ||
             (float) $initialPaymentAmount <= 0)) {
            sendJson(422, [
                'success' => false,
                'message' => 'Nominal pembayaran awal harus lebih dari 0.'
            ]);
        }

        // Validasi input
        if (
            !$ownerId || $ownerId < 1 ||
            !$roomId || $roomId < 1 ||
            $fullName === '' ||
            strlen($fullName) > 100 ||
            $phone === '' ||
            strlen($phone) > 20 ||
            !isValidDate($startDate)
        ) {
            sendJson(422, [
                'success' => false,
                'message' => 'Data penghuni tidak valid.'
            ]);
        }

        if (
            $endDate !== null &&
            (!is_string($endDate) ||
             !isValidDate($endDate) ||
             $endDate < $startDate)
        ) {
            sendJson(422, [
                'success' => false,
                'message' => 'Tanggal selesai sewa tidak valid.'
            ]);
        }

        $pdo->beginTransaction();

        // Memastikan kamar milik owner, mengambil harga sewa, dan mengunci baris kamar
        $stmt = $pdo->prepare(
            'SELECT id, monthly_price, status
             FROM rooms
             WHERE id = :room_id AND owner_id = :owner_id
             FOR UPDATE'
        );

        $stmt->execute([
            ':room_id' => $roomId,
            ':owner_id' => $ownerId
        ]);

        $room = $stmt->fetch();

        if (!$room) {
            $pdo->rollBack();

            sendJson(404, [
                'success' => false,
                'message' => 'Kamar tidak ditemukan.'
            ]);
        }

        if ($room['status'] !== 'kosong') {
            $pdo->rollBack();

            sendJson(409, [
                'success' => false,
                'message' => 'Kamar tidak tersedia untuk penghuni baru.'
            ]);
        }

        // Memeriksa penghuni aktif pada kamar
        $stmt = $pdo->prepare(
            "SELECT id FROM tenants
             WHERE room_id = :room_id
             AND status = 'aktif'
             LIMIT 1"
        );

        $stmt->execute([
            ':room_id' => $roomId
        ]);

        if ($stmt->fetch()) {
            $pdo->rollBack();

            sendJson(409, [
                'success' => false,
                'message' => 'Kamar sudah ditempati penghuni lain.'
            ]);
        }

        // Menambahkan penghuni
        $stmt = $pdo->prepare(
            "INSERT INTO tenants
             (owner_id, room_id, full_name, phone,
              address, start_date, end_date, status)
             VALUES
             (:owner_id, :room_id, :full_name, :phone,
              :address, :start_date, :end_date, 'aktif')"
        );

        $stmt->execute([
            ':owner_id' => $ownerId,
            ':room_id' => $roomId,
            ':full_name' => $fullName,
            ':phone' => $phone,
            ':address' => $address ?: null,
            ':start_date' => $startDate,
            ':end_date' => $endDate
        ]);

        $tenantId = $pdo->lastInsertId();

        // Mengubah status kamar menjadi terisi
        $stmt = $pdo->prepare(
            "UPDATE rooms
             SET status = 'terisi'
             WHERE id = :room_id"
        );

        $stmt->execute([
            ':room_id' => $roomId
        ]);

        // Business Rule: Otomatis catat pembayaran awal bulan pertama (status = lunas)
        // agar langsung tercatat sebagai pendapatan pada sistem.
        $paymentAmount = ($initialPaymentAmount !== null && $initialPaymentAmount !== '')
            ? (float) $initialPaymentAmount
            : (float) $room['monthly_price'];

        $billingMonth = substr($startDate, 0, 7) . '-01';
        $paidAt = $startDate . ' ' . date('H:i:s');

        $stmt = $pdo->prepare(
            "INSERT INTO payments
             (owner_id, tenant_id, billing_month, amount,
              due_date, paid_at, payment_method, status, note)
             VALUES
             (:owner_id, :tenant_id, :billing_month, :amount,
              :due_date, :paid_at, :payment_method, 'lunas', :note)"
        );

        $stmt->execute([
            ':owner_id' => $ownerId,
            ':tenant_id' => (int) $tenantId,
            ':billing_month' => $billingMonth,
            ':amount' => $paymentAmount,
            ':due_date' => $startDate,
            ':paid_at' => $paidAt,
            ':payment_method' => $initialPaymentMethod,
            ':note' => $initialPaymentNote
        ]);

        $initialPaymentId = $pdo->lastInsertId();

        $pdo->commit();

        sendJson(201, [
            'success' => true,
            'message' => 'Penghuni berhasil ditambahkan dan pembayaran awal tercatat sebagai pemasukan.',
            'data' => [
                'id' => $tenantId,
                'full_name' => $fullName,
                'room_id' => $roomId,
                'status' => 'aktif',
                'initial_payment' => [
                    'id' => $initialPaymentId,
                    'billing_month' => $billingMonth,
                    'amount' => $paymentAmount,
                    'due_date' => $startDate,
                    'paid_at' => $paidAt,
                    'payment_method' => $initialPaymentMethod,
                    'status' => 'lunas',
                    'note' => $initialPaymentNote
                ]
            ]
        ]);
    }

    // =====================================
    // PUT: MENGUBAH DATA PENGHUNI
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

        $roomId = filter_var(
            $input['room_id'] ?? null,
            FILTER_VALIDATE_INT
        );

        $fullName = trim($input['full_name'] ?? '');
        $phone = trim($input['phone'] ?? '');
        $address = trim($input['address'] ?? '');
        $startDate = $input['start_date'] ?? '';
        $endDate = $input['end_date'] ?? null;
        $status = $input['status'] ?? 'aktif';

        if ($endDate === '') {
            $endDate = null;
        }

        if (
            !$id || $id < 1 ||
            !$ownerId || $ownerId < 1 ||
            !$roomId || $roomId < 1 ||
            $fullName === '' ||
            strlen($fullName) > 100 ||
            $phone === '' ||
            strlen($phone) > 20 ||
            !isValidDate($startDate) ||
            !in_array($status, ['aktif', 'keluar'])
        ) {
            sendJson(422, [
                'success' => false,
                'message' => 'Data perubahan penghuni tidak valid.'
            ]);
        }

        if (
            $endDate !== null &&
            (!is_string($endDate) ||
             !isValidDate($endDate) ||
             $endDate < $startDate)
        ) {
            sendJson(422, [
                'success' => false,
                'message' => 'Tanggal selesai sewa tidak valid.'
            ]);
        }

        $pdo->beginTransaction();

        // Mengambil data penghuni sebelumnya
        $stmt = $pdo->prepare(
            'SELECT id, room_id, status
             FROM tenants
             WHERE id = :id AND owner_id = :owner_id
             FOR UPDATE'
        );

        $stmt->execute([
            ':id' => $id,
            ':owner_id' => $ownerId
        ]);

        $oldTenant = $stmt->fetch();

        if (!$oldTenant) {
            $pdo->rollBack();

            sendJson(404, [
                'success' => false,
                'message' => 'Penghuni tidak ditemukan.'
            ]);
        }

        $oldRoomId = (int) $oldTenant['room_id'];

        // Memeriksa kamar tujuan
        $stmt = $pdo->prepare(
            'SELECT id, status
             FROM rooms
             WHERE id = :room_id AND owner_id = :owner_id
             FOR UPDATE'
        );

        $stmt->execute([
            ':room_id' => $roomId,
            ':owner_id' => $ownerId
        ]);

        $room = $stmt->fetch();

        if (!$room) {
            $pdo->rollBack();

            sendJson(404, [
                'success' => false,
                'message' => 'Kamar tujuan tidak ditemukan.'
            ]);
        }

        if ($status === 'aktif') {

            if ($room['status'] === 'perbaikan') {
                $pdo->rollBack();

                sendJson(409, [
                    'success' => false,
                    'message' => 'Kamar sedang dalam perbaikan.'
                ]);
            }

            // Memeriksa apakah kamar memiliki penghuni aktif lain
            $stmt = $pdo->prepare(
                "SELECT id FROM tenants
                 WHERE room_id = :room_id
                 AND status = 'aktif'
                 AND id != :tenant_id
                 LIMIT 1"
            );

            $stmt->execute([
                ':room_id' => $roomId,
                ':tenant_id' => $id
            ]);

            if ($stmt->fetch()) {
                $pdo->rollBack();

                sendJson(409, [
                    'success' => false,
                    'message' => 'Kamar sudah ditempati penghuni lain.'
                ]);
            }

            if (
                (int)$roomId !== $oldRoomId &&
                $room['status'] !== 'kosong'
            ) {
                $pdo->rollBack();

                sendJson(409, [
                    'success' => false,
                    'message' => 'Kamar tujuan tidak tersedia.'
                ]);
            }
        }

        // Memperbarui data penghuni
        $stmt = $pdo->prepare(
            'UPDATE tenants
             SET room_id = :room_id,
                 full_name = :full_name,
                 phone = :phone,
                 address = :address,
                 start_date = :start_date,
                 end_date = :end_date,
                 status = :status
             WHERE id = :id AND owner_id = :owner_id'
        );

        $stmt->execute([
            ':room_id' => $roomId,
            ':full_name' => $fullName,
            ':phone' => $phone,
            ':address' => $address ?: null,
            ':start_date' => $startDate,
            ':end_date' => $endDate,
            ':status' => $status,
            ':id' => $id,
            ':owner_id' => $ownerId
        ]);

        // Memperbarui status kamar lama
        if ($oldRoomId !== (int)$roomId || $status === 'keluar') {

            $stmt = $pdo->prepare(
                "SELECT COUNT(*) FROM tenants
                 WHERE room_id = :room_id
                 AND status = 'aktif'"
            );

            $stmt->execute([
                ':room_id' => $oldRoomId
            ]);

            $activeCount = (int)$stmt->fetchColumn();

            if ($activeCount === 0) {
                $stmt = $pdo->prepare(
                    "UPDATE rooms
                     SET status = 'kosong'
                     WHERE id = :room_id AND status = 'terisi'"
                );

                $stmt->execute([
                    ':room_id' => $oldRoomId
                ]);
            }
        }

        // Memperbarui kamar tujuan jika penghuni aktif
        if ($status === 'aktif') {

            $stmt = $pdo->prepare(
                "UPDATE rooms
                 SET status = 'terisi'
                 WHERE id = :room_id"
            );

            $stmt->execute([
                ':room_id' => $roomId
            ]);
        }

        $pdo->commit();

        sendJson(200, [
            'success' => true,
            'message' => 'Data penghuni berhasil diperbarui.'
        ]);
    }

    // =====================================
    // DELETE: MENGHAPUS DATA PENGHUNI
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

        $pdo->beginTransaction();

        // Mengambil data kamar penghuni
        $stmt = $pdo->prepare(
            'SELECT id, room_id
             FROM tenants
             WHERE id = :id AND owner_id = :owner_id
             FOR UPDATE'
        );

        $stmt->execute([
            ':id' => $id,
            ':owner_id' => $ownerId
        ]);

        $tenant = $stmt->fetch();

        if (!$tenant) {
            $pdo->rollBack();

            sendJson(404, [
                'success' => false,
                'message' => 'Penghuni tidak ditemukan.'
            ]);
        }

        $roomId = (int)$tenant['room_id'];

        // Menghapus data relasi (keluhan & pembayaran) milik penghuni ini
        // agar tidak terblokir foreign key constraint
        $stmt = $pdo->prepare(
            'DELETE FROM complaints
             WHERE tenant_id = :tenant_id'
        );

        $stmt->execute([
            ':tenant_id' => $id
        ]);

        $stmt = $pdo->prepare(
            'DELETE FROM payments
             WHERE tenant_id = :tenant_id AND owner_id = :owner_id'
        );

        $stmt->execute([
            ':tenant_id' => $id,
            ':owner_id' => $ownerId
        ]);

        // Menghapus penghuni
        $stmt = $pdo->prepare(
            'DELETE FROM tenants
             WHERE id = :id AND owner_id = :owner_id'
        );

        $stmt->execute([
            ':id' => $id,
            ':owner_id' => $ownerId
        ]);

        // Memeriksa apakah masih ada penghuni aktif
        $stmt = $pdo->prepare(
            "SELECT COUNT(*) FROM tenants
             WHERE room_id = :room_id
             AND status = 'aktif'"
        );

        $stmt->execute([
            ':room_id' => $roomId
        ]);

        $activeCount = (int)$stmt->fetchColumn();

        if ($activeCount === 0) {

            $stmt = $pdo->prepare(
                "UPDATE rooms
                 SET status = 'kosong'
                 WHERE id = :room_id AND status = 'terisi'"
            );

            $stmt->execute([
                ':room_id' => $roomId
            ]);
        }

        $pdo->commit();

        sendJson(200, [
            'success' => true,
            'message' => 'Data penghuni berhasil dihapus.'
        ]);
    }

    else {

        sendJson(405, [
            'success' => false,
            'message' => 'Metode HTTP tidak didukung.'
        ]);
    }

} catch (PDOException $e) {

    if ($pdo instanceof PDO && $pdo->inTransaction()) {
        $pdo->rollBack();
    }

    error_log($e->getMessage());

    if ($e->getCode() === '23000') {
        sendJson(409, [
            'success' => false,
            'message' => 'Data tidak dapat diproses karena memiliki duplikasi atau relasi database.'
        ]);
    }

    sendJson(500, [
        'success' => false,
        'message' => 'Terjadi kesalahan pada database.'
    ]);

} catch (Throwable $e) {

    if ($pdo instanceof PDO && $pdo->inTransaction()) {
        $pdo->rollBack();
    }

    error_log($e->getMessage());

    sendJson(500, [
        'success' => false,
        'message' => 'Terjadi kesalahan pada server.'
    ]);
}
