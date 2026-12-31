import '../models/perfil.dart';
import 'api_service.dart';

class PerfilService {
  static Future<Perfil> obtener() async => Perfil.fromJson(
    await ApiService.enviar('GET', '/perfil', conSesion: true),
  );

  /// Solo cambia los campos incluidos en [cambios].
  static Future<Perfil> actualizar(Map<String, dynamic> cambios) async =>
      Perfil.fromJson(
        await ApiService.enviar(
          'PATCH',
          '/perfil',
          conSesion: true,
          cuerpo: cambios,
        ),
      );

  static Future<List<Opcion>> catalogoAlergias() async =>
      Opcion.lista(await ApiService.enviar('GET', '/alergias'));

  static Future<List<Opcion>> catalogoPreferencias() async =>
      Opcion.lista(await ApiService.enviar('GET', '/preferencias'));

  static Future<void> guardarAlergias(Set<int> ids) => ApiService.enviar(
    'PUT',
    '/perfil/alergias',
    conSesion: true,
    cuerpo: {'ids': ids.toList()},
  );

  static Future<void> guardarPreferencias(Set<int> ids) => ApiService.enviar(
    'PUT',
    '/perfil/preferencias',
    conSesion: true,
    cuerpo: {'ids': ids.toList()},
  );
}
