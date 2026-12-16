import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_service.dart';

class ReportesService {
  static Future<Map<String, dynamic>> crear({
    required int ingredienteId,
    required double precio,
    required String lugar,
  }) async {
    final res = await http.post(
      Uri.parse('${ApiService.baseUrl}/reportes-precio'),
      headers: await ApiService.authHeaders,
      body: jsonEncode({
        'ingrediente_id': ingredienteId,
        'precio': precio,
        'lugar': lugar,
      }),
    );
    return ApiService.handleResponse(res);
  }
}
