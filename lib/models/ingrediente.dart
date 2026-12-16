class Ingrediente {
  final int id;
  final String nombre;
  final String? categoria;
  final double? caloriasPor100g;
  final double? precioActualEstimado;
  final bool esTemporada;

  Ingrediente({
    required this.id,
    required this.nombre,
    this.categoria,
    this.caloriasPor100g,
    this.precioActualEstimado,
    this.esTemporada = false,
  });

  factory Ingrediente.fromJson(Map<String, dynamic> json) {
    return Ingrediente(
      id: json['id'],
      nombre: json['nombre'],
      categoria: json['categoria'],
      caloriasPor100g: (json['calorias_por_100g'] as num?)?.toDouble(),
      precioActualEstimado: (json['precio_actual_estimado'] as num?)
          ?.toDouble(),
      esTemporada: json['es_temporada'] ?? false,
    );
  }
}
