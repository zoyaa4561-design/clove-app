<?php
require_once '../../config/database.php';
$db = (new Database())->getConnection();
$id = intval($_GET['id'] ?? 0);

$stmt = $db->prepare("SELECT p.*, c.name AS category_name, c.gender_group FROM products p JOIN categories c ON p.category_id = c.id WHERE p.id = ?");
$stmt->execute([$id]);
$product = $stmt->fetch(PDO::FETCH_ASSOC);
if (!$product) {
  jsonResponse(["error" => "Produk tidak ditemukan."], 404);
}

$vStmt = $db->prepare("SELECT * FROM product_variants WHERE product_id = ?");
$vStmt->execute([$id]);
$product['variants'] = $vStmt->fetchAll(PDO::FETCH_ASSOC);

$rStmt = $db->prepare("SELECT r.*, u.name AS user_name FROM reviews r JOIN users u ON r.user_id = u.id WHERE r.product_id = ? ORDER BY r.created_at DESC");
$rStmt->execute([$id]);
$product['reviews'] = $rStmt->fetchAll(PDO::FETCH_ASSOC);

jsonResponse(["product" => $product]);
?>
