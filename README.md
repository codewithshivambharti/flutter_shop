# Flutter Shop — Beginner Ecommerce App
## XAMPP + Flutter + Provider

---

## 📁 Project Structure

```
flutter_shop/
├── lib/
│   ├── main.dart
│   ├── providers/
│   │   ├── auth_provider.dart   ← Login/Signup API calls
│   │   └── cart_provider.dart   ← Cart + Place Order
│   └── screens/
│       ├── login_screen.dart
│       ├── signup_screen.dart
│       ├── home_screen.dart     ← Product cards
│       ├── cart_screen.dart
│       └── payment_screen.dart  ← Card payment form
├── php_backend/
│   ├── db.php           ← Database connection
│   ├── signup.php
│   ├── login.php
│   ├── place_order.php
│   └── database.sql     ← Run this in phpMyAdmin
└── pubspec.yaml
```

---

## ⚙️ STEP 1 — Setup XAMPP

1. Open **XAMPP** → Start **Apache** and **MySQL**
2. Go to `http://localhost/phpmyadmin`
3. Click **SQL** tab
4. Copy contents of `database.sql` and run it
5. Copy the `php_backend/` folder to:
   - Windows: `C:/xampp/htdocs/flutter_shop/`
   - Mac: `/Applications/XAMPP/htdocs/flutter_shop/`

Test URLs in browser:
- `http://localhost/flutter_shop/login.php`  → should return JSON

---

## ⚙️ STEP 2 — Setup Flutter

1. Run: `flutter pub get`
2. Open `lib/providers/auth_provider.dart`
3. Change `baseUrl`:
   - **Emulator**: `http://10.0.2.2/flutter_shop`
   - **Real device**: `http://YOUR_PC_IP/flutter_shop`
     (find your IP: run `ipconfig` on Windows, `ifconfig` on Mac)

---

## ▶️ STEP 3 — Run

```bash
flutter run
```

---

## 📱 App Flow

```
Login / Signup
     ↓
Home Screen (Product Cards Grid)
     ↓
Add to Cart → Cart Screen
     ↓
Payment Screen (Card Form)
     ↓
Order saved to MySQL → Success!
```

---

## 🔑 Test Card (any fake values work)
- Card Number: `4111 1111 1111 1111`
- Expiry: `12/26`
- CVV: `123`

---

## 📦 Dependencies
- `provider` — State management
- `http` — API calls to XAMPP
- `shared_preferences` — Save user session
