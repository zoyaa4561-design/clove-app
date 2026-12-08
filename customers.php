<?php
require_once '../../config/database.php';
$db = (new Database())->getConnection();
$sql = "SELECT u.id, u.name, u.username, u.email, u.phone, u.created_at,
               COUNT(o.id) AS order_count,
               COALESCE(SUM(CASE WHEN o.status != 'Dibatalkan' THEN o.total_amount ELSE 0 END), 0) AS total_spend
        FROM users u
        LEFT JOIN orders o ON o.user_id = u.id
        WHERE u.role = 'customer'
        GROUP BY u.id
        ORDER BY u.created_at DESC";
jsonResponse(["customers" => $db->query($sql)->fetchAll(PDO::FETCH_ASSOC)]);
?>
