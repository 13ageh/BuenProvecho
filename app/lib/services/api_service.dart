import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Error con un mensaje que se puede mostrar al usuario.
class ApiException implements Exception {
  final String mensaje;
  final int? codigo;

  const ApiException(this.mensaje, {this.codigo});

  bool get sesionVencida => codigo == 401 || codigo == 403;

  @override
  String toString() => mensaje;
}

class ApiService {
  static const _urlConfigurada = String.fromEnvironment('API_URL');
  static const _espera = Duration(seconds: 20);

  /// Para usar otra API: flutter run --dart-define=API_URL=https://.../api
  static String get baseUrl {
    if (_urlConfigurada.isNotEmpty) return _urlConfigurada;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8001/api'; // Emulador Android
    }
    return 'http://127.0.0.1:8001/api';
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }

  /// Envía la petición y devuelve el JSON, o lanza [ApiException].
  static Future<dynamic> enviar(
    String metodo,
    String ruta, {
    Object? cuerpo,
    bool conSesion = false,
  }) async {
    final peticion = http.Request(metodo, Uri.parse('$baseUrl$ruta'));
    peticion.headers['Accept'] = 'application/json';
    if (conSesion) {
      final token = await getToken();
      if (token == null) {
        throw const ApiException('Inicia sesión para continuar.', codigo: 401);
      }
      peticion.headers['Authorization'] = 'Bearer $token';
    }
    if (cuerpo != null) {
      peticion.headers['Content-Type'] = 'application/json';
      peticion.body = jsonEncode(cuerpo);
    }

    final http.Response respuesta;
    try {
      respuesta = await http.Response.fromStream(
        await peticion.send(),
      ).timeout(_espera);
    } catch (_) {
      throw const ApiException(
        'No se pudo conectar con el servidor. Revisa tu conexión.',
      );
    }
    return handleResponse(respuesta);
  }

  static dynamic handleResponse(http.Response respuesta) {
    dynamic cuerpo;
    try {
      cuerpo = jsonDecode(utf8.decode(respuesta.bodyBytes));
    } on FormatException {
      cuerpo = null;
    }
    final codigo = respuesta.statusCode;
    if (codigo >= 200 && codigo < 300 && cuerpo != null) return cuerpo;

    // FastAPI manda un texto en los errores propios y una lista en los 422.
    final detalle = cuerpo is Map ? cuerpo['detail'] : null;
    throw ApiException(
      detalle is String
          ? detalle
          : codigo == 422
          ? 'Revisa los datos: alguno no es válido.'
          : 'El servidor no pudo completar la acción.',
      codigo: codigo,
    );
  }
}
