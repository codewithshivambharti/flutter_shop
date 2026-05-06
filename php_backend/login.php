<?php
// login.php
// URL: http://localhost/flutter_shop/login.php

include 'db.php';

$data = json_decode(file_get_contents("php://input"), true);

$email    = $conn->real_escape_string($data['email']);
$password = md5($data['password']);

$sql    = "SELECT id, name, email FROM users WHERE email='$email' AND password='$password'";
$result = $conn->query($sql);

if ($result->num_rows === 1) {
    $user = $result->fetch_assoc();
    echo json_encode([
        "success" => true,
        "message" => "Login successful",
        "user"    => $user
    ]);
} else {
    echo json_encode(["success" => false, "message" => "Invalid email or password"]);
}
?>
