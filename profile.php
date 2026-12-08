<?php
require_once '../../config/database.php';
$db = (new Database())->getConnection();
$method = $_SERVER['REQUEST_METHOD'];

if ($method === 'GET') {
  $userId = intval($_GET['user_id'] ?? 1);
  $stmt = $db->prepare("SELECT id, name, username, email, phone, role, created_at FROM users WHERE id = ?");
  $stmt->execute([$userId]);
  jsonResponse(["user" => $stmt->fetch(PDO::FETCH_ASSOC)]);
}

if ($method === 'PUT') {
  $data = readJsonBody();
  $userId = intval($data['user_id'] ?? 1);
  if (!empty($data['new_password'])) {
    $hash = password_hash($data['new_password'], PASSWORD_BCRYPT);
    $db->prepare("UPDATE users SET password_hash = ? WHERE id = ?")->execute([$hash, $userId]);
  }
  if (!empty($data['name'])) {
    $db->prepare("UPDATE users SET name = ?, email = ?, phone = ? WHERE id = ?")
       ->execute([trim($data['name']), trim($data['email']), trim($data['phone'] ?? ''), $userId]);
  }
  $stmt = $db->prepare("SELECT id, name, username, email, phone, role, created_at FROM users WHERE id = ?");
  $stmt->execute([$userId]);
  jsonResponse(["success" => true, "user" => $stmt->fetch(PDO::FETCH_ASSOC)]);
}
?>
