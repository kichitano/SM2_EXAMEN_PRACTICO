import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/login_history_model.dart';
import '../utils/environment_config.dart';

class LoginHistoryService {
  final String baseUrl;
  final String Function() getAccessToken;

  LoginHistoryService({
    required this.baseUrl,
    required this.getAccessToken,
  });

  Map<String, String> _getHeaders() {
    final token = getAccessToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
      'Origin': EnvironmentConfig.apiBaseUrl,
      'X-Requested-With': 'XMLHttpRequest', // CSRF protection
    };
  }

  Future<LoginHistoryResponse> getLoginHistory() async {
    final token = getAccessToken();
    if (token.isEmpty) {
      throw Exception('No access token available');
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/auth/login-history'),
        headers: _getHeaders(),
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body) as Map<String, dynamic>;
        return LoginHistoryResponse.fromJson(jsonData);
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized - Please login again');
      } else if (response.statusCode == 403) {
        throw Exception('Access forbidden - Invalid credentials');
      } else {
        throw Exception('Failed to load login history: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching login history: $e');
    }
  }
}
