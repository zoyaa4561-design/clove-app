<?php
require_once '../../config/database.php';
$db = (new Database())->getConnection();
$data = readJsonBody();

$email = trim($data['email'] ?? '');
$newPass = $data['new_password'] ?? '';
if ($email === '' || strlen($newPass) < 6) {
  jsonResponse(["error" => "Email dan password baru minimal 6 karakter wajib diisi."], 400);
}

$stmt = $db->prepare("SELECT id FROM users WHERE email = ?");
$stmt->execute([$email]);
if (!$stmt->fetch()) {
  jsonResponse(["error" => "Email tidak ditemukan."], 404);
}

$hash = password_hash($newPass, PASSWORD_BCRYPT);
$upd = $db->prepare("UPDATE users SET password_hash = ? WHERE email = ?");
$upd->execute([$hash, $email]);
jsonResponse(["success" => true, "message" => "Kata sandi berhasil diperbarui."]);
?>
