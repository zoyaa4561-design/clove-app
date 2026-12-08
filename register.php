<?php
require_once '../../config/database.php';
$db = (new Database())->getConnection();
$data = readJsonBody();

$name = trim($data['name'] ?? '');
$username = trim($data['username'] ?? '');
$email = trim($data['email'] ?? '');
$phone = trim($data['phone'] ?? '');
$password = $data['password'] ?? '';

if ($name === '' || $email === '' || strlen($password) < 6) {
  jsonResponse(["error" => "Nama, email, dan password minimal 6 karakter wajib diisi."], 400);
}
if ($username === '') {
  $username = explode('@', $email)[0];
}

$check = $db->prepare("SELECT id FROM users WHERE email = ? OR username = ?");
$check->execute([$email, $username]);
if ($check->fetch()) {
  jsonResponse(["error" => "Email atau username sudah terdaftar."], 409);
}

$hash = password_hash($password, PASSWORD_BCRYPT);
$stmt = $db->prepare("INSERT INTO users (name, username, email, phone, password_hash, role) VALUES (?, ?, ?, ?, ?, 'customer')");
$stmt->execute([$name, $username, $email, $phone, $hash]);
$uid = $db->lastInsertId();

$uStmt = $db->prepare("SELECT id, name, username, email, phone, role, created_at FROM users WHERE id = ?");
$uStmt->execute([$uid]);
jsonResponse(["success" => true, "user" => $uStmt->fetch(PDO::FETCH_ASSOC)], 201);
?>
