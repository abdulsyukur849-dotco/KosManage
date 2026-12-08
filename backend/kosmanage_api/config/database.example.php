<?php

// Salin file ini menjadi `database.php` lalu sesuaikan kredensial MySQL Anda.
$host = '127.0.0.1';
$port = '3306';
$dbname = 'kosmanage_db';
$username = 'root';
$password = '';

$dsn = "mysql:host=$host;port=$port;dbname=$dbname;charset=utf8mb4";

$options = [
    PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
    PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
    PDO::ATTR_EMULATE_PREPARES => false,
];

try {
    $pdo = new PDO(
        $dsn,
        $username,
        $password,
        $options
    );

    return $pdo;
} catch (PDOException $e) {
    error_log('Database connection error: ' . $e->getMessage());

    throw new RuntimeException(
        'Database error: ' . $e->getMessage()
    );
}
