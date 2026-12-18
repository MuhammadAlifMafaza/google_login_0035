import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
    final FirebaseAuth _auth = FirebaseAuth.instance;

  // Panggil sekali saat app startup (di main.dart atau initState)
  Future<void> init() async {
    await GoogleSignIn.instance.initialize();
  }

  Future<User?> signInWithGoogle() async {
    // Fix 1: Pakai singleton, bukan constructor GoogleSignIn()
    final googleSignIn = GoogleSignIn.instance;

    // Fix 2: signIn() diganti dengan authenticate()
    final GoogleSignInAccount googleUser = await googleSignIn.authenticate();

    // Fix 3: idToken masih dari .authentication
    final idToken = googleUser.authentication.idToken;

    // Fix 4: accessToken sekarang butuh authorizeScopes() terpisah
    final clientAuth = await googleUser.authorizationClient
            .authorizeScopes(['email', 'profile']);

    final credential = GoogleAuthProvider.credential(
      idToken: idToken,
      accessToken: clientAuth.accessToken,
    );

    final userCredential = await _auth.signInWithCredential(credential);
    return userCredential.user;
  }

  Future<void> signOut() async {
    await GoogleSignIn.instance.signOut();
    await _auth.signOut();
  }
}
