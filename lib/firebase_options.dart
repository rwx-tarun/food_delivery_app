// Firebase configuration for the `currynest` project, in the same format that
// `flutterfire configure` generates.
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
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
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for '
          '$defaultTargetPlatform. Run `flutterfire configure` to add it.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBFEWn0Q7KybWBFd4PFXCEVVz8F8QNNAyk',
    appId: '1:451878305061:web:ebb3d511ef94f8038f6ecc',
    messagingSenderId: '451878305061',
    projectId: 'currynest',
    authDomain: 'currynest.firebaseapp.com',
    storageBucket: 'currynest.firebasestorage.app',
    measurementId: 'G-HH1GZ27WYL',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD_IiMYmsCwkzhClamoyFr9OwYM_MHFf-4',
    appId: '1:451878305061:android:075aed16f6688a6c8f6ecc',
    messagingSenderId: '451878305061',
    projectId: 'currynest',
    storageBucket: 'currynest.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCyks7szRW2Y112J-kyiBBM9l7ZiWT0_Hs',
    appId: '1:451878305061:ios:a08c4363251503368f6ecc',
    messagingSenderId: '451878305061',
    projectId: 'currynest',
    storageBucket: 'currynest.firebasestorage.app',
    iosBundleId: 'com.zesty.food',
  );
}
