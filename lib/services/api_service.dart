import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/parcel.dart';

class ApiService {
  static const String baseUrl = 'http://192.168.43.167:3000/api';

  static Future<Map<String, dynamic>> register(
    String nom,
    String email,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'nom': nom, 'email': email, 'mot_de_passe': password}),
    );
    final result = jsonDecode(response.body);

    if (response.statusCode == 201) {
      return result;
    } else if (response.statusCode == 400 && result['error'] != null) {
      // Améliorer le message d'erreur pour email existant
      final errorMessage = result['error'].toLowerCase();
      if (errorMessage.contains('email') ||
          errorMessage.contains('déjà') ||
          errorMessage.contains('existe') ||
          errorMessage.contains('unique')) {
        return {
          'error':
              'Cette adresse email est déjà utilisée. Veuillez en choisir une autre ou vous connecter.',
          'emailExists': true,
        };
      }
      return {'error': result['error']};
    } else {
      return {'error': result['error'] ?? 'Erreur lors de l\'inscription'};
    }
  }

  static Future<Map<String, dynamic>> checkEmailExists(String email) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/check-email'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email}),
      );
      final result = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'exists': result['exists'] ?? false};
      } else {
        return {'error': result['error'] ?? 'Erreur lors de la vérification'};
      }
    } catch (e) {
      return {'error': 'Erreur réseau: $e'};
    }
  }

  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'mot_de_passe': password}),
    );
    final result = jsonDecode(response.body);

    // Vérifier si l'email n'est pas vérifié (même avec status 200)
    if (result['emailNotVerified'] == true) {
      return {
        'error': result['error'] ?? 'Email non vérifié',
        'emailNotVerified': true,
      };
    }

    if (response.statusCode == 200) {
      return result;
    } else {
      return {'error': result['error'] ?? 'Email ou mot de passe incorrect'};
    }
  }

  static Future<Map<String, dynamic>> getParcelles(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/parcels'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> createParcel(
    String token,
    Parcel parcel,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/parcels'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'name': parcel.name,
        'area': parcel.area,
        'cropType': parcel.cropType,
        'location': parcel.location,
        'soilType': parcel.soilType,
        'plantingDate': parcel.plantingDate?.toIso8601String(),
        'expectedHarvestDate': parcel.expectedHarvestDate?.toIso8601String(),
        'notes': parcel.notes,
        'status': parcel.status,
        'latitude': parcel.latitude,
        'longitude': parcel.longitude,
      }),
    );
    final result = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return result;
    } else {
      throw Exception(
        result['error'] ?? 'Erreur lors de la création de la parcelle',
      );
    }
  }

  static Future<Map<String, dynamic>> updateParcel(
    String token,
    int parcelId,
    Parcel parcel,
  ) async {
    final response = await http.put(
      Uri.parse('$baseUrl/parcels/$parcelId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'name': parcel.name,
        'area': parcel.area,
        'cropType': parcel.cropType,
        'location': parcel.location,
        'soilType': parcel.soilType,
        'plantingDate': parcel.plantingDate?.toIso8601String(),
        'expectedHarvestDate': parcel.expectedHarvestDate?.toIso8601String(),
        'notes': parcel.notes,
        'status': parcel.status,
        'latitude': parcel.latitude,
        'longitude': parcel.longitude,
      }),
    );
    final result = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return result;
    } else {
      throw Exception(
        result['error'] ?? 'Erreur lors de la modification de la parcelle',
      );
    }
  }

  static Future<Map<String, dynamic>> deleteParcel(
    String token,
    int parcelId,
  ) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/parcels/$parcelId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    Map<String, dynamic> result = {};
    if (response.body.isNotEmpty) {
      try {
        result = jsonDecode(response.body) as Map<String, dynamic>;
      } catch (_) {}
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return result;
    } else {
      throw Exception(
        result['error'] ?? 'Erreur lors de la suppression de la parcelle',
      );
    }
  }

  static Future<Map<String, dynamic>> forgotPassword(String email) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/forgot-password'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email}),
    );
    final result = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return result;
    } else {
      return {'error': result['error'] ?? 'Erreur lors de l\'envoi du code'};
    }
  }

  static Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/reset-password'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'code': code,
        'mot_de_passe': newPassword,
      }),
    );
    final result = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return result;
    } else {
      return {'error': result['error'] ?? 'Erreur lors de la réinitialisation'};
    }
  }

  static Future<Map<String, dynamic>> sendVerificationCode(String email) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/send-verification-code'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email}),
    );
    final result = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return result;
    } else {
      return {'error': result['error'] ?? 'Erreur lors de l\'envoi du code'};
    }
  }

  static Future<Map<String, dynamic>> completeRegistration({
    required String email,
    required String code,
    required String nom,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/complete-registration'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'code': code,
        'nom': nom,
        'mot_de_passe': password,
      }),
    );
    final result = jsonDecode(response.body);

    if (response.statusCode == 201) {
      return result;
    } else {
      return {'error': result['error'] ?? 'Erreur lors de l\'inscription'};
    }
  }

  static Future<Map<String, dynamic>> getAllUsers(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/admin/users'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    final result = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return result;
    } else {
      return {
        'error':
            result['error'] ??
            'Erreur lors de la récupération des utilisateurs',
      };
    }
  }

  static Future<Map<String, dynamic>> getProfile(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/user/profile'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> updateProfile({
    required String token,
    String? nom,
    String? phone,
    String? region,
    List<String>? cultures,
    bool? notificationsEnabled,
    String? profileImage,
  }) async {
    final body = <String, dynamic>{};
    if (nom != null) body['nom'] = nom;
    if (phone != null) body['phone'] = phone;
    if (region != null) body['region'] = region;
    if (cultures != null) body['cultures'] = cultures;
    if (notificationsEnabled != null) {
      body['notificationsEnabled'] = notificationsEnabled;
    }
    if (profileImage != null) body['profileImage'] = profileImage;

    final response = await http.put(
      Uri.parse('$baseUrl/user/profile'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );
    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}
