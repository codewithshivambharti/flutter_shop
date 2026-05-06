<?php
// signup.php
// URL: http://localhost/flutter_shop/signup.php

include 'db.php';

$data = json_decode(file_get_contents("php://input"), true);

$name     = $conn->real_escape_string($data['name']);
$email    = $conn->real_escape_string($data['email']);
$password = md5($data['password']); // simple md5 hash (beginner level)

// Check if email already exists
$check = $conn->query("SELECT id FROM users WHERE email='$email'");
if ($check->num_rows > 0) {
    echo json_encode(["success" => false, "message" => "Email already exists"]);
    exit;
}

$sql = "INSERT INTO users (name, email, password) VALUES ('$name', '$email', '$password')";

if ($conn->query($sql)) {
    echo json_encode(["success" => true, "message" => "Account created successfully"]);
} else {
    echo json_encode(["success" => false, "message" => "Signup failed"]);
}
?>
