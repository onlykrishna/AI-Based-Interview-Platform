import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'firebase_options.dart';

class FirebaseService {
  static FirebaseAuth? _auth;
  static FirebaseFirestore? _firestore;
  static FirebaseStorage? _storage;

  // Initialization
  static Future<void> initialize() async {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      // Initialize App Check
      await FirebaseAppCheck.instance.activate(
        androidProvider: AndroidProvider.debug,
        appleProvider: AppleProvider.debug,
      );
      
      // Print debug token for easy copy-paste to Firebase Console
      try {
        final token = await FirebaseAppCheck.instance.getToken();
        print('--- FIREBASE APP CHECK DEBUG TOKEN ---');
        print(token);
        print('---------------------------------------');
      } catch (e) {
        print('Failed to get App Check token: $e');
      }

      // Enable offline persistence for Firestore
      FirebaseFirestore.instance.settings = const Settings(
        persistenceEnabled: true,
        cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
      );

      print('✓ Firebase initialized successfully');
    } catch (e) {
      print('✗ Firebase initialization error: $e');
      rethrow;
    }
  }

  // Singletons with lazy initialization
  static FirebaseAuth get auth {
    _auth ??= FirebaseAuth.instance;
    return _auth!;
  }

  static FirebaseFirestore get firestore {
    _firestore ??= FirebaseFirestore.instance;
    return _firestore!;
  }

  static FirebaseStorage get storage {
    _storage ??= FirebaseStorage.instance;
    return _storage!;
  }

  // Current user stream
  static Stream<User?> get authStateChanges => auth.authStateChanges();

  // Current user getter
  static User? get currentUser => auth.currentUser;

  // User ID getter
  static String? get currentUserId => auth.currentUser?.uid;

  // Is user authenticated
  static bool get isAuthenticated => auth.currentUser != null;
}
