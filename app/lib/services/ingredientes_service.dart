import '../models/ingrediente.dart';
import 'api_service.dart';

class IngredientesService {
  static Future<List<Ingrediente>> listar({String? categoria}) async {
    final query = categoria != null
        ? '?categoria=${Uri.encodeQueryComponent(categoria)}'
        : '';
    final data =
        await ApiService.enviar('GET', '/ingredientes$query') as List<dynamic>;
    return data.map((j) => Ingrediente.fromJson(j)).toList();
  }
}
