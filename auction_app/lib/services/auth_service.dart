import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/api_config.dart';

class AuthService {
  // LOGIN

  Future<String> login({
    required String username,
    required String password,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.login}');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      final token = data['token'] as String;

      await _saveToken(token);

      return token;
    }

    throw Exception(data['detail'] ?? 'Login failed');
  }

  // REGISTER
  Future<String> register({
    required String username,
    required String email,
    required String password,
    required String fullName,
    required String phone,
    String role = 'bidder',
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.register}');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username,
        'email': email,
        'password': password,
        'full_name': fullName,
        'phone': phone,
        'role': role,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 201) {
      final token = data['token'] as String;
      await _saveToken(token);
      return token;
    }

    throw Exception(data['detail'] ?? 'Registration failed');
  }

  // RETRIEVE CURRENT USER ID
  Future<int?> getCurrentUserId() async {
    final token = await getToken();
    if (token == null || token.isEmpty) {
      return null;
    }

    final parts = token.split('.');

    if (parts.length != 3) {
      return null;
    }

    try {
      final normalized = base64Url.normalize(parts[1]);
      final payload = jsonDecode(utf8.decode(base64Url.decode(normalized)));

      return int.tryParse(payload['sub']?.toString() ?? '');
    } catch (_) {
      return null;
    }
  }

  Future<String?> getCurrentUserRole() async {
    final token = await getToken();

    if (token == null || token.isEmpty) {
      return null;
    }

    final parts = token.split('.');

    if (parts.length != 3) {
      return null;
    }

    try {
      final normalized = base64Url.normalize(parts[1]);
      final payload = jsonDecode(utf8.decode(base64Url.decode(normalized)));

      return payload['role']?.toString();
    } catch (_) {
      return null;
    }
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getString('auth_token');
  }

  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
<<<<<<< HEAD

=======
>>>>>>> 6f773a696099771f4e152a19c95c69bab720bf68
    await prefs.setString('auth_token', token);
  }

  // FETCH CURRENT USER PROFILE
  Future<Map<String, dynamic>> getProfile() async {
    final token = await getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Please log in again.');
    }

    final url = Uri.parse('${ApiConfig.baseUrl}/api/v1/auth/me');

    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(data);
    }

    throw Exception(data['detail'] ?? 'Unable to load profile');
  }

  // UPDATE CURRENT USER PROFILE
  Future<Map<String, dynamic>> updateProfile({
    required String fullName,
    required String username,
    required String email,
    required String phone,
  }) async {
    final token = await getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Please log in again.');
    }

    final url = Uri.parse('${ApiConfig.baseUrl}/api/v1/auth/me');

    final response = await http.put(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'full_name': fullName,
        'username': username,
        'email': email,
        'phone': phone,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(data['user'] ?? data);
    }

    throw Exception(data['detail'] ?? 'Unable to update profile');
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final token = await getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Please log in again.');
    }

    final url = Uri.parse('${ApiConfig.baseUrl}/api/v1/auth/password');

    final response = await http.put(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'current_password': currentPassword,
        'new_password': newPassword,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return;
    }

    throw Exception(data['detail'] ?? 'Unable to change password');
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('auth_token');
  }
}
