import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  DefaultFirebaseOptions._();

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        return android;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBjvE97Zqa9OTeERYIw5WX1ERZOKTP5J6o',
    appId: '1:235719800668:web:9ed9848ac42ff82badb399',
    messagingSenderId: '235719800668',
    projectId: 'bandpat-4a6c9',
    authDomain: 'bandpat-4a6c9.firebaseapp.com',
    storageBucket: 'bandpat-4a6c9.firebasestorage.app',
    measurementId: 'G-6BQQR6X94S',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyA7bdwHqo4blUJRu3NflmfNFb2-e-4sk5E',
    appId: '1:235719800668:android:c6b0f6057976226eadb399',
    messagingSenderId: '235719800668',
    projectId: 'bandpat-4a6c9',
    storageBucket: 'bandpat-4a6c9.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAB82yQjJkBncQSx0zn0FRzu-VZjtR21aM',
    appId: '1:235719800668:ios:569f90e20f706e61adb399',
    messagingSenderId: '235719800668',
    projectId: 'bandpat-4a6c9',
    storageBucket: 'bandpat-4a6c9.firebasestorage.app',
    iosBundleId: 'com.example.bandpath',
  );
}
