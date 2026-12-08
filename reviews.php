<?php
require_once '../../config/database.php';
$db = (new Database())->getConnection();
$data = readJsonBody();

$productId = intval($data['product_id'] ?? 0);
$userId = intval($data['user_id'] ?? 1);
$rating = max(1, min(5, intval($data['rating'] ?? 5)));
$comment = trim($data['comment'] ?? '');

if ($productId <= 0 || $comment === '') {
  jsonResponse(["error" => "Ulasan tidak boleh kosong."], 400);
}

$db->prepare("INSERT INTO reviews (product_id, user_id, rating, comment) VALUES (?, ?, ?, ?)")
   ->execute([$productId, $userId, $rating, $comment]);

$avgStmt = $db->prepare("SELECT AVG(rating) AS avg_r, COUNT(*) AS cnt FROM reviews WHERE product_id = ?");
$avgStmt->execute([$productId]);
$stats = $avgStmt->fetch(PDO::FETCH_ASSOC);

$db->prepare("UPDATE products SET rating = ?, review_count = review_count + 1 WHERE id = ?")
   ->execute([round(floatval($stats['avg_r']), 1), $productId]);

jsonResponse(["success" => true], 201);
?>
