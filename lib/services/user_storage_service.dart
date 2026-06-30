import 'package:shared_preferences/shared_preferences.dart';

class UserStorageService {
  static const String _isLoggedKey = 'is_user_logged';
  static const String _userIdKey = 'userId';
  static const String _userNameKey = 'userName';
  static const String _userEmailKey = 'userEmail';
  static const String _tokenKey = 'token';
  static const String _profileCompletedKey = 'profileCompleted';

  // Sauvegarder la session utilisateur
  static Future<void> saveUserSession({
    required int userId,
    required String userName,
    required String userEmail,
    required String token,
    bool profileCompleted = false,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isLoggedKey, true);
    await prefs.setInt(_userIdKey, userId);
    await prefs.setString(_userNameKey, userName);
    await prefs.setString(_userEmailKey, userEmail);
    await prefs.setString(_tokenKey, token);
    await prefs.setBool(_profileCompletedKey, profileCompleted);
  }

  // Vérifier si l'utilisateur est connecté
  static Future<bool> isUserLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isLoggedKey) ?? false;
  }

  // Récupérer les données de l'utilisateur
  static Future<Map<String, dynamic>?> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final isLogged = prefs.getBool(_isLoggedKey) ?? false;

    if (!isLogged) return null;

    return {
      'userId': prefs.getInt(_userIdKey),
      'userName': prefs.getString(_userNameKey),
      'userEmail': prefs.getString(_userEmailKey),
      'token': prefs.getString(_tokenKey),
      'profileCompleted': prefs.getBool(_profileCompletedKey) ?? false,
    };
  }

  // Déconnexion utilisateur
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_isLoggedKey);
    await prefs.remove(_userIdKey);
    await prefs.remove(_userNameKey);
    await prefs.remove(_userEmailKey);
    await prefs.remove(_tokenKey);
    await prefs.remove(_profileCompletedKey);
  }
}
