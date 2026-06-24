import 'package:google_sign_in/google_sign_in.dart';

/// Google Sign-In işlemlerini saran yardımcı sınıf.
/// google_sign_in ^6.x API'si kullanılır.
class GoogleSignInApi {
  static final _googleSignIn = GoogleSignIn();

  static Future<GoogleSignInAccount?> login() => _googleSignIn.signIn();

  static Future<void> logout() => _googleSignIn.disconnect();
}
