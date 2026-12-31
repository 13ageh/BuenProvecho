class IngredienteEnReceta {
  final int ingredienteId;
  final String nombre;
  final double cantidadGramos;
  final double? costoEstimado;

  IngredienteEnReceta({
    required this.ingredienteId,
    required this.nombre,
    required this.cantidadGramos,
    this.costoEstimado,
  });

  factory IngredienteEnReceta.fromJson(Map<String, dynamic> json) {
    return IngredienteEnReceta(
      ingredienteId: json['ingrediente_id'],
      nombre: json['nombre'],
      cantidadGramos: (json['cantidad_gramos'] as num).toDouble(),
      costoEstimado: (json['costo_estimado'] as num?)?.toDouble(),
    );
  }
}

class Receta {
  final int id;
  final String nombre;
  final int? tiempoPreparacionMin;
  final int? porciones;
  final double costoTotalEstimado;
  final double costoPorPorcion;

  /// `false` si a algún ingrediente le falta precio, cantidad o peso.
  final bool costoCompleto;
  final String? instrucciones;

  String get costoTexto => costoCompleto
      ? '\$${costoPorPorcion.toStringAsFixed(2)} por porción'
      : 'Costo incompleto';
  final List<IngredienteEnReceta> ingredientes;

  Receta({
    required this.id,
    required this.nombre,
    this.tiempoPreparacionMin,
    this.porciones,
    required this.costoTotalEstimado,
    required this.costoPorPorcion,
    this.costoCompleto = true,
    this.instrucciones,
    required this.ingredientes,
  });

  factory Receta.fromJson(Map<String, dynamic> json) {
    return Receta(
      id: json['id'],
      nombre: json['nombre'],
      tiempoPreparacionMin: json['tiempo_preparacion_min'],
      porciones: json['porciones'],
      costoTotalEstimado: (json['costo_total_estimado'] as num).toDouble(),
      costoPorPorcion: (json['costo_por_porcion'] as num).toDouble(),
      costoCompleto: json['costo_completo'] ?? true,
      instrucciones: json['instrucciones'],
      ingredientes: (json['ingredientes'] as List<dynamic>)
          .map((i) => IngredienteEnReceta.fromJson(i))
          .toList(),
    );
  }
}
