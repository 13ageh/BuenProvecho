const avatares = ['avatar1', 'avatar2', 'avatar3', 'avatar4'];

String rutaAvatar(String? id) =>
    'assets/images/${avatares.contains(id) ? id : avatares.first}.png';

/// Una alergia o una preferencia del catálogo.
class Opcion {
  final int id;
  final String nombre;

  const Opcion({required this.id, required this.nombre});

  factory Opcion.fromJson(Map<String, dynamic> json) =>
      Opcion(id: json['id'], nombre: json['nombre']);

  static List<Opcion> lista(dynamic json) =>
      (json as List<dynamic>).map((o) => Opcion.fromJson(o)).toList();
}

class Perfil {
  final String nombre;
  final String email;
  final String? avatar;
  final double? presupuesto;
  final String? periodo;
  final List<Opcion> alergias;
  final List<Opcion> preferencias;

  const Perfil({
    required this.nombre,
    required this.email,
    this.avatar,
    this.presupuesto,
    this.periodo,
    this.alergias = const [],
    this.preferencias = const [],
  });

  factory Perfil.fromJson(Map<String, dynamic> json) => Perfil(
    nombre: json['nombre'],
    email: json['email'],
    avatar: json['avatar'],
    presupuesto: (json['presupuesto'] as num?)?.toDouble(),
    periodo: json['periodo_presupuesto'],
    alergias: Opcion.lista(json['alergias']),
    preferencias: Opcion.lista(json['preferencias']),
  );
}
