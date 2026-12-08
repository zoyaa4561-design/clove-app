<?php
require_once '../../config/database.php';
$db = (new Database())->getConnection();

$totalSales = $db->query("SELECT COALESCE(SUM(total_amount),0) FROM orders WHERE status != 'Dibatalkan'")->fetchColumn();
$totalOrders = $db->query("SELECT COUNT(*) FROM orders")->fetchColumn();
$totalProducts = $db->query("SELECT COUNT(*) FROM products")->fetchColumn();
$totalCustomers = $db->query("SELECT COUNT(*) FROM users WHERE role = 'customer'")->fetchColumn();

$recentOrders = $db->query("SELECT o.*, u.name AS customer_name FROM orders o JOIN users u ON o.user_id = u.id ORDER BY o.created_at DESC LIMIT 5")->fetchAll(PDO::FETCH_ASSOC);
$topProducts = $db->query("SELECT id, name, price, sold_count FROM products ORDER BY sold_count DESC LIMIT 5")->fetchAll(PDO::FETCH_ASSOC);

jsonResponse([
  "total_sales" => (float)$totalSales,
  "total_orders" => (int)$totalOrders,
  "total_products" => (int)$totalProducts,
  "total_customers" => (int)$totalCustomers,
  "recent_orders" => $recentOrders,
  "top_products" => $topProducts
]);
?>
