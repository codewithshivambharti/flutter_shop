<?php
// place_order.php
// URL: http://localhost/flutter_shop/place_order.php

include 'db.php';

$data = json_decode(file_get_contents("php://input"), true);

$user_id    = (int) $data['user_id'];
$total      = (float) $data['total'];
$card_last4 = $conn->real_escape_string($data['card_last4']); // last 4 digits only (never store full card)
$items      = $conn->real_escape_string(json_encode($data['items'])); // cart items as JSON string

// Save order
$sql = "INSERT INTO orders (user_id, total, card_last4, items, status, created_at)
        VALUES ('$user_id', '$total', '$card_last4', '$items', 'paid', NOW())";

if ($conn->query($sql)) {
    echo json_encode([
        "success"  => true,
        "message"  => "Order placed successfully!",
        "order_id" => $conn->insert_id
    ]);
} else {
    echo json_encode(["success" => false, "message" => "Order failed"]);
}
?>
