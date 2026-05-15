import 'package:google_sign_in/google_sign_in.dart';

class GoogleAuthService {
  static final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [
      'email',
      'https://www.googleapis.com/auth/userinfo.profile',
    ],
    // MUST be the WEB Client ID. Using Android Client ID here causes ApiException 10.
    serverClientId: '567934719636-vbrqd1dfknfq5r5aat2kunosto7stk09.apps.googleusercontent.com',
  );

  static Future<GoogleSignInAccount?> signIn() async {
    try {
      // Sign out first to ensure account selection dialog always appears if needed
      if (await _googleSignIn.isSignedIn()) {
        await _googleSignIn.signOut();
      }
      return await _googleSignIn.signIn();
    } catch (error) {
      print('Google Sign-In Error: $error');
      return null;
    }
  }

  static Future<void> signOut() => _googleSignIn.signOut();
  
  static GoogleSignIn get instance => _googleSignIn;
}
