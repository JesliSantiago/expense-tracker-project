/// Google OAuth client IDs, supplied at build time so they aren't hard-coded:
///
///   flutter run --dart-define=GOOGLE_SERVER_CLIENT_ID=xxxx.apps.googleusercontent.com
///
/// See the "Google Cloud setup" section of the README for how to create them.
class GoogleConfig {
  /// The **Web application** OAuth client ID. Required on Android, where it is
  /// passed to Google Sign-In as `serverClientId`.
  static const String serverClientId = String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');

  /// The **iOS** OAuth client ID. Only needed when running on iOS/macOS.
  static const String clientId = String.fromEnvironment('GOOGLE_CLIENT_ID');

  /// Title given to the spreadsheet when it is first created in the user's Drive.
  /// The app finds it again by a hidden tag, so the user may rename it freely.
  static const String spreadsheetTitle = 'Expense Tracker';
}
