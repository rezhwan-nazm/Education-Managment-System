import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart';

class AuthService {
  static const String _currentUserKey = 'auth_current_user';

  final ApiService _apiService = ApiService();
  SharedPreferences? _prefs;

  Future<SharedPreferences> get prefs async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  // Initialize - check if logged in
  Future<void> initializeDefaultUsers() async {
    // No longer needed to init mock users, but keeping method for compatibility
  }

  // Login - check credentials via API
  Future<Map<String, dynamic>?> login(String username, String password) async {
    final response = await _apiService.login(username, password);

    if (response != null && response['success'] == true) {
      final user = response['user'];
      // Save current user session
      final p = await prefs;
      await p.setString(_currentUserKey, username);
      return user;
    }
    return null;
  }

  // Logout
  Future<void> logout() async {
    final p = await prefs;
    await p.remove(_currentUserKey);
  }

  // Check if logged in
  Future<bool> isLoggedIn() async {
    final p = await prefs;
    return p.getString(_currentUserKey) != null;
  }

  // Get current user
  Future<String?> getCurrentUser() async {
    final p = await prefs;
    return p.getString(_currentUserKey);
  }
}
