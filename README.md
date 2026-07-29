# 🪑 FurniHome

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.x-blue?logo=flutter" alt="Flutter">
  <img src="https://img.shields.io/badge/Dart-3.x-blue?logo=dart" alt="Dart">
  <img src="https://img.shields.io/badge/Firebase-Cloud-orange?logo=firebase" alt="Firebase">
  <img src="https://img.shields.io/badge/Platform-Android-success" alt="Android">
  <img src="https://img.shields.io/badge/State%20Management-Provider-green" alt="Provider">
</p>

A mobile furniture e-commerce application developed using **Flutter** and **Firebase**. FurniHome allows users to browse furniture products, search items, manage shopping carts, complete purchases, upload payment proofs, manage delivery addresses with GPS integration, and track order status in real time.

This project was developed as part of the **Junior Mobile Programmer Competency Assessment (BNSP)**.

---

# ✨ Features

## 👤 User Features
- User Registration & Login
- Browse Furniture Products
- Product Search
- Product Details
- Shopping Cart
- Checkout
- Multiple Delivery Addresses
- GPS Location Detection
- Upload Payment Proof
- Order History
- Real-time Order Status
- User Profile Management

## 👨‍💼 Admin Features
- Product Management (CRUD)
- Product Image Management
- Payment Verification
- Order Management
- Order Status Update

---

# 🛠 Tech Stack

| Category | Technology |
|----------|------------|
| Framework | Flutter |
| Language | Dart |
| Backend | Firebase |
| Authentication | Firebase Authentication |
| Database | Cloud Firestore |
| State Management | Provider |
| Maps | Flutter Map (OpenStreetMap) |
| Location | Geolocator & Geocoding |
| Image Storage | Base64 (Cloud Firestore) |

---

# ☁️ Database Collections

The application uses Cloud Firestore with the following collections:

```text
users
products
cart
addresses
orders
```

---

# 📂 Project Structure

```text
lib
├── models
├── providers
├── screens
├── services
├── widgets
├── utils
└── main.dart
```

---

# 📸 Application Screenshots

> Add screenshots of your application in the `screenshots` folder.

- Login
- Register
- Home
- Product Detail
- Shopping Cart
- Checkout
- Orders
- Profile
- Admin Dashboard

---

# 🚀 Getting Started

Clone this repository:

```bash
git clone https://github.com/Herumudzaqi/FurniHome.git
```

Move into the project directory:

```bash
cd FurniHome
```

Install dependencies:

```bash
flutter pub get
```

Run the application:

```bash
flutter run
```

---

# 🎯 Project Objectives

This project demonstrates the implementation of a complete mobile e-commerce application using Flutter and Firebase, including:

- User Authentication
- Cloud Firestore Database
- State Management with Provider
- GPS & Location Services
- Shopping Cart & Checkout
- Payment Verification
- Real-time Order Tracking

---

# 📚 Dependencies

- Flutter
- Firebase Authentication
- Cloud Firestore
- Provider
- Flutter Map
- Geolocator
- Geocoding
- Image Picker
- Cached Network Image

---

# 📄 License

This project is created for educational purposes and as a portfolio project for mobile application development.

---

⭐ **If you like this project, consider giving it a star on GitHub!**