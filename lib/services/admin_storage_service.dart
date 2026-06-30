import 'package:shared_preferences/shared_preferences.dart';

class AdminStorageService {
  static const String _isAdminLoggedKey = 'is_admin_logged';
  static const String _adminEmailKey = 'admin_email';
  static const String _adminNameKey = 'admin_name';
  static const String _adminRoleKey = 'admin_role';

  // Sauvegarder la session admin
  static Future<void> saveAdminSession({
    required String email,
    required String name,
    required String role,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isAdminLoggedKey, true);
    await prefs.setString(_adminEmailKey, email);
    await prefs.setString(_adminNameKey, name);
    await prefs.setString(_adminRoleKey, role);
  }

  // Vérifier si l'admin est connecté
  static Future<bool> isAdminLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isAdminLoggedKey) ?? false;
  }

  // Récupérer les données de l'admin
  static Future<Map<String, String>?> getAdminData() async {
    final prefs = await SharedPreferences.getInstance();
    final isLogged = prefs.getBool(_isAdminLoggedKey) ?? false;

    if (!isLogged) return null;

    return {
      'email': prefs.getString(_adminEmailKey) ?? '',
      'nom': prefs.getString(_adminNameKey) ?? '',
      'role': prefs.getString(_adminRoleKey) ?? '',
    };
  }

  // Déconnexion admin
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_isAdminLoggedKey);
    await prefs.remove(_adminEmailKey);
    await prefs.remove(_adminNameKey);
    await prefs.remove(_adminRoleKey);
  }
}
