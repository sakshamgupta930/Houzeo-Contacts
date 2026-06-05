# Houzeo Contacts

A premium, modern contacts management application built with **Flutter**, **GetX**, **SQLite**, and **Firebase Firestore**.

The application offers a fully responsive Material 3 user interface with instant UI updates, quick communication shortcuts, and a seamless offline-first synchronization experience.

---

## 🚀 Key Features

* **Contact Management**: Create, edit, view, and delete contacts with a sleek, intuitive card-based layout.
* **Offline-First Synchronization**: 
  * Powered by Firestore's native offline cache. Save, edit, or delete contacts while offline, and the application will automatically sync all changes to the cloud database once you reconnect.
  * Robust SQLite local fallback repository to ensure the application starts up and remains fully functional even if Firebase configuration or initialization fails.
* **Modern Material 3 Design**: Vibrant tailored color palettes, dark/light mode compatibility, and subtle micro-animations.
* **Interactive Loading States**: Tap **Save** or **Delete** to see real-time progress loaders inside the action buttons, avoiding accidental double submissions.
* **Quick Communication Actions**: Call, text, or email contacts with a single tap using native launcher integrations.

---

## 🛠️ Tech Stack & Architecture

* **Framework**: [Flutter](https://flutter.dev) (Dart)
* **State Management & DI**: [GetX](https://pub.dev/packages/get)
* **Local Database**: [SQLite](https://pub.dev/packages/sqflite) (via `sqflite`)
* **Cloud Database**: [Firebase Firestore](https://firebase.google.com/docs/firestore)
* **Architecture Pattern**: Clean Controller-Repository pattern.

---

## 📦 Installation & Setup

### Prerequisites
1. [Flutter SDK](https://docs.flutter.dev/get-started/install) installed on your development machine.
2. Android Studio / VS Code with Dart & Flutter plugins.
3. A connected Android device/emulator or iOS simulator.

### Steps
1. **Clone the Repository**:
   ```bash
   git clone <repository-url>
   cd houzeo_contacts
   ```

2. **Install Dependencies**:
   ```bash
   flutter pub get
   ```

3. **Firebase Setup**:
   * Add your `google-services.json` inside the `android/app/` folder.
   * Add your `GoogleService-Info.plist` inside the `ios/Runner/` folder.

4. **Run the App Locally**:
   ```bash
   flutter run
   ```

5. **Build Release APK (Android)**:
   ```bash
   flutter build apk --release
   ```

---

## 📖 Usage Instructions

### 1. Creating a Contact
* Tap the floating action button (FAB) on the Home Screen.
* Enter the contact details (Name and Phone are validated; Email and Address are optional).
* Click **Save**. The button will show a loading spinner and return to the Home list on success.

### 2. Searching & Filtering
* **Search Bar**: Type any name, phone, email, or address in the search bar to filter instantly.
* **Tabs**: Easily toggle between the **All** tab and the **Favorites** tab.

### 3. Contact Actions (Call, Text, Email)
* Open any contact to view details.
* Tap **Call** or **Text** to open the native dialer/SMS messenger.
* Tap **Email** to write an email via your default email client.

### 4. Editing & Deleting
* To **Edit**: Tap the Edit pencil icon in the details view.
* To **Delete**: Tap the Delete bin icon. A confirmation dialog will pop up. Confirming will show a loading indicator on the delete button before safely removing the contact and returning to the home screen.
