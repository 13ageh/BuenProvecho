import 'package:http/http.dart' as http;
import '../models/ingrediente.dart';
import 'api_service.dart';

class IngredientesService {
  static Future<List<Ingrediente>> listar({String? categoria}) async {
    final query = categoria != null ? '?categoria=$categoria' : '';
    final res = await http.get(
      Uri.parse('${ApiService.baseUrl}/ingredientes$query'),
      headers: ApiService.headers,
    );
    final data = ApiService.handleResponse(res) as List<dynamic>;
    return data.map((j) => Ingrediente.fromJson(j)).toList();
  }
}
