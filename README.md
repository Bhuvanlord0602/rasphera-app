# Rasphera presents SANTULAN

A Flutter mobile application with Firebase authentication and role-based access control for three user types: Family Members, Caregivers, and Researchers/Admins.

## Features

✅ **Splash Screen with Video**
- Displays Rasphera video on app startup
- Custom branding: "Rasphera presents SANTULAN"

✅ **Firebase Authentication**
- Secure email/password authentication
- Real-time auth state management

✅ **Role-Based Authorization**
- Family Member Dashboard
- Caregiver Dashboard
- Researcher/Admin Dashboard

✅ **Cross-Platform Support**
- iOS
- Android
- Web (via Flutter Web)

## Project Structure

```
lib/
├── main.dart                        # App entry point
├── firebase_options.dart            # Firebase configuration
├── providers/
│   └── auth_provider.dart          # Auth state management
├── screens/
│   ├── splash_screen.dart          # Video splash screen
│   ├── login_screen.dart
│   ├── signup_screen.dart
│   ├── family_member_screen.dart
│   ├── caregiver_screen.dart
│   └── admin_screen.dart
└── router/
    └── router.dart                  # GoRouter navigation
```

## Setup Instructions

### Prerequisites

- Flutter SDK 3.0+
- Firebase project set up at [firebase.google.com](https://firebase.google.com)
- Xcode (for iOS) and/or Android Studio (for Android)

### Installation

1. **Clone and navigate to project**:
   ```bash
   cd path/to/Rasphera
   ```

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Configure Firebase**:
   - Go to your Firebase project console
   - Create an iOS and Android app
   - Download `GoogleService-Info.plist` (iOS) and `google-services.json` (Android)
   - Place them in the appropriate project directories:
     - iOS: `ios/Runner/GoogleService-Info.plist`
     - Android: `android/app/google-services.json`

4. **Update Firebase Config** in `lib/firebase_options.dart`

5. **Add Rasphera Video**:
   - Update the video URL in `lib/screens/splash_screen.dart`
   - Or place a local video in `assets/videos/`

### Running the App

**iOS**:
```bash
flutter run -d iPhone
```

**Android**:
```bash
flutter run -d android
```

**Web**:
```bash
flutter run -d chrome
```

## Firestore Schema

Create a `users` collection in Firestore with:

```
users/
  {userId}/
    - email: string
    - role: string (Family Member | Caregiver | Researcher/Admin)
    - createdAt: timestamp
    - displayName: string
```

## Features by Role

### Family Member
- View family updates
- Message caregivers
- View health reports
- Emergency contacts

### Caregiver
- Patient list management
- Log health data
- View schedules
- Care plan management

### Researcher/Admin
- User management
- Data analytics
- Research reports
- System settings
- Audit logs

## Dependencies

- `firebase_core`: Firebase core library
- `firebase_auth`: Firebase authentication
- `cloud_firestore`: Firestore database
- `video_player`: Video playback
- `go_router`: Navigation
- `provider`: State management
