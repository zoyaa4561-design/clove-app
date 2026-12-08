<?php
require_once '../../config/database.php';
$db = (new Database())->getConnection();
$method = $_SERVER['REQUEST_METHOD'];

if ($method === 'GET') {
  $userId = intval($_GET['user_id'] ?? 1);
  $stmt = $db->prepare("SELECT * FROM addresses WHERE user_id = ? ORDER BY is_default DESC, id DESC");
  $stmt->execute([$userId]);
  jsonResponse(["addresses" => $stmt->fetchAll(PDO::FETCH_ASSOC)]);
}

if ($method === 'POST') {
  $d = readJsonBody();
  $stmt = $db->prepare("INSERT INTO addresses (user_id, label, recipient_name, phone, street, city, province, postal_code, is_default) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)");
  $stmt->execute([
    intval($d['user_id'] ?? 1),
    trim($d['label'] ?? 'Rumah'),
    trim($d['recipient_name'] ?? ''),
    trim($d['phone'] ?? ''),
    trim($d['street'] ?? ''),
    trim($d['city'] ?? ''),
    trim($d['province'] ?? ''),
    trim($d['postal_code'] ?? ''),
    !empty($d['is_default']) ? 1 : 0,
  ]);
  jsonResponse(["success" => true, "id" => $db->lastInsertId()], 201);
}

if ($method === 'DELETE') {
  $id = intval($_GET['id'] ?? 0);
  $db->prepare("DELETE FROM addresses WHERE id = ?")->execute([$id]);
  jsonResponse(["success" => true]);
}
?>
