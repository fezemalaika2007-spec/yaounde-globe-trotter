import 'package:flutter/foundation.dart';
import 'api_service.dart';
import 'notification_provider.dart';

/// Application-level authentication state.
///
/// Exposes the user's login status so the UI can react accordingly
/// (e.g. show login vs. home screen).
///
/// This is a singleton — use [AuthProvider.instance] everywhere.
class AuthProvider extends ChangeNotifier {
  // Singleton
  static final AuthProvider _instance = AuthProvider._();
  factory AuthProvider() => _instance;
  AuthProvider._();

  final ApiService _api = ApiService();

  bool _isLoggedIn = false;
  bool get isLoggedIn => _isLoggedIn;

  String? _username;
  String? get username => _username;

  /// Update display name locally and notify listeners.
  void updateUsername(String? newName) {
    _username = (newName != null && newName.trim().isNotEmpty) ? newName.trim() : null;
    notifyListeners();
  }

  /// Check whether a valid, non-expired stored token exists.
  Future<void> checkAuthStatus() async {
    final username = await _api.getTokenUsername();
    _username = username;
    _isLoggedIn = username != null;
    notifyListeners();
  }

  /// Attempt logging in.  Throws [ApiException] on failure.
  Future<void> login(String username, String password) async {
    await _api.login(username: username, password: password);
    _username = username;
    _isLoggedIn = true;
    notifyListeners();
  }

  /// Register a new user account.
  ///
  /// After successful registration the user is redirected to the login
  /// screen so they can log in with their new credentials.
  Future<Map<String, dynamic>> register(
    String username,
    String email,
    String password,
    List<String> preferences,
  ) async {
    return await _api.register(
      username: username,
      email: email,
      password: password,
      preferences: preferences,
    );
    // Do NOT auto-login — user should log in manually.
  }

  /// Register and return the email verification code shown to the user.
  /// In production (SMTP configured) the code is emailed and this returns ''.
  Future<String> registerAndGetCode(
    String username,
    String email,
    String password,
    List<String> preferences,
  ) async {
    return await _api.registerAndGetCode(
      username: username,
      email: email,
      password: password,
      preferences: preferences,
    );
  }

  /// Verify the user's email with the code returned at registration.
  Future<void> verifyEmail(String username, String code) async {
    await _api.verifyEmail(username: username, code: code);
  }

  /// Log in with a Google ID token or Access token.
  Future<void> googleLogin({String? idToken, String? accessToken}) async {
    await _api.googleLogin(idToken: idToken, accessToken: accessToken);
    _username = await _api.getTokenUsername();
    _isLoggedIn = true;
    notifyListeners();
  }

  /// Log out: clear the stored token.
  Future<void> logout() async {
    NotificationProvider().stopPolling();
    await _api.deleteToken();
    _username = null;
    _isLoggedIn = false;
    notifyListeners();
  }
}
