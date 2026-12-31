import '../models/receta.dart';
import 'api_service.dart';

class RecetasService {
  static Future<List<Receta>> listar() async {
    final data = await ApiService.enviar('GET', '/recetas') as List<dynamic>;
    return data.map((j) => Receta.fromJson(j)).toList();
  }

  static Future<Receta> obtener(int id) async {
    return Receta.fromJson(await ApiService.enviar('GET', '/recetas/$id'));
  }
}
