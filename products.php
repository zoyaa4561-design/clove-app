<?php
require_once '../../config/database.php';
$db = (new Database())->getConnection();
$method = $_SERVER['REQUEST_METHOD'];

if ($method === 'POST') {
  $name = trim($_POST['name'] ?? '');
  if ($name === '') {
    $d = readJsonBody();
    $name = trim($d['name'] ?? '');
    $catId = $d['category_id'] ?? 'cat-m-kaos';
    $price = floatval($d['price'] ?? 149000);
    $orig = floatval($d['original_price'] ?? $price);
    $desc = trim($d['description'] ?? '');
    $material = trim($d['material'] ?? '100% Cotton');
    $stock = intval($d['stock'] ?? 15);
  } else {
    $catId = $_POST['category_id'] ?? 'cat-m-kaos';
    $price = floatval($_POST['price'] ?? 149000);
    $orig = floatval($_POST['original_price'] ?? $price);
    $desc = trim($_POST['description'] ?? '');
    $material = trim($_POST['material'] ?? '100% Cotton');
    $stock = intval($_POST['stock'] ?? 15);
  }

  $slug = strtolower(preg_replace('/[^a-zA-Z0-9]+/', '-', $name)) . '-' . time();
  $disc = ($orig > $price) ? round((($orig - $price) / $orig) * 100) : 0;

  $stmt = $db->prepare("INSERT INTO products (category_id, name, slug, price, original_price, discount_percent, description, material) VALUES (?, ?, ?, ?, ?, ?, ?, ?)");
  $stmt->execute([$catId, $name, $slug, $price, $orig, $disc, $desc, $material]);
  $pid = intval($db->lastInsertId());

  foreach (['S', 'M', 'L', 'XL'] as $sz) {
    $db->prepare("INSERT INTO product_variants (product_id, size, color_name, color_hex, stock) VALUES (?, ?, 'Forest Green', '#344E41', ?)")
       ->execute([$pid, $sz, $stock]);
  }

  if (!empty($_FILES['image']['tmp_name'])) {
    $filename = 'prod_' . $pid . '_' . basename($_FILES['image']['name']);
    $dest = '../../uploads/' . $filename;
    if (move_uploaded_file($_FILES['image']['tmp_name'], $dest)) {
      $db->prepare("INSERT INTO product_images (product_id, image_url, is_primary) VALUES (?, ?, 1)")
         ->execute([$pid, 'uploads/' . $filename]);
    }
  }

  jsonResponse(["success" => true, "product_id" => $pid], 201);
}

if ($method === 'PUT') {
  $d = readJsonBody();
  $id = intval($d['id'] ?? 0);
  $price = floatval($d['price'] ?? 0);
  $orig = floatval($d['original_price'] ?? $price);
  $disc = ($orig > $price) ? round((($orig - $price) / $orig) * 100) : 0;
  $db->prepare("UPDATE products SET name = ?, category_id = ?, price = ?, original_price = ?, discount_percent = ?, description = ?, material = ? WHERE id = ?")
     ->execute([trim($d['name']), $d['category_id'], $price, $orig, $disc, trim($d['description']), trim($d['material']), $id]);
  if (isset($d['stock'])) {
    $db->prepare("UPDATE product_variants SET stock = ? WHERE product_id = ?")->execute([intval($d['stock']), $id]);
  }
  jsonResponse(["success" => true]);
}

if ($method === 'DELETE') {
  $id = intval($_GET['id'] ?? 0);
  $db->prepare("DELETE FROM products WHERE id = ?")->execute([$id]);
  jsonResponse(["success" => true]);
}
?>
