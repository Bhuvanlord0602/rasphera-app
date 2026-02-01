// IMPORTANT: Replace these placeholder values with your actual Firebase credentials

import 'package:firebase_core/firebase_core.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    return const FirebaseOptions(
      apiKey: "YOUR_FIREBASE_API_KEY_HERE",
      authDomain: "your-project.firebaseapp.com",
      projectId: "your-project-id",
      storageBucket: "your-project.appspot.com",
      messagingSenderId: "your-messaging-sender-id",
      appId: "1:your-app-id:ios:your-ios-app-id",
      iosBundleId: 'com.santulan.app',
    );
  }
}
