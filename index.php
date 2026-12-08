<?php
require_once '../../config/database.php';
$db = (new Database())->getConnection();
$method = $_SERVER['REQUEST_METHOD'];

if ($method === 'GET') {
  $userId = intval($_GET['user_id'] ?? 1);
  $stmt = $db->prepare("SELECT p.*, c.name AS category_name FROM wishlists w JOIN products p ON w.product_id = p.id JOIN categories c ON p.category_id = c.id WHERE w.user_id = ?");
  $stmt->execute([$userId]);
  jsonResponse(["wishlist" => $stmt->fetchAll(PDO::FETCH_ASSOC)]);
}

if ($method === 'POST') {
  $data = readJsonBody();
  $userId = intval($data['user_id'] ?? 1);
  $productId = intval($data['product_id'] ?? 0);
  $check = $db->prepare("SELECT id FROM wishlists WHERE user_id = ? AND product_id = ?");
  $check->execute([$userId, $productId]);
  if ($check->fetch()) {
    $db->prepare("DELETE FROM wishlists WHERE user_id = ? AND product_id = ?")->execute([$userId, $productId]);
    jsonResponse(["wishlisted" => false]);
  } else {
    $db->prepare("INSERT INTO wishlists (user_id, product_id) VALUES (?, ?)")->execute([$userId, $productId]);
    jsonResponse(["wishlisted" => true]);
  }
}
?>
