<?php
// db.php
// Place this file in: C:/xampp/htdocs/flutter_shop/db.php

$host = "localhost";
$user = "root";
$pass = "";          // default XAMPP password is empty
$db   = "flutter_shop";

$conn = new mysqli($host, $user, $pass, $db);

if ($conn->connect_error) {
    die(json_encode([
        "success" => false,
        "message" => "Connection failed: " . $conn->connect_error
    ]));
}

header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, GET");
header("Access-Control-Allow-Headers: Content-Type");
?>
