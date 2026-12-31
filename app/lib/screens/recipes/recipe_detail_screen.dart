import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/receta.dart';
import 'package:flutter_application_1/screens/theme/app_colors.dart';
import 'package:flutter_application_1/services/recetas_service.dart';

class RecipeDetailScreen extends StatefulWidget {
  final int id;
  final String nombre;

  const RecipeDetailScreen({super.key, required this.id, required this.nombre});

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  late Future<Receta> _receta = RecetasService.obtener(widget.id);

  static const _titulo = TextStyle(fontSize: 18, fontWeight: FontWeight.bold);

  String _gramos(double g) =>
      '${g == g.roundToDouble() ? g.toInt() : g.toStringAsFixed(1)} g';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.nombre),
        backgroundColor: AppColors.background,
      ),
      body: FutureBuilder<Receta>(
        future: _receta,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('No se pudo cargar la receta.'),
                  TextButton(
                    onPressed: () => setState(() {
                      _receta = RecetasService.obtener(widget.id);
                    }),
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }
          return _detalle(snapshot.data!);
        },
      ),
    );
  }

  Widget _detalle(Receta r) {
    final instrucciones = r.instrucciones?.trim() ?? '';
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          [
            r.costoTexto,
            '${r.porciones ?? 1} ${(r.porciones ?? 1) == 1 ? 'porción' : 'porciones'}',
            if (r.tiempoPreparacionMin != null) '${r.tiempoPreparacionMin} min',
          ].join(' • '),
          style: const TextStyle(color: AppColors.primary),
        ),
        const SizedBox(height: 24),
        const Text('Ingredientes', style: _titulo),
        const SizedBox(height: 8),
        if (r.ingredientes.isEmpty) const Text('Sin ingredientes registrados.'),
        for (final i in r.ingredientes)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Expanded(
                  child: Text('${i.nombre} (${_gramos(i.cantidadGramos)})'),
                ),
                Text(
                  i.costoEstimado == null
                      ? 'Sin precio'
                      : '\$${i.costoEstimado!.toStringAsFixed(2)}',
                ),
              ],
            ),
          ),
        const Divider(height: 24),
        Row(
          children: [
            const Expanded(child: Text('Total estimado', style: _titulo)),
            Text(
              r.costoCompleto
                  ? '\$${r.costoTotalEstimado.toStringAsFixed(2)}'
                  : 'Incompleto',
              style: _titulo,
            ),
          ],
        ),
        const SizedBox(height: 24),
        const Text('Preparación', style: _titulo),
        const SizedBox(height: 8),
        Text(
          instrucciones.isEmpty
              ? 'Sin instrucciones registradas.'
              : instrucciones,
        ),
      ],
    );
  }
}
