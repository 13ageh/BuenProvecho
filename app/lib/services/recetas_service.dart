import 'package:http/http.dart' as http;
import '../models/receta.dart';
import 'api_service.dart';

class RecetasService {
  static Future<List<Receta>> listar() async {
    final res = await http.get(
      Uri.parse('${ApiService.baseUrl}/recetas'),
      headers: ApiService.headers,
    );
    final data = ApiService.handleResponse(res) as List<dynamic>;
    return data.map((j) => Receta.fromJson(j)).toList();
  }

  static Future<Receta> obtener(int id) async {
    final res = await http.get(
      Uri.parse('${ApiService.baseUrl}/recetas/$id'),
      headers: ApiService.headers,
    );
    final data = ApiService.handleResponse(res);
    return Receta.fromJson(data);
  }
}
