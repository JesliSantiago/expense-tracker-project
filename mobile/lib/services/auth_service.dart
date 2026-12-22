import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:googleapis_auth/googleapis_auth.dart' show AuthClient;
import '../config/google_config.dart';
import 'sheets_store.dart';

/// Thrown when there is no signed-in Google account, or its permission to
/// access Drive has been revoked. The UI should send the user back to login.
class NotSignedInException implements Exception {
  @override
  String toString() => 'Please sign in with Google again.';
}

/// Google Sign-In, plus authorized HTTP clients for the Sheets/Drive APIs.
class AuthService {
  /// `drive.file` only grants access to files this app created, not the rest
  /// of the user's Drive. It is enough for both the Drive and Sheets APIs.
  static const scopes = [drive.DriveApi.driveFileScope];

  static final _gsi = GoogleSignIn.instance;
  static Future<void>? _init;
  static GoogleSignInAccount? _user;

  static Future<void> _ensureInitialized() => _init ??= _gsi.initialize(
        clientId: GoogleConfig.clientId.isEmpty ? null : GoogleConfig.clientId,
        serverClientId: GoogleConfig.serverClientId.isEmpty ? null : GoogleConfig.serverClientId,
      );

  static String? get email => _user?.email;
  static String? get displayName => _user?.displayName;

  /// Silently restores a previous sign-in, if any. Never shows UI.
  static Future<bool> restoreSession() async {
    try {
      await _ensureInitialized();
      final user = await _gsi.attemptLightweightAuthentication();
      if (user == null) return false;
      // Signed in, but Drive access was revoked → treat as signed out.
      if (await user.authorizationClient.authorizationForScopes(scopes) == null) return false;
      _user = user;
      return true;
    } catch (_) {
      _user = null;
      return false;
    }
  }

  /// Interactive sign-in. Must be called from a user action (button press).
  /// Throws a [GoogleSignInException]; `code == canceled` means the user backed out.
  static Future<void> signIn() async {
    await _ensureInitialized();
    if (!_gsi.supportsAuthenticate()) {
      throw UnsupportedError('Google Sign-In is not supported on this platform.');
    }
    final user = await _gsi.authenticate(scopeHint: scopes);
    await user.authorizationClient.authorizeScopes(scopes);
    _user = user;
  }

  static Future<void> signOut() async {
    _user = null;
    SheetsStore.reset();
    await _ensureInitialized();
    await _gsi.signOut();
  }

  /// Runs [action] with an HTTP client authorized for [scopes]. If Google
  /// rejects a stale access token, it is cleared and the action retried once.
  static Future<T> withClient<T>(Future<T> Function(AuthClient client) action) async {
    for (var attempt = 0;; attempt++) {
      final user = _user;
      if (user == null) throw NotSignedInException();
      final authz = await user.authorizationClient.authorizationForScopes(scopes);
      if (authz == null) throw NotSignedInException();

      final client = authz.authClient(scopes: scopes);
      try {
        return await action(client);
      } on drive.DetailedApiRequestError catch (e) {
        if (e.status != 401) rethrow;
        await user.authorizationClient.clearAuthorizationToken(accessToken: authz.accessToken);
        if (attempt >= 1) throw NotSignedInException();
      } finally {
        client.close();
      }
    }
  }
}
