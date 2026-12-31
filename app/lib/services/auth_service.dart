import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_service.dart';

class AuthService {
  static Future<Map<String, dynamic>> register({
    required String nombre,
    required String email,
    required String password,
  }) async {
    final res = await http.post(
      Uri.parse('${ApiService.baseUrl}/auth/register'),
      headers: ApiService.headers,
      body: jsonEncode({
        'nombre': nombre,
        'email': email,
        'password': password,
      }),
    );
    return ApiService.handleResponse(res);
  }

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final res = await http.post(
      Uri.parse('${ApiService.baseUrl}/auth/login'),
      headers: ApiService.headers,
      body: jsonEncode({'email': email, 'password': password}),
    );
    final data = ApiService.handleResponse(res);
    await ApiService.saveToken(data['token']); // 👈 guarda el JWT
    return data;
  }

  static Future<void> logout() async {
    await ApiService.clearToken();
  }
}
