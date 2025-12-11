import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return const FirebaseOptions(
        apiKey: 'AIzaSyDrsua9C_m6Is2ZHMdCU1izfO2nQaoWvZM',
        appId: '1:155340448808:web:7da567ed1216bfb9ee411d',
        messagingSenderId: '155340448808',
        projectId: 'plant-disease-detection-fa6f5',
        authDomain: 'plant-disease-detection-fa6f5.firebaseapp.com',
        storageBucket: 'plant-disease-detection-fa6f5.appspot.com',
        measurementId: 'G-KF0C47TT5X',
      );
    }
    return const FirebaseOptions(
      apiKey: 'REPLACE',
      appId: 'REPLACE',
      messagingSenderId: 'REPLACE',
      projectId: 'REPLACE',
      storageBucket: 'REPLACE',
    );
  }
}
