import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/constants/api_config.dart';
import 'auth_service.dart';

class AdminService {
  final AuthService _authService = AuthService();

  Future<Map<String, String>> _headers() async {
    final token = await _authService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Please log in again.');
    }

    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // LIST ALL KYC SUBMISSIONS (admin only)
  Future<List<Map<String, dynamic>>> getKycSubmissions() async {
    final headers = await _headers();

    final uri = Uri.parse('${ApiConfig.baseUrl}/api/v1/kyc/');

    final response = await http.get(uri, headers: headers);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      return data.map((item) => Map<String, dynamic>.from(item)).toList();
    }

    if (response.statusCode == 401 || response.statusCode == 403) {
      throw Exception('Admin access required.');
    }

    throw Exception('Unable to load KYC submissions: ${response.statusCode}');
  }

  // APPROVE OR REJECT A KYC SUBMISSION
  Future<void> reviewKyc({required int kycId, required String status}) async {
    final headers = await _headers();

    final uri = Uri.parse('${ApiConfig.baseUrl}/api/v1/kyc/$kycId/review');

    final response = await http.patch(
      uri,
      headers: headers,
      body: jsonEncode({'status': status}),
    );

    if (response.statusCode == 200) {
      return;
    }

    String message = 'Unable to review KYC.';
    try {
      final data = jsonDecode(response.body);
      message = data['detail']?.toString() ?? message;
    } catch (_) {}

    throw Exception(message);
  }

  // DELETE ANY ASSET (admin moderation)
  Future<void> deleteAsset(int assetId) async {
    final headers = await _headers();

    final uri = Uri.parse('${ApiConfig.baseUrl}/api/v1/assets/$assetId');

    final response = await http.delete(uri, headers: headers);

    if (response.statusCode == 200 || response.statusCode == 204) {
      return;
    }

    String message = 'Unable to delete asset.';
    try {
      final data = jsonDecode(response.body);
      message = data['detail']?.toString() ?? message;
    } catch (_) {}

    throw Exception(message);
  }
}
