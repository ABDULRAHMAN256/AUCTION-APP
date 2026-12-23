import 'dart:convert';

import '../models/auction_details.dart';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../core/constants/api_config.dart';
import '../models/auction.dart';
import 'auth_service.dart';

class AuctionService {
  final AuthService _authService = AuthService();

  Future<Map<String, String>> _headers() async {
    final token = await _authService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Please log in to view auctions.');
    }

    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // FETCH ALL AUCTIONS
  Future<List<Auction>> getAuctions({
    String? status,
    String? search,
    String? category,
  }) async {
    final headers = await _headers();

    final queryParameters = <String, String>{};

    if (status != null && status != 'all') {
      queryParameters['status'] = status;
    }

    if (search != null && search.trim().isNotEmpty) {
      queryParameters['search'] = search.trim();
    }

    if (category != null && category.isNotEmpty) {
      queryParameters['category'] = category;
    }

    final uri = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.assets}').replace(
      queryParameters: queryParameters.isEmpty ? null : queryParameters,
    );

    final response = await http.get(uri, headers: headers);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      return data.map((item) {
        return Auction.fromJson(item as Map<String, dynamic>);
      }).toList();
    }

    if (response.statusCode == 401) {
      throw Exception('Your session has expired. Please log in again.');
    }

    throw Exception('Unable to retrieve auction listings.');
  }

  // CREATE LISTING
  Future<int> createAsset({
    required String title,
    required String description,
    required String category,
    required double startingPrice,
    required double reservePrice,
    required double minIncrement,
    required DateTime startTime,
    required DateTime endTime,
    required List<String> images,
  }) async {
    final headers = await _headersForCreate();

    final uri = Uri.parse('${ApiConfig.baseUrl}/api/v1/assets/');

    final response = await http.post(
      uri,
      headers: headers,
      body: jsonEncode({
        'category_id': _categoryId(category),
        'title': title,
        'description': description,
        'starting_price': startingPrice,
        'reserve_price': reservePrice,
        'min_increment': minIncrement,
        'start_time': startTime.toUtc().toIso8601String(),
        'end_time': endTime.toUtc().toIso8601String(),
        'images': images,
      }),
    );

    if (response.statusCode == 201) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return data['asset_id'] as int;
    }

    String message = 'Unable to create listing.';

    try {
      final data = jsonDecode(response.body);
      message = data['detail']?.toString() ?? message;
    } catch (_) {}

    throw Exception(message);
  }

  // UPLOAD A PHOTO FOR A LISTING
  Future<void> uploadImage(int assetId, XFile file) async {
    final token = await _authService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Please log in to upload photos.');
    }

    final uri = Uri.parse('${ApiConfig.baseUrl}/api/v1/assets/$assetId/images');
    final bytes = await file.readAsBytes();

    final request = http.MultipartRequest('POST', uri)
      ..headers['Authorization'] = 'Bearer $token'
      ..files.add(
        http.MultipartFile.fromBytes('file', bytes, filename: file.name),
      );

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode != 201) {
      throw Exception(
        'Photo upload failed (${response.statusCode}): ${response.body}',
      );
    }
  }

  Future<Map<String, String>> _headersForCreate() async {
    final token = await _authService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Please log in to create a listing.');
    }

    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  int _categoryId(String category) {
    switch (category) {
      case 'Vehicles':
        return 1;
      case 'Real Estate':
        return 2;
      case 'Equipment':
        return 3;
      default:
        return 3;
    }
  }

  Future<List<Auction>> getMyListings() async {
    final headers = await _headersForCreate();

    final uri = Uri.parse('${ApiConfig.baseUrl}/api/v1/assets/mine');

    final response = await http.get(uri, headers: headers);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      return data.map((item) {
        return Auction.fromJson(item as Map<String, dynamic>);
      }).toList();
    }

    if (response.statusCode == 401) {
      throw Exception('Please log in to view your listings.');
    }

    throw Exception('Unable to retrieve your listings.');
  }

  // UPDATE LISTING
  Future<void> updateAsset({
    required int assetId,
    required String title,
    required String description,
    required DateTime endTime,
  }) async {
    final headers = await _headersForCreate();

    final uri = Uri.parse('${ApiConfig.baseUrl}/api/v1/assets/$assetId');

    final response = await http.put(
      uri,
      headers: headers,
      body: jsonEncode({
        'title': title,
        'description': description,
        'end_time': endTime.toUtc().toIso8601String(),
      }),
    );

    if (response.statusCode == 200) {
      return;
    }

    String message = 'Unable to update listing.';

    try {
      final data = jsonDecode(response.body);
      message = data['detail']?.toString() ?? message;
    } catch (_) {}

    throw Exception(message);
  }

  // DELETE LISTING
  Future<void> deleteAsset(int assetId) async {
    final headers = await _headersForCreate();

    final uri = Uri.parse('${ApiConfig.baseUrl}/api/v1/assets/$assetId');

    final response = await http.delete(uri, headers: headers);

    if (response.statusCode == 200 || response.statusCode == 204) {
      return;
    }

    String message = 'Unable to delete listing.';
    try {
      final data = jsonDecode(response.body);
      message = data['detail']?.toString() ?? message;
    } catch (_) {}

    throw Exception(message);
  }

  Future<AuctionDetails> getAuctionDetails(int assetId) async {
    final token = await _authService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Please log in again.');
    }

    final uri = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.assets}$assetId');

    final response = await http.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      return AuctionDetails.fromJson(Map<String, dynamic>.from(data));
    }

    if (response.statusCode == 401) {
      throw Exception('Your session has expired. Please log in again.');
    }

    if (response.statusCode == 404) {
      throw Exception('Auction not found.');
    }

    throw Exception('Could not load auction details: ${response.statusCode}');
  }
}
