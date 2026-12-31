import 'api_service.dart';

class ReportesService {
  static Future<Map<String, dynamic>> crear({
    required int ingredienteId,
    required double precio,
    required String lugar,
  }) async {
    return await ApiService.enviar(
      'POST',
      '/reportes-precio',
      conSesion: true,
      cuerpo: {
        'ingrediente_id': ingredienteId,
        'precio': precio,
        'lugar': lugar,
      },
    );
  }
}
