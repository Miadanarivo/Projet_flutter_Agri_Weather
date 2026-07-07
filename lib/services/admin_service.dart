import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/admin.dart';

class AdminService {
  static const String baseUrl = 'http://localhost:3000/api';

  // Authentification Admin
  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/admin/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'mot_de_passe': password}),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> registerAdmin(
    String nom,
    String email,
    String password,
    String role,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/admin/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nom': nom,
        'email': email,
        'mot_de_passe': password,
        'role': role,
      }),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getProfile(int adminId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/admin/profile/$adminId'),
    );
    return jsonDecode(response.body);
  }

  // Gestion des conseils agricoles
  static Future<List<dynamic>> getAdvices() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/admin/advices'));

      // Verifier si la reponse est du JSON
      if (response.body.isEmpty ||
          !response.body.trim().startsWith('{') &&
              !response.body.trim().startsWith('[')) {
        // Retourner une liste vide si ce n'est pas du JSON
        return [];
      }

      return jsonDecode(response.body);
    } catch (e) {
      // Retourner une liste vide en cas d'erreur
      return [];
    }
  }

  static Future<Map<String, dynamic>> createAdvice(
    String title,
    String message,
    String type,
    int adminId,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/admin/advices'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'title': title,
        'message': message,
        'type': type,
        'adminId': adminId,
      }),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> updateAdvice(
    int adviceId,
    String title,
    String message,
    String type,
  ) async {
    final response = await http.put(
      Uri.parse('$baseUrl/admin/advices/$adviceId'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'title': title, 'message': message, 'type': type}),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> deleteAdvice(int adviceId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/admin/advices/$adviceId'),
    );
    return jsonDecode(response.body);
  }

  // Statistiques
  static Future<AdminStats> getStats([String? token]) async {
    try {
      final headers = <String, String>{};
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
      final response = await http.get(
        Uri.parse('$baseUrl/admin/stats'),
        headers: headers,
      );

      // Verifier si la reponse est du JSON
      if (response.body.isEmpty || !response.body.trim().startsWith('{')) {
        throw Exception('Reponse non valide');
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return AdminStats.fromJson(data);
    } catch (e) {
      // Retourner des stats vides en cas d'erreur
      return AdminStats(
        totalUsers: 0,
        totalAdmins: 0,
        pendingRequests: 0,
        totalParcels: 0,
        totalAlerts: 0,
        activeAlerts: 0,
        totalAdvices: 0,
        notificationsSent: 0,
        usersByMonth: {},
        alertsByType: {},
        parcelsByCrop: {},
        generatedAt: DateTime.now(),
      );
    }
  }

  static Future<Map<String, dynamic>> getUsersStats() async {
    final response = await http.get(Uri.parse('$baseUrl/admin/stats/users'));
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getParcelsStats() async {
    final response = await http.get(Uri.parse('$baseUrl/admin/stats/parcels'));
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getAlertsStats() async {
    final response = await http.get(Uri.parse('$baseUrl/admin/stats/alerts'));
    return jsonDecode(response.body);
  }

  // Notifications globales
  static Future<GlobalNotification> createGlobalNotification(
    String title,
    String message,
    String type,
    int adminId, {
    int? targetUserId,
    DateTime? scheduledAt,
  }) async {
    final body = {
      'title': title,
      'message': message,
      'type': type,
      'adminId': adminId,
    };
    if (targetUserId != null) {
      body['targetUserId'] = targetUserId;
    }
    if (scheduledAt != null) {
      body['scheduledAt'] = scheduledAt.toIso8601String();
    }
    final response = await http.post(
      Uri.parse('$baseUrl/admin/notifications'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return GlobalNotification.fromJson(data);
  }

  static Future<List<GlobalNotification>> getNotificationsHistory() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/admin/notifications/history'),
      );

      // Verifier si la reponse est du JSON
      if (response.body.isEmpty || !response.body.trim().startsWith('[')) {
        return [];
      }

      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => GlobalNotification.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  static Future<Map<String, dynamic>> sendNotificationNow(
    int notificationId,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/admin/notifications/$notificationId/send'),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> cancelNotification(
    int notificationId,
  ) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/admin/notifications/$notificationId'),
    );
    return jsonDecode(response.body);
  }

  // Gestion des admins
  static Future<List<dynamic>> getAllUsers([String? token]) async {
    try {
      final headers = <String, String>{};
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
      final response = await http.get(
        Uri.parse('$baseUrl/admin/users'),
        headers: headers,
      );

      if (response.body.isEmpty || !response.body.trim().startsWith('{')) {
        return [];
      }

      final data = jsonDecode(response.body);
      return data['users'] ?? [];
    } catch (e) {
      return [];
    }
  }

  static Future<List<Admin>> getAllAdmins() async {
    final response = await http.get(Uri.parse('$baseUrl/admin/admins'));
    final List<dynamic> data = jsonDecode(response.body);
    return data.map((json) => Admin.fromJson(json)).toList();
  }

  static Future<Admin> createAdmin(
    String nom,
    String email,
    String password,
    String role,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/admin/admins'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nom': nom,
        'email': email,
        'mot_de_passe': password,
        'role': role,
      }),
    );
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return Admin.fromJson(data);
  }

  static Future<Admin> updateAdmin(
    int adminId,
    String nom,
    String email,
    String role,
    bool isActive,
  ) async {
    final response = await http.put(
      Uri.parse('$baseUrl/admin/admins/$adminId'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nom': nom,
        'email': email,
        'role': role,
        'isActive': isActive,
      }),
    );
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return Admin.fromJson(data);
  }

  static Future<Map<String, dynamic>> deleteAdmin(int adminId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/admin/admins/$adminId'),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> changeAdminPassword(
    int adminId,
    String newPassword,
  ) async {
    final response = await http.put(
      Uri.parse('$baseUrl/admin/admins/$adminId/password'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'mot_de_passe': newPassword}),
    );
    return jsonDecode(response.body);
  }
}
