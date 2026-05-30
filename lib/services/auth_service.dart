import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  static bool get isFirebaseReady => Firebase.apps.isNotEmpty;

  static User? get currentUser => isFirebaseReady ? FirebaseAuth.instance.currentUser : null;
  static bool get isLoggedIn => currentUser != null;

  static Future<User?> signInWithGoogle() async {
    if (!isFirebaseReady) return null;
    try {
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return null;

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final result = await FirebaseAuth.instance.signInWithCredential(credential);
      return result.user;
    } catch (_) {
      return null;
    }
  }

  static Future<void> signOut() async {
    if (!isFirebaseReady) return;
    await GoogleSignIn().signOut();
    await FirebaseAuth.instance.signOut();
  }
}
