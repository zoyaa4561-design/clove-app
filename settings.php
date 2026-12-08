<?php
require_once '../../config/database.php';
$db = (new Database())->getConnection();
$method = $_SERVER['REQUEST_METHOD'];

if ($method === 'GET') {
  $s = $db->query("SELECT * FROM store_settings WHERE id = 1")->fetch(PDO::FETCH_ASSOC);
  jsonResponse(["settings" => $s]);
}

if ($method === 'PUT') {
  $d = readJsonBody();
  $db->prepare("UPDATE store_settings SET store_name = ?, tagline = ?, contact_phone = ?, contact_email = ?, operational_hours = ?, banner_title = ?, about_intro = ?, vision = ? WHERE id = 1")
     ->execute([
       $d['store_name'] ?? 'CLOVE.',
       $d['tagline'] ?? 'Your Style, Your Story',
       $d['contact_phone'] ?? '',
       $d['contact_email'] ?? '',
       $d['operational_hours'] ?? '',
       $d['banner_title'] ?? '',
       $d['about_intro'] ?? '',
       $d['vision'] ?? '',
     ]);
  jsonResponse(["success" => true]);
}
?>
