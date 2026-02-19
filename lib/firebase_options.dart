// File generated from google-services.json - appcompras (appcompras-62bc1)

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    return android;
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyD1UKvr_J7NQvfrFiE_czAge95GXziln3A',
    appId: '1:1071030284537:web',
    messagingSenderId: '1071030284537',
    projectId: 'appcompras-62bc1',
    authDomain: 'appcompras-62bc1.firebaseapp.com',
    storageBucket: 'appcompras-62bc1.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD1UKvr_J7NQvfrFiE_czAge95GXziln3A',
    appId: '1:1071030284537:android:8d2781e8cc9f52f351f228',
    messagingSenderId: '1071030284537',
    projectId: 'appcompras-62bc1',
    storageBucket: 'appcompras-62bc1.firebasestorage.app',
    androidClientId:
        '1071030284537-f0k6bm9kqch3akks2o7ja96uvsbrjg9d.apps.googleusercontent.com',
  );
}
