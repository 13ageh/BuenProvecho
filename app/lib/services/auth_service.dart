import 'api_service.dart';

class AuthService {
  static Future<void> register({
    required String nombre,
    required String email,
    required String password,
  }) async {
    await ApiService.enviar(
      'POST',
      '/auth/register',
      cuerpo: {'nombre': nombre, 'email': email, 'password': password},
    );
  }

  static Future<void> login({
    required String email,
    required String password,
  }) async {
    final datos = await ApiService.enviar(
      'POST',
      '/auth/login',
      cuerpo: {'email': email, 'password': password},
    );
    await ApiService.saveToken(datos['token'] as String);
  }

  static Future<void> logout() => ApiService.clearToken();
}
