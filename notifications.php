<?php
require_once '../../config/database.php';
$db = (new Database())->getConnection();
$method = $_SERVER['REQUEST_METHOD'];

if ($method === 'GET') {
  $role = $_GET['role'] ?? 'customer';
  $userId = intval($_GET['user_id'] ?? 0);
  if ($role === 'admin') {
    $stmt = $db->query("SELECT * FROM notifications WHERE target_role = 'admin' ORDER BY created_at DESC");
  } else {
    $stmt = $db->prepare("SELECT * FROM notifications WHERE target_role = 'customer' AND (user_id IS NULL OR user_id = ?) ORDER BY created_at DESC");
    $stmt->execute([$userId]);
  }
  jsonResponse(["notifications" => $stmt->fetchAll(PDO::FETCH_ASSOC)]);
}

if ($method === 'PUT') {
  $d = readJsonBody();
  $role = $d['role'] ?? 'customer';
  $db->prepare("UPDATE notifications SET is_read = 1 WHERE target_role = ?")->execute([$role]);
  jsonResponse(["success" => true]);
}
?>
