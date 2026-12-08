<?php
require_once '../../config/database.php';
$db = (new Database())->getConnection();
$period = $_GET['period'] ?? 'mingguan';

$interval = ($period === 'harian') ? '1 DAY' : (($period === 'bulanan') ? '30 DAY' : '7 DAY');
$stmt = $db->query("SELECT COALESCE(SUM(total_amount),0) AS revenue, COUNT(*) AS tx_count FROM orders WHERE status != 'Dibatalkan' AND created_at >= DATE_SUB(NOW(), INTERVAL $interval)");
$summary = $stmt->fetch(PDO::FETCH_ASSOC);
$top = $db->query("SELECT name, sold_count, price FROM products ORDER BY sold_count DESC LIMIT 5")->fetchAll(PDO::FETCH_ASSOC);

jsonResponse(["period" => $period, "summary" => $summary, "top_products" => $top]);
?>
