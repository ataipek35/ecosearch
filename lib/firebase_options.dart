// Placeholder file generated so the project compiles before running FlutterFire CLI.
// Run `flutterfire configure` in the project root to replace this file with your
// actual Firebase project configuration (Android & iOS).
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions have not been configured for web - '
        'run `flutterfire configure` to generate your Firebase options.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDDutbiRxLtxPdiFh8zyQTODuUBH5GWo2U',
    appId: '1:680393103291:android:7681ac41d4886252fb169e',
    messagingSenderId: '680393103291',
    projectId: 'ecosearch-e266d',
    storageBucket: 'ecosearch-e266d.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCH24u-09ih7qHT5zJfsjbrhPlevyZd0x4',
    appId: '1:680393103291:ios:ff538be570b41187fb169e',
    messagingSenderId: '680393103291',
    projectId: 'ecosearch-e266d',
    storageBucket: 'ecosearch-e266d.firebasestorage.app',
    androidClientId: '680393103291-n461krkqe4fhtpg8st9dpjmhm19nhh8j.apps.googleusercontent.com',
    iosClientId: '680393103291-ffe74k3usot6glco2nv7ifq77ef5e1ib.apps.googleusercontent.com',
    iosBundleId: 'com.example.ecoSearch',
  );
}
