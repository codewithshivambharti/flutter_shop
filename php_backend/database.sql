-- ============================================
-- Run this SQL in phpMyAdmin
-- Go to: http://localhost/phpmyadmin
-- Click "SQL" tab and paste this
-- ============================================

CREATE DATABASE IF NOT EXISTS flutter_shop;
USE flutter_shop;

-- Users table
CREATE TABLE IF NOT EXISTS users (
    id       INT AUTO_INCREMENT PRIMARY KEY,
    name     VARCHAR(100) NOT NULL,
    email    VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL
);

-- Orders table
CREATE TABLE IF NOT EXISTS orders (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    user_id    INT NOT NULL,
    total      DECIMAL(10,2) NOT NULL,
    card_last4 VARCHAR(4),
    items      TEXT,
    status     VARCHAR(50) DEFAULT 'paid',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id)
);
