import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
///
/// Example:
/// ```dart
/// import 'firebase_options.dart';
/// // ...
/// await Firebase.initializeApp(
///   options: DefaultFirebaseOptions.currentPlatform,
/// );
/// ```
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAFPRfDs1gVrYMVzbjZnGUYPbEYOz6hMeI',
    appId: '1:558547924741:web:9e5ecfd2d6560594f1a96c',
    messagingSenderId: '558547924741',
    projectId: 'attend23-466aa',
    authDomain: 'attend23-466aa.firebaseapp.com',
    storageBucket: 'attend23-466aa.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAFPRfDs1gVrYMVzbjZnGUYPbEYOz6hMeI',
    appId: '1:558547924741:android:9e5ecfd2d6560594f1a96c',
    messagingSenderId: '558547924741',
    projectId: 'attend23-466aa',
    storageBucket: 'attend23-466aa.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAFPRfDs1gVrYMVzbjZnGUYPbEYOz6hMeI',
    appId: '1:558547924741:ios:9e5ecfd2d6560594f1a96c',
    messagingSenderId: '558547924741',
    projectId: 'attend23-466aa',
    storageBucket: 'attend23-466aa.firebasestorage.app',
    iosBundleId: 'com.example.attendease_app',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyAFPRfDs1gVrYMVzbjZnGUYPbEYOz6hMeI',
    appId: '1:558547924741:macos:9e5ecfd2d6560594f1a96c',
    messagingSenderId: '558547924741',
    projectId: 'attend23-466aa',
    storageBucket: 'attend23-466aa.firebasestorage.app',
    iosBundleId: 'com.example.attendease_app',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyAFPRfDs1gVrYMVzbjZnGUYPbEYOz6hMeI',
    appId: '1:558547924741:windows:9e5ecfd2d6560594f1a96c',
    messagingSenderId: '558547924741',
    projectId: 'attend23-466aa',
    authDomain: 'attend23-466aa.firebaseapp.com',
    storageBucket: 'attend23-466aa.firebasestorage.app',
  );
}
