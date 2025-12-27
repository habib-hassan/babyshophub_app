import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  final String baseUrl = "http://192.168.100.46:8000/api"; // your backend IP

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("token");
  }

  // GET request with token
  Future<Map<String, dynamic>> get(String endpoint, [Map<String, String>? params]) async {
    final uri = Uri.parse(baseUrl + endpoint).replace(queryParameters: params);
    final token = await _getToken();

    final headers = {
      "Accept": "application/json",
      if (token != null) "Authorization": "Bearer $token",
    };

    final response = await http.get(uri, headers: headers);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      try {
        final body = jsonDecode(response.body);
        throw Exception(body['message'] ?? response.body);
      } catch (e) {
        throw Exception('Request failed: ${response.statusCode}');
      }
    }
  }

  // POST request with token
  Future<Map<String, dynamic>> post(String endpoint, Map<String, dynamic> body) async {
    final url = Uri.parse(baseUrl + endpoint);
    final token = await _getToken();

    final headers = {
      "Accept": "application/json",
      if (token != null) "Authorization": "Bearer $token",
    };

    final response = await http.post(url, headers: headers, body: body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      try {
        final bodyJson = jsonDecode(response.body);
        throw Exception(bodyJson['message'] ?? response.body);
      } catch (e) {
        throw Exception('Request failed: ${response.statusCode}');
      }
    }
  }
}
