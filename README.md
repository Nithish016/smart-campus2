# Smart Campus Ecosystem

A unified digital campus platform built with Flutter, Firebase Authentication, and Cloud Firestore.

## Developer
* **Developer Name:** Gubba Nithish

## Features
- **Role-Based Access & Authentication:**
  - Secure login, registration, and password reset powered by Firebase Authentication.
  - Role management stored in Firestore (`users` collection with `uid`, `email`, `role`, and `createdAt`).
  - Dedicated dashboards and flows for **Student**, **Faculty**, and **Canteen Management**.
- **Student Portal:**
  - Study materials, previous exam question papers, video lectures, quiz center, campus events, announcements, and smart canteen menu.
- **Faculty Portal:**
  - Upload notes, question papers, video lectures, manage quizzes, schedule campus events, and content management.
- **Smart Canteen:**
  - Interactive menu, shopping cart, order placement with **Token Number** generation and **Estimated Preparation Time**.

## Tech Stack
- **Framework:** Flutter (Dart)
- **Backend & Auth:** Firebase Authentication & Cloud Firestore

## Getting Started

1. Clone the repository.
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Run the app:
   ```bash
   flutter run
   ```

## Testing & Analysis
- Run static analysis:
  ```bash
  flutter analyze
  ```
- Run unit/widget tests:
  ```bash
  flutter test
  ```

## Building for Production
- **Android APK:**
  ```bash
  flutter build apk --release
  ```
- **Web:**
  ```bash
  flutter build web --release
  ```
