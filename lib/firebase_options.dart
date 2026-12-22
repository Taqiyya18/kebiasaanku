import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions belum dikonfigurasi untuk Web.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions hanya dikonfigurasi untuk Android.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDa2ihgdzE1z159NbGM97_vlKDe7hyWLYY',
    appId: '1:533851640841:android:92c4b818cd6b15e673d4d8',
    messagingSenderId: '533851640841',
    projectId: 'kebiasaanku-app-akunt090',
    storageBucket: 'kebiasaanku-app-akunt090.firebasestorage.app',
  );
}
