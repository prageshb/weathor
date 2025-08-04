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

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAGf8YFJWUOJs4a40aWsizxZc20ECdNA3c',
    appId: '1:729744434345:android:1f908ea0dd4dc9664c35b8',
    messagingSenderId: '729744434345',
    projectId: 'weathor',
    storageBucket: 'weathor.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAGf8YFJWUOJs4a40aWsizxZc20ECdNA3c',
    appId: '1:729744434345:ios:3ad26bb23f6cefcc4c35b8',
    messagingSenderId: '729744434345',
    projectId: 'weathor',
    storageBucket: 'weathor.firebasestorage.app',
    iosClientId: '729744434345-3ad26bb23f6cefcc4c35b8.apps.googleusercontent.com',
    iosBundleId: 'com.prageshb.weathor',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyAGf8YFJWUOJs4a40aWsizxZc20ECdNA3c',
    appId: '1:729744434345:ios:3ad26bb23f6cefcc4c35b8',
    messagingSenderId: '729744434345',
    projectId: 'weathor',
    storageBucket: 'weathor.firebasestorage.app',
    iosClientId: '729744434345-3ad26bb23f6cefcc4c35b8.apps.googleusercontent.com',
    iosBundleId: 'com.prageshb.weathor',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAGf8YFJWUOJs4a40aWsizxZc20ECdNA3c',
    appId: '1:729744434345:web:3ad26bb23f6cefcc4c35b8',
    messagingSenderId: '729744434345',
    projectId: 'weathor',
    storageBucket: 'weathor.firebasestorage.app',
    authDomain: 'weathor.firebaseapp.com',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyAGf8YFJWUOJs4a40aWsizxZc20ECdNA3c',
    appId: '1:729744434345:web:3ad26bb23f6cefcc4c35b8',
    messagingSenderId: '729744434345',
    projectId: 'weathor',
    storageBucket: 'weathor.firebasestorage.app',
    authDomain: 'weathor.firebaseapp.com',
  );
} 