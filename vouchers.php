<?php
require_once '../../config/database.php';
$db = (new Database())->getConnection();
$stmt = $db->query("SELECT * FROM vouchers WHERE is_active = 1");
jsonResponse(["vouchers" => $stmt->fetchAll(PDO::FETCH_ASSOC)]);
?>
