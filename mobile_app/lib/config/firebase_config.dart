import 'package:firebase_core/firebase_core.dart';
import 'dart:io' show Platform;

class FirebaseConfig {
  // Configuración para Android (desde google-services.json)
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyB1-couV8rasRNSYAqja5ZuLi-TVPO-oHs',
    appId: '1:740932916922:android:d089241bd4e5b5107a1483',
    messagingSenderId: '740932916922',
    projectId: 'win2win-ecuador-9a148',
    storageBucket: 'win2win-ecuador-9a148.firebasestorage.app',
  );

  // Configuración para iOS (desde GoogleService-Info.plist)
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCnVyZZfIfdo9pmo0Y3lmAJzmZtB4yTY4Y',
    appId: '1:740932916922:ios:ba5874f687a220917a1483',
    messagingSenderId: '740932916922',
    projectId: 'win2win-ecuador-9a148',
    storageBucket: 'win2win-ecuador-9a148.firebasestorage.app',
    iosBundleId: 'com.win2win.ecuador',
  );

  // Configuración para Web
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAscZozWUGBAA5GNpm4CWWpN2oNqpHcvfk',
    appId: '1:740932916922:web:d1a738c9bdde5fe97a1483',
    messagingSenderId: '740932916922',
    projectId: 'win2win-ecuador-9a148',
    storageBucket: 'win2win-ecuador-9a148.firebasestorage.app',
    authDomain: 'win2win-ecuador-9a148.firebaseapp.com',
  );

  static FirebaseOptions get currentPlatform {
    // En Flutter web, Platform no está disponible
    try {
      if (Platform.isIOS) {
        return ios;
      } else if (Platform.isAndroid) {
        return android;
      }
    } catch (e) {
      // Si falla, asumimos que es web
      return web;
    }
    return web;
  }
}

