import 'package:google_sign_in/google_sign_in.dart';

class GoogleSignInApi {
  static final _googleSignIn = GoogleSignIn.instance;

  static Future<GoogleSignInAccount?> login() async {
    try {
      await _googleSignIn.initialize();
    } catch (_) {}
    try {
      return await _googleSignIn.authenticate();
    } catch (_) {
      return null;
    }
  }

  static Future logout() => _googleSignIn.disconnect();
}
