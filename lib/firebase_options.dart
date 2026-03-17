import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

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
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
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
    apiKey: 'AIzaSyAfCMjj8y325UQz45D8nKBN0bUPT8yAel0',
    appId: '1:11848907757:web:684b451e98415b68e685e4',
    messagingSenderId: '11848907757',
    projectId: 'mobile-app-c5ed7',
    authDomain: 'mobile-app-c5ed7.firebaseapp.com',
    storageBucket: 'mobile-app-c5ed7.firebasestorage.app',
    measurementId: 'G-NYSZGYH08K',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAfCMjj8y325UQz45D8nKBN0bUPT8yAel0',
    appId: '1:11848907757:web:684b451e98415b68e685e4',
    messagingSenderId: '11848907757',
    projectId: 'mobile-app-c5ed7',
    storageBucket: 'mobile-app-c5ed7.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAfCMjj8y325UQz45D8nKBN0bUPT8yAel0',
    appId: '1:11848907757:web:684b451e98415b68e685e4',
    messagingSenderId: '11848907757',
    projectId: 'mobile-app-c5ed7',
    storageBucket: 'mobile-app-c5ed7.firebasestorage.app',
    iosBundleId: 'com.example.travelPlanner',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyAfCMjj8y325UQz45D8nKBN0bUPT8yAel0',
    appId: '1:11848907757:web:684b451e98415b68e685e4',
    messagingSenderId: '11848907757',
    projectId: 'mobile-app-c5ed7',
    storageBucket: 'mobile-app-c5ed7.firebasestorage.app',
    iosBundleId: 'com.example.travelPlanner',
  );
}